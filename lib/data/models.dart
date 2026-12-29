import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'activities.dart';

const minGoalMl = 900;
const maxGoalMl = 6120;
const defaultGoalMl = 2400;
const defaultCupMl = 200;
const cupSizes = [150, 200, 250, 330, 500];
const minCupMl = 50;
const maxCupMl = 1500;
const intervalChoices = [30, 60, 90, 120];
const mlPerOz = 29.5735;

enum VolumeUnit { ml, oz }

/// The most that activities, steps and heat may add to a day.
const maxExtraMl = 2000;

/// How reminders are worded. The enum name is written to storage.
enum ReminderTone { funny, plain, coach }

/// One glass of a personal drinking plan.
class PlanSlot {
  const PlanSlot(this.minutes, this.ml);

  /// Minutes after midnight.
  final int minutes;
  final int ml;

  List<int> toJson() => [minutes, ml];

  static PlanSlot? fromJson(Object? json) => switch (json) {
    [final int minutes, final int ml] => PlanSlot(minutes, ml),
    _ => null,
  };

  @override
  bool operator ==(Object other) =>
      other is PlanSlot && other.minutes == minutes && other.ml == ml;

  @override
  int get hashCode => Object.hash(minutes, ml);
}

class AppSettings {
  const AppSettings({
    this.goalMl = defaultGoalMl,
    this.cupMl = defaultCupMl,
    this.remindersEnabled = true,
    this.wakeMinutes = 9 * 60,
    this.sleepMinutes = 23 * 60,
    this.intervalMinutes = 0,
    this.stopWhenGoalReached = true,
    this.skipAfterDrink = true,
    this.themeMode = ThemeMode.system,
    this.unit = VolumeUnit.ml,
    this.name = '',
    this.streakSaver = true,
    this.tilt = true,
    this.tone = ReminderTone.funny,
    this.quietBeforeBed = 0,
    this.pausedUntil,
    this.plan = const [],
    this.analysisReminder = true,
    this.onTime = false,
    this.language,
    this.week = const [],
    this.adaptive = false,
    this.stepsRaiseGoal = true,
    this.heatRaisesGoal = false,
  });

  final int goalMl;
  final int cupMl;
  final bool remindersEnabled;

  /// Minutes after midnight. [sleepMinutes] may be smaller than [wakeMinutes]
  /// for people who go to bed after midnight.
  final int wakeMinutes;
  final int sleepMinutes;

  /// 0 means "automatic": spread the glasses evenly over the active hours.
  final int intervalMinutes;
  final bool stopWhenGoalReached;
  final bool skipAfterDrink;
  final ThemeMode themeMode;
  final VolumeUnit unit;

  /// Used in the greeting; may be empty. Never leaves the device.
  final String name;

  /// One extra evening reminder when a streak is about to break.
  final bool streakSaver;

  /// Water on the home screen follows the tilt of the phone.
  final bool tilt;
  final ReminderTone tone;

  /// Minutes before bed without reminders, for a night without getting up.
  final int quietBeforeBed;

  /// No reminders before this moment.
  final DateTime? pausedUntil;

  /// Personal plan, earliest slot first. Empty means "every n minutes".
  final List<PlanSlot> plan;

  /// Tells when the analysis of the past week is ready.
  final bool analysisReminder;

  /// Reminders to the minute instead of when Android finds it convenient.
  /// Only works while the system allows it.
  final bool onTime;

  /// 'tr' or 'en'; null follows the phone.
  final String? language;

  /// What is done on the same days every week.
  final List<WeeklyActivity> week;

  /// The weekly plan, steps and weather count towards the goal. Follows Plus,
  /// and is stored for the code that runs without the app.
  final bool adaptive;

  /// Counted steps and the forecast raise the goal of the day by themselves.
  final bool stepsRaiseGoal;
  final bool heatRaisesGoal;

  Iterable<WeeklyActivity> activitiesOn(DateTime day) =>
      adaptive ? week.where((a) => a.days.contains(day.weekday)) : const [];

  /// The goal of a coming [day], as far as it is known.
  int goalOn(DateTime day) =>
      DayLog(date: dateOnly(day), goalMl: goalMl).synced(this).goalMl;

  bool get followsPlan => plan.isNotEmpty;

  bool isPaused(DateTime now) => pausedUntil?.isAfter(now) ?? false;

  /// Whether [time] falls outside the hours the user is awake.
  bool isAsleep(DateTime time) {
    final minutes = time.hour * 60 + time.minute;
    return wakeMinutes < sleepMinutes
        ? minutes < wakeMinutes || minutes >= sleepMinutes
        : minutes >= sleepMinutes && minutes < wakeMinutes;
  }

  int get activeMinutes {
    final span = sleepMinutes - wakeMinutes;
    return span > 0 ? span : span + 24 * 60;
  }

  int get glassesPerDay => max(1, (goalMl / cupMl).ceil());

  int get autoIntervalMinutes => _autoInterval(goalMl);

  int _autoInterval(int goalMl) {
    final raw = activeMinutes / max(1, (goalMl / cupMl).ceil());
    // Round to a friendly 15 minute step, kept in a sensible range.
    final rounded = (raw / 15).round() * 15;
    return rounded.clamp(30, 180);
  }

  int get effectiveIntervalMinutes => intervalFor(goalMl);

  /// Minutes between reminders on a day with this goal: closer together when
  /// there is more to drink, unless the user chose an interval.
  int intervalFor(int goalMl) =>
      intervalMinutes > 0 ? intervalMinutes : _autoInterval(goalMl);

  AppSettings copyWith({
    int? goalMl,
    int? cupMl,
    bool? remindersEnabled,
    int? wakeMinutes,
    int? sleepMinutes,
    int? intervalMinutes,
    bool? stopWhenGoalReached,
    bool? skipAfterDrink,
    ThemeMode? themeMode,
    VolumeUnit? unit,
    String? name,
    bool? streakSaver,
    bool? tilt,
    ReminderTone? tone,
    int? quietBeforeBed,
    DateTime? Function()? pausedUntil,
    List<PlanSlot>? plan,
    bool? analysisReminder,
    bool? onTime,
    String? Function()? language,
    List<WeeklyActivity>? week,
    bool? adaptive,
    bool? stepsRaiseGoal,
    bool? heatRaisesGoal,
  }) {
    return AppSettings(
      goalMl: goalMl ?? this.goalMl,
      cupMl: cupMl ?? this.cupMl,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      wakeMinutes: wakeMinutes ?? this.wakeMinutes,
      sleepMinutes: sleepMinutes ?? this.sleepMinutes,
      intervalMinutes: intervalMinutes ?? this.intervalMinutes,
      stopWhenGoalReached: stopWhenGoalReached ?? this.stopWhenGoalReached,
      skipAfterDrink: skipAfterDrink ?? this.skipAfterDrink,
      themeMode: themeMode ?? this.themeMode,
      unit: unit ?? this.unit,
      name: name ?? this.name,
      streakSaver: streakSaver ?? this.streakSaver,
      tilt: tilt ?? this.tilt,
      tone: tone ?? this.tone,
      quietBeforeBed: quietBeforeBed ?? this.quietBeforeBed,
      pausedUntil: pausedUntil == null ? this.pausedUntil : pausedUntil(),
      plan: plan ?? this.plan,
      analysisReminder: analysisReminder ?? this.analysisReminder,
      onTime: onTime ?? this.onTime,
      language: language == null ? this.language : language(),
      week: week ?? this.week,
      adaptive: adaptive ?? this.adaptive,
      stepsRaiseGoal: stepsRaiseGoal ?? this.stepsRaiseGoal,
      heatRaisesGoal: heatRaisesGoal ?? this.heatRaisesGoal,
    );
  }

  Map<String, Object> toJson() => {
    'goalMl': goalMl,
    'cupMl': cupMl,
    'remindersEnabled': remindersEnabled,
    'wakeMinutes': wakeMinutes,
    'sleepMinutes': sleepMinutes,
    'intervalMinutes': intervalMinutes,
    'stopWhenGoalReached': stopWhenGoalReached,
    'skipAfterDrink': skipAfterDrink,
    'themeMode': themeMode.name,
    'unit': unit.name,
    'name': name,
    'streakSaver': streakSaver,
    'tilt': tilt,
    'tone': tone.name,
    'quietBeforeBed': quietBeforeBed,
    'pausedUntil': ?pausedUntil?.millisecondsSinceEpoch,
    if (plan.isNotEmpty) 'plan': [for (final s in plan) s.toJson()],
    'analysisReminder': analysisReminder,
    'onTime': onTime,
    'language': ?language,
    if (week.isNotEmpty) 'week': [for (final a in week) a.toJson()],
    'adaptive': adaptive,
    'stepsRaiseGoal': stepsRaiseGoal,
    'heatRaisesGoal': heatRaisesGoal,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    const d = AppSettings();
    return AppSettings(
      goalMl: json['goalMl'] as int? ?? d.goalMl,
      cupMl: json['cupMl'] as int? ?? d.cupMl,
      remindersEnabled: json['remindersEnabled'] as bool? ?? d.remindersEnabled,
      wakeMinutes: json['wakeMinutes'] as int? ?? d.wakeMinutes,
      sleepMinutes: json['sleepMinutes'] as int? ?? d.sleepMinutes,
      intervalMinutes: json['intervalMinutes'] as int? ?? d.intervalMinutes,
      stopWhenGoalReached:
          json['stopWhenGoalReached'] as bool? ?? d.stopWhenGoalReached,
      skipAfterDrink: json['skipAfterDrink'] as bool? ?? d.skipAfterDrink,
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == json['themeMode'],
        orElse: () => d.themeMode,
      ),
      unit: json['unit'] == VolumeUnit.oz.name ? VolumeUnit.oz : VolumeUnit.ml,
      name: json['name'] as String? ?? d.name,
      streakSaver: json['streakSaver'] as bool? ?? d.streakSaver,
      tilt: json['tilt'] as bool? ?? d.tilt,
      tone: ReminderTone.values.firstWhere(
        (t) => t.name == json['tone'],
        orElse: () => d.tone,
      ),
      quietBeforeBed: json['quietBeforeBed'] as int? ?? d.quietBeforeBed,
      pausedUntil: switch (json['pausedUntil']) {
        final int ms => DateTime.fromMillisecondsSinceEpoch(ms),
        _ => null,
      },
      plan: [
        for (final s in json['plan'] as List<dynamic>? ?? const [])
          ?PlanSlot.fromJson(s),
      ],
      analysisReminder: json['analysisReminder'] as bool? ?? d.analysisReminder,
      onTime: json['onTime'] as bool? ?? d.onTime,
      language: json['language'] as String?,
      week: [
        for (final a in json['week'] as List<dynamic>? ?? const [])
          ?WeeklyActivity.fromJson(a),
      ],
      adaptive: json['adaptive'] as bool? ?? d.adaptive,
      stepsRaiseGoal: json['stepsRaiseGoal'] as bool? ?? d.stepsRaiseGoal,
      heatRaisesGoal: json['heatRaisesGoal'] as bool? ?? d.heatRaisesGoal,
    );
  }
}

class DrinkEntry {
  const DrinkEntry(this.time, this.ml);

  final DateTime time;
  final int ml;

  List<Object> toJson() => [time.millisecondsSinceEpoch, ml];

  factory DrinkEntry.fromJson(List<dynamic> json) => DrinkEntry(
    DateTime.fromMillisecondsSinceEpoch(json[0] as int),
    json[1] as int,
  );

  // Entries are re-read from storage all the time (resume, notification
  // actions), so "undo" has to recognise them by value.
  @override
  bool operator ==(Object other) =>
      other is DrinkEntry &&
      other.time.millisecondsSinceEpoch == time.millisecondsSinceEpoch &&
      other.ml == ml;

  @override
  int get hashCode => Object.hash(time.millisecondsSinceEpoch, ml);
}

/// Everything logged on one calendar day, plus the goal that applied that day
/// (so changing the goal later doesn't rewrite history).
class DayLog {
  const DayLog({
    required this.date,
    required int goalMl,
    this.entries = const [],
    this.extras = const [],
    this.skipped = const {},
  }) : baseGoalMl = goalMl;

  final DateTime date;

  /// The usual goal, without today's [extras].
  final int baseGoalMl;
  final List<DrinkEntry> entries;
  final List<GoalExtra> extras;

  /// Planned activities that didn't happen this day, by id.
  final Set<int> skipped;

  int get extraMl => min(maxExtraMl, extras.fold(0, (sum, e) => sum + e.ml));
  int get goalMl => min(maxGoalMl, baseGoalMl + extraMl);

  int get totalMl => entries.fold(0, (sum, e) => sum + e.ml);
  bool get goalMet => totalMl >= goalMl;
  double get progress => goalMl == 0 ? 0 : totalMl / goalMl;
  DateTime? get lastDrink => entries.isEmpty ? null : entries.last.time;

  /// Nothing in it that the settings alone wouldn't give.
  bool get isEmpty =>
      entries.isEmpty &&
      skipped.isEmpty &&
      extras.every((e) => e.source == ExtraSource.planned);

  /// Volume drunk in the hour before [now].
  int mlInLastHour(DateTime now) {
    final from = now.subtract(const Duration(hours: 1));
    return entries
        .where((e) => e.time.isAfter(from) && !e.time.isAfter(now))
        .fold(0, (sum, e) => sum + e.ml);
  }

  GoalExtra? extra(ExtraSource source) =>
      extras.where((e) => e.source == source).firstOrNull;

  /// This day with the usual goal and the weekly plan as they are now.
  DayLog synced(AppSettings settings) => copyWith(
    goalMl: settings.goalMl,
    extras: [
      for (final a in settings.activitiesOn(date))
        if (!skipped.contains(a.id)) GoalExtra.planned(a),
      ...extras.where((e) => e.source != ExtraSource.planned),
    ],
  );

  /// Replaces what [source] adds; 0 takes it away.
  DayLog withExtra(ExtraSource source, int ml) => copyWith(
    extras: [
      ...extras.where((e) => e.source != source),
      if (ml > 0) GoalExtra(source: source, ml: ml),
    ],
  );

  DayLog copyWith({
    int? goalMl,
    List<DrinkEntry>? entries,
    List<GoalExtra>? extras,
    Set<int>? skipped,
  }) => DayLog(
    date: date,
    goalMl: goalMl ?? baseGoalMl,
    entries: entries ?? this.entries,
    extras: extras ?? this.extras,
    skipped: skipped ?? this.skipped,
  );

  Map<String, Object> toJson() => {
    'g': baseGoalMl,
    'e': entries.map((e) => e.toJson()).toList(),
    if (extras.isNotEmpty) 'x': [for (final e in extras) e.toJson()],
    if (skipped.isNotEmpty) 'k': skipped.toList(),
  };

  factory DayLog.fromJson(DateTime date, Map<String, dynamic> json) => DayLog(
    date: date,
    goalMl: json['g'] as int? ?? defaultGoalMl,
    entries: (json['e'] as List<dynamic>? ?? const [])
        .map((e) => DrinkEntry.fromJson(e as List<dynamic>))
        .toList(),
    extras: [
      for (final e in json['x'] as List<dynamic>? ?? const [])
        ?GoalExtra.fromJson(e),
    ],
    skipped: {
      for (final id in json['k'] as List<dynamic>? ?? const [])
        if (id is int) id,
    },
  );
}

/// More than this within an hour is faster than the kidneys can handle, so the
/// app asks the user to slow down.
const maxHourlyMl = 1000;

/// The clock the UI reads. Tests and the store screenshot tool replace it to
/// freeze the time of day.
DateTime Function() appNow = DateTime.now;

DateTime dateOnly(DateTime t) => DateTime(t.year, t.month, t.day);

String dayKey(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
