import 'dart:math';

import '../data/activities.dart';
import '../data/models.dart';

enum ReminderKind {
  regular,

  /// First one after waking up.
  morning,

  /// Last call before bed, when a streak would break.
  streakSaver,

  /// Evening has come and nothing was drunk all day.
  empty,

  /// Around an activity of the weekly plan that has a time.
  beforeActivity,
  afterActivity,
}

class PlannedReminder {
  const PlannedReminder(
    this.time, {
    this.kind = ReminderKind.regular,
    this.ml,
    this.activity,
  });

  final DateTime time;
  final ReminderKind kind;

  /// Set when a personal plan or an activity says how much to drink now.
  final int? ml;
  final ActivityKind? activity;
}

/// Reminder times of one day as minutes after its midnight (above 1440 when
/// the user goes to bed late), with the amount if there is a plan. A higher
/// [goalMl] than usual brings larger or more frequent glasses.
List<({int minutes, int? ml})> dailySlots(AppSettings settings, {int? goalMl}) {
  final wake = settings.wakeMinutes;
  final goal = goalMl ?? settings.goalMl;
  if (settings.followsPlan) {
    int scaled(int ml) => goal == settings.goalMl
        ? ml
        : (ml * goal / settings.goalMl / 10).round() * 10;
    return [
      for (final s in settings.plan)
        (
          minutes: s.minutes < wake ? s.minutes + 24 * 60 : s.minutes,
          ml: scaled(s.ml),
        ),
    ]..sort((a, b) => a.minutes.compareTo(b.minutes));
  }
  final interval = settings.intervalFor(goal);
  final span = settings.activeMinutes - settings.quietBeforeBed;
  return [
    for (var m = 0; m <= max(0, span); m += interval)
      (minutes: wake + m, ml: null),
  ];
}

/// Before an activity there should be time left to drink in peace.
const _beforeActivity = 45;
const _afterActivity = 10;

/// Two reminders closer than this are one too many.
const _tooClose = 25;

/// How long before bed time the streak reminder comes: late enough to matter,
/// early enough to still drink without rushing.
const _streakSaverLead = Duration(minutes: 150);

/// How long before bed time Bob speaks up when the whole day went by without a
/// glass. Leaves an hour to the streak reminder.
const _emptyLead = 210;

/// Android allows ~500 alarms per app, and each scheduled notification is
/// persisted by the plugin, so keep the window short. The periodic background
/// task and every app start extend it.
const maxScheduledReminders = 96;
const maxPlanDays = 5;

/// Works out when reminders should fire, as plain local times.
///
/// Reminders are scheduled as individual one-off notifications for the next
/// days (instead of one repeating alarm) so today's can be skipped once the
/// goal is reached while tomorrow's still fire, even if the app isn't opened.
List<PlannedReminder> planReminders({
  required AppSettings settings,
  required DayLog today,
  required DateTime now,
  int streak = 0,
}) {
  if (!settings.remindersEnabled) return const [];

  DateTime dayAt(int offset, [int minutes = 0]) =>
      DateTime(now.year, now.month, now.day + offset, 0, minutes);
  List<({int minutes, int? ml})> slotsOn(int offset) => dailySlots(
    settings,
    goalMl: offset <= 0 ? today.goalMl : settings.goalOn(dayAt(offset)),
  );
  final slots = slotsOn(0);
  final days = (maxScheduledReminders ~/ max(1, slots.length)).clamp(
    2,
    maxPlanDays,
  );
  final todayDate = dateOnly(now);
  final skipToday = settings.stopWhenGoalReached && today.goalMet;

  DateTime? skipUntil;
  final lastDrink = today.lastDrink;
  if (settings.skipAfterDrink && lastDrink != null) {
    final wait = settings.followsPlan
        ? 30
        : max(15, settings.intervalFor(today.goalMl) ~/ 2);
    skipUntil = lastDrink.add(Duration(minutes: wait));
  }
  // Nothing is planned for the next minute: it may have passed by the time the
  // alarm is set.
  final paused = settings.pausedUntil;
  final soon = now.add(const Duration(minutes: 1));
  final from = paused != null && paused.isAfter(soon) ? paused : soon;

  DateTime? saver;
  if (settings.streakSaver && streak > 0 && !today.goalMet) {
    final bedTime = DateTime(
      todayDate.year,
      todayDate.month,
      todayDate.day,
      0,
      settings.wakeMinutes + settings.activeMinutes,
    );
    final time = bedTime.subtract(_streakSaverLead);
    // Only today: tomorrow's streak isn't known yet.
    if (dateOnly(time) == todayDate && time.isAfter(from)) {
      saver = time;
    }
  }

  final result = <PlannedReminder>[
    if (saver != null) PlannedReminder(saver, kind: ReminderKind.streakSaver),
  ];

  // Around the activities that have a time. They push regular ones aside.
  final around = <int, List<DateTime>>{};
  bool near(DateTime t, List<DateTime> others) =>
      others.any((o) => o.difference(t).inMinutes.abs() < _tooClose);
  for (var offset = 0; offset < days; offset++) {
    for (final a in settings.activitiesOn(dayAt(offset))) {
      final start = a.at;
      if (start == null || (offset == 0 && today.skipped.contains(a.id))) {
        continue;
      }
      for (final r in [
        PlannedReminder(
          dayAt(offset, start - _beforeActivity),
          kind: ReminderKind.beforeActivity,
          activity: a.kind,
        ),
        PlannedReminder(
          dayAt(offset, start + a.minutes + _afterActivity),
          kind: ReminderKind.afterActivity,
          ml: ((a.ml / 100).round() * 50).clamp(150, 500),
          activity: a.kind,
        ),
      ]) {
        if (!r.time.isAfter(from) || (offset == 0 && skipToday)) continue;
        // An early run is no reason to wake anyone up.
        if (settings.isAsleep(r.time)) continue;
        around.putIfAbsent(offset, () => []).add(r.time);
        result.add(r);
      }
    }
  }

  // An evening without a single glass. Logging one plans everything anew, so
  // on the days to come it only rings if that never happened.
  final calls = <int, DateTime>{};
  final evening = settings.wakeMinutes + settings.activeMinutes - _emptyLead;
  if (settings.activeMinutes > 2 * _emptyLead && evening < 24 * 60) {
    for (var offset = 0; offset < days; offset++) {
      final time = dayAt(offset, evening);
      if (!time.isAfter(from) || (offset == 0 && today.totalMl > 0)) continue;
      if (near(time, around[offset] ?? const [])) continue;
      calls[offset] = time;
      result.add(PlannedReminder(time, kind: ReminderKind.empty));
    }
  }

  // Start at -1 so a window that runs past midnight (e.g. 10:00 → 01:00)
  // still yields tonight's late slots.
  for (var offset = -1; offset < days; offset++) {
    for (final (k, slot) in slotsOn(offset).indexed) {
      final time = dayAt(offset, slot.minutes);
      if (!time.isAfter(from)) continue;
      final belongsToToday = offset <= 0;
      if (near(time, around[offset] ?? const [])) continue;
      // It takes the place of its neighbours.
      if (calls[offset] case final call?
          when time.difference(call).inMinutes.abs() <= 30) {
        continue;
      }
      if (belongsToToday) {
        if (skipToday) continue;
        if (skipUntil != null && time.isBefore(skipUntil)) continue;
        // The streak reminder takes the place of its neighbours.
        if (saver != null && time.difference(saver).inMinutes.abs() < 30) {
          continue;
        }
      }
      result.add(
        PlannedReminder(
          time,
          kind: k == 0 ? ReminderKind.morning : ReminderKind.regular,
          ml: slot.ml,
        ),
      );
      if (result.length >= maxScheduledReminders) return _sorted(result);
    }
  }
  return _sorted(result);
}

List<PlannedReminder> _sorted(List<PlannedReminder> plan) =>
    plan..sort((a, b) => a.time.compareTo(b.time));
