import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';

import '../data/activities.dart';
import '../data/models.dart';
import '../data/stats.dart';
import '../data/water_repository.dart';
import '../services/home_widget_service.dart';
import '../services/notification_service.dart';
import '../services/reminder_planner.dart';

/// Settings, the drink log and the statistics made from it.
class AppState extends ChangeNotifier with WidgetsBindingObserver {
  AppState(this._repo, this._notifications);

  final WaterRepository _repo;
  final NotificationService _notifications;

  AppSettings settings = const AppSettings();
  DayLog today = DayLog(date: dateOnly(appNow()), goalMl: defaultGoalMl);

  /// Every logged day, oldest first. Always includes today.
  List<DayLog> history = const [];
  WaterStats stats = WaterStats.empty;
  bool notificationsAllowed = true;

  /// Whether the system lets reminders ring to the minute.
  bool onTimeAllowed = false;
  bool loaded = false;

  Timer? _midnightTimer;

  Future<void> load() async {
    WidgetsBinding.instance.addObserver(this);
    _notifications.onDataChanged(refresh);
    await refresh();
    loaded = true;
    notifyListeners();
  }

  /// Re-reads everything from storage (background isolates may have written)
  /// and rebuilds the reminder plan.
  Future<void> refresh() async {
    settings = await _repo.loadSettings();
    final day = await _repo.loadDay(appNow(), settings);
    if (day.date != today.date) _readings.clear();
    today = day;
    history = _withDay(await _repo.loadHistory(), today);
    notificationsAllowed = await _notifications.areEnabled();
    onTimeAllowed = await _notifications.canBeOnTime();
    _scheduleMidnightRefresh();
    _publish();
  }

  static List<DayLog> _withDay(List<DayLog> logs, DayLog day) =>
      [...logs.where((d) => d.date != day.date), day]
        ..sort((a, b) => a.date.compareTo(b.date));

  void _publish() {
    stats = WaterStats.from(history, appNow());
    notifyListeners();
    unawaited(
      _notifications.reschedule(settings, today, streak: stats.currentStreak),
    );
    unawaited(pushToHomeWidget(settings, today, stats.currentStreak));
  }

  void _apply(DayLog day) {
    if (day.date == today.date) today = day;
    history = _withDay(history, day);
    _publish();
  }

  void _scheduleMidnightRefresh() {
    _midnightTimer?.cancel();
    final now = appNow();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1, 0, 0, 5);
    _midnightTimer = Timer(nextMidnight.difference(now), refresh);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh();
  }

  DateTime? get nextReminder {
    final plan = planReminders(
      settings: settings,
      today: today,
      now: appNow(),
      streak: stats.currentStreak,
    );
    return plan.isEmpty ? null : plan.first.time;
  }

  DayLog dayLog(DateTime date) =>
      history.where((d) => d.date == dateOnly(date)).firstOrNull ??
      DayLog(date: dateOnly(date), goalMl: settings.goalMl);

  /// Logs a drink and returns its entry, so the caller can offer to undo it.
  Future<DrinkEntry> addDrink(int ml, {DateTime? at}) async {
    final time = at ?? appNow();
    _apply(await _repo.addDrink(ml, at: time));
    return DrinkEntry(time, ml);
  }

  Future<void> removeEntry(DrinkEntry entry) async =>
      _apply(await _repo.removeEntry(entry));

  Future<void> restoreEntry(DrinkEntry entry) async =>
      _apply(await _repo.restoreEntry(entry));

  /// Something out of the ordinary today: raises the goal of this day only.
  Future<GoalExtra> addExtra(
    ActivityKind kind,
    int minutes,
    Effort effort,
  ) async {
    final extra = GoalExtra(
      source: ExtraSource.once,
      ml: kind.mlFor(minutes, effort),
      kind: kind,
      minutes: kind.isWholeDay ? 0 : minutes,
    );
    _apply(
      await _repo.updateDay(
        appNow(),
        (day) => day.copyWith(extras: [...day.extras, extra]),
      ),
    );
    await _measure();
    return extra;
  }

  /// Takes [extra] off today's goal. A planned activity stays in the week.
  Future<void> removeExtra(GoalExtra extra) async {
    _apply(
      await _repo.updateDay(appNow(), (day) {
        final id = extra.planId;
        return id == null
            ? day.copyWith(extras: [...day.extras]..remove(extra))
            : day.copyWith(skipped: {...day.skipped, id}).synced(settings);
      }),
    );
    await _measure();
  }

  /// The planned activity happens today after all.
  Future<void> unskip(int planId) async {
    _apply(
      await _repo.updateDay(
        appNow(),
        (day) => day
            .copyWith(skipped: {...day.skipped}..remove(planId))
            .synced(settings),
      ),
    );
    await _measure();
  }

  /// Today's step count and highest temperature. Missing until the first
  /// reading, null when switched off.
  final _readings = <ExtraSource, num?>{};

  /// Today's steps as counted so far; null without the step counter.
  Future<void> stepsChanged(int? steps) {
    _readings[ExtraSource.steps] = steps;
    return _measure();
  }

  /// The highest temperature forecast for today; null when it doesn't count.
  Future<void> heatChanged(num? celsius) {
    _readings[ExtraSource.weather] = celsius;
    return _measure();
  }

  /// Lets steps and heat raise today's goal. A goal that has been reached
  /// stays reached: nobody should lose it by walking home.
  Future<void> _measure() async {
    if (!loaded) return;
    int next(ExtraSource source, bool wanted, int Function(num) toMl) {
      if (!wanted) return 0;
      final now = today.extra(source)?.ml ?? 0;
      if (!_readings.containsKey(source)) return now;
      final reading = _readings[source];
      if (reading == null) return 0;
      final ml = toMl(reading);
      return today.goalMet ? min(ml, now) : ml;
    }

    final stepMl = next(
      ExtraSource.steps,
      settings.adaptive && settings.stepsRaiseGoal,
      (steps) => stepExtraMl(steps.toInt(), today.extras),
    );
    final heatMl = next(
      ExtraSource.weather,
      settings.adaptive && settings.heatRaisesGoal,
      heatExtraMl,
    );
    if (stepMl == (today.extra(ExtraSource.steps)?.ml ?? 0) &&
        heatMl == (today.extra(ExtraSource.weather)?.ml ?? 0)) {
      return;
    }
    _apply(
      await _repo.updateDay(
        appNow(),
        (day) => day
            .withExtra(ExtraSource.steps, stepMl)
            .withExtra(ExtraSource.weather, heatMl),
      ),
    );
  }

  /// The weekly plan, steps and weather belong to Plus. What was set up stays
  /// for when it comes back.
  Future<void> setAdaptive(bool on) async {
    if (on != settings.adaptive) {
      await updateSettings(settings.copyWith(adaptive: on));
    }
  }

  /// Adds [activity] to the week, or replaces the one with the same id.
  Future<void> saveActivity(WeeklyActivity activity) => updateSettings(
    settings.copyWith(
      week: [
        for (final a in settings.week)
          if (a.id == activity.id) activity else a,
        if (settings.week.every((a) => a.id != activity.id)) activity,
      ],
    ),
  );

  Future<void> removeActivity(WeeklyActivity activity) => updateSettings(
    settings.copyWith(
      week: [
        for (final a in settings.week)
          if (a.id != activity.id) a,
      ],
    ),
  );

  int get nextActivityId =>
      settings.week.fold(0, (last, a) => max(last, a.id)) + 1;

  Future<void> updateSettings(AppSettings next) async {
    final old = settings;
    final goalChanged = next.goalMl != old.goalMl;
    if (goalChanged && old.followsPlan && identical(next.plan, old.plan)) {
      next = next.copyWith(plan: _scaled(old.plan, next.goalMl));
    }
    settings = next;
    await _repo.saveSettings(next);
    if (next.pausedUntil != old.pausedUntil ||
        next.analysisReminder != old.analysisReminder ||
        next.onTime != old.onTime ||
        next.language != old.language) {
      unawaited(_notifications.scheduleModules());
    }
    if (goalChanged ||
        next.adaptive != old.adaptive ||
        !identical(next.week, old.week)) {
      // Today's progress is measured against the new goal from now on.
      today = today.isEmpty
          ? today.synced(next)
          : await _repo.updateDay(today.date, (day) => day);
      history = _withDay(history, today);
    }
    _publish();
    await _measure();
  }

  /// The same plan for another goal, in steps of 10 ml.
  static List<PlanSlot> _scaled(List<PlanSlot> plan, int goalMl) {
    final total = plan.fold(0, (s, p) => s + p.ml);
    if (total == 0) return plan;
    return [
      for (final p in plan)
        PlanSlot(
          p.minutes,
          max(minCupMl, (p.ml * goalMl / total / 10).round() * 10),
        ),
    ];
  }

  /// Reminders to the minute. Android asks for consent on a page of its own.
  Future<void> setOnTime(bool on) async {
    if (on) {
      onTimeAllowed = await _notifications.requestOnTime();
      if (!onTimeAllowed) return notifyListeners();
    }
    await updateSettings(settings.copyWith(onTime: on));
  }

  Future<bool> requestNotificationPermission() async {
    await _notifications.requestPermission();
    notificationsAllowed = await _notifications.areEnabled();
    _publish();
    return notificationsAllowed;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _midnightTimer?.cancel();
    super.dispose();
  }
}
