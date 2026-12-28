import 'dart:math';

import '../data/models.dart';
import 'module.dart';

/// Reminders every n minutes between two times on chosen weekdays.
class BreakPlan {
  const BreakPlan({
    required this.every,
    this.from = 9 * 60,
    this.to = 18 * 60,
    this.weekdays = const {1, 2, 3, 4, 5},
    this.remind = true,
  });

  final int every;
  final int from;
  final int to;

  /// 1 is Monday, as in [DateTime.weekday].
  final Set<int> weekdays;
  final bool remind;

  int get perDay => remind && to > from ? (to - from) ~/ every : 0;

  BreakPlan copyWith({
    int? every,
    int? from,
    int? to,
    Set<int>? weekdays,
    bool? remind,
  }) => BreakPlan(
    every: every ?? this.every,
    from: from ?? this.from,
    to: to ?? this.to,
    weekdays: weekdays ?? this.weekdays,
    remind: remind ?? this.remind,
  );

  /// The next times, starting after [now]. The first one comes one interval
  /// after the start: nobody needs a break on arrival.
  List<DateTime> next(DateTime now, {int days = 4, int limit = 60}) {
    if (!remind || every <= 0) return const [];
    final result = <DateTime>[];
    for (var d = 0; d < days; d++) {
      final day = DateTime(now.year, now.month, now.day + d);
      if (!weekdays.contains(day.weekday)) continue;
      for (var m = from + every; m <= to; m += every) {
        final time = DateTime(day.year, day.month, day.day, 0, m);
        if (!time.isAfter(now.add(const Duration(minutes: 1)))) continue;
        result.add(time);
        if (result.length >= limit) return result;
      }
    }
    return result;
  }

  Map<String, Object> toJson() => {
    'every': every,
    'from': from,
    'to': to,
    'days': weekdays.toList()..sort(),
    'remind': remind,
  };

  factory BreakPlan.fromJson(Object? json, BreakPlan d) => json is! Map
      ? d
      : BreakPlan(
          every: json['every'] as int? ?? d.every,
          from: json['from'] as int? ?? d.from,
          to: json['to'] as int? ?? d.to,
          weekdays:
              (json['days'] as List<dynamic>?)?.cast<int>().toSet() ??
              d.weekdays,
          remind: json['remind'] as bool? ?? d.remind,
        );
}

class WeightEntry {
  const WeightEntry(this.date, this.kg);

  final DateTime date;
  final double kg;
}

class Vitamin {
  const Vitamin({required this.id, required this.name, required this.minutes});

  final int id;
  final String name;

  /// Time of the reminder, minutes after midnight.
  final int minutes;
}

class Fast {
  const Fast(this.start, this.end);

  final DateTime start;
  final DateTime end;

  Duration get length => end.difference(start);
}

const fastingChoices = [12, 14, 16, 18];

/// Everything the modules store, except steps (kept by the native side).
class ModuleData {
  const ModuleData({
    this.enabled = const [],
    this.stepGoal = 8000,
    this.move = const BreakPlan(every: 60),
    this.eyes = const BreakPlan(every: 40),
    this.moveLog = const {},
    this.eyesLog = const {},
    this.breathLog = const {},
    this.weights = const [],
    this.targetKg,
    this.vitamins = const [],
    this.taken = const {},
    this.fastHours = 12,
    this.fastStart,
    this.fasts = const [],
  });

  /// In the order they were switched on, which is the order they are shown.
  final List<Module> enabled;
  final int stepGoal;
  final BreakPlan move;
  final BreakPlan eyes;

  /// Breaks taken and breathing minutes by day key.
  final Map<String, int> moveLog;
  final Map<String, int> eyesLog;
  final Map<String, int> breathLog;

  /// Oldest first, at most one per day.
  final List<WeightEntry> weights;
  final double? targetKg;
  final List<Vitamin> vitamins;

  /// Ids of the vitamins taken by day key.
  final Map<String, Set<int>> taken;
  final int fastHours;
  final DateTime? fastStart;

  /// Finished ones, oldest first.
  final List<Fast> fasts;

  bool has(Module m) => enabled.contains(m);

  DateTime? get fastEnd => fastStart?.add(Duration(hours: fastHours));

  ModuleData copyWith({
    List<Module>? enabled,
    int? stepGoal,
    BreakPlan? move,
    BreakPlan? eyes,
    Map<String, int>? moveLog,
    Map<String, int>? eyesLog,
    Map<String, int>? breathLog,
    List<WeightEntry>? weights,
    double? Function()? targetKg,
    List<Vitamin>? vitamins,
    Map<String, Set<int>>? taken,
    int? fastHours,
    DateTime? Function()? fastStart,
    List<Fast>? fasts,
  }) => ModuleData(
    enabled: enabled ?? this.enabled,
    stepGoal: stepGoal ?? this.stepGoal,
    move: move ?? this.move,
    eyes: eyes ?? this.eyes,
    moveLog: moveLog ?? this.moveLog,
    eyesLog: eyesLog ?? this.eyesLog,
    breathLog: breathLog ?? this.breathLog,
    weights: weights ?? this.weights,
    targetKg: targetKg == null ? this.targetKg : targetKg(),
    vitamins: vitamins ?? this.vitamins,
    taken: taken ?? this.taken,
    fastHours: fastHours ?? this.fastHours,
    fastStart: fastStart == null ? this.fastStart : fastStart(),
    fasts: fasts ?? this.fasts,
  );

  /// Logs only have to reach back as far as the monthly analysis.
  static const _keepDays = 70;

  static Map<String, T> _recent<T>(Map<String, T> log) {
    if (log.length <= _keepDays) return log;
    final keys = log.keys.toList()..sort();
    return {
      for (final k in keys.sublist(keys.length - _keepDays)) k: log[k] as T,
    };
  }

  Map<String, Object> toJson() => {
    'enabled': [for (final m in enabled) m.name],
    'stepGoal': stepGoal,
    'move': move.toJson(),
    'eyes': eyes.toJson(),
    'moveLog': _recent(moveLog),
    'eyesLog': _recent(eyesLog),
    'breathLog': _recent(breathLog),
    'weights': [
      for (final w in weights) [w.date.millisecondsSinceEpoch, w.kg],
    ],
    'targetKg': ?targetKg,
    'vitamins': [
      for (final v in vitamins) [v.id, v.name, v.minutes],
    ],
    'taken': {
      for (final MapEntry(:key, :value) in _recent(taken).entries)
        key: value.toList(),
    },
    'fastHours': fastHours,
    'fastStart': ?fastStart?.millisecondsSinceEpoch,
    'fasts': [
      for (final f in fasts.skip(max(0, fasts.length - 60)))
        [f.start.millisecondsSinceEpoch, f.end.millisecondsSinceEpoch],
    ],
  };

  factory ModuleData.fromJson(Map<String, dynamic> json) {
    const d = ModuleData();
    DateTime time(Object? ms) => DateTime.fromMillisecondsSinceEpoch(ms as int);
    List<List<dynamic>> rows(String key) =>
        (json[key] as List<dynamic>? ?? const []).cast<List<dynamic>>();
    Map<String, int> log(String key) =>
        (json[key] as Map<String, dynamic>? ?? const {}).cast<String, int>();
    return ModuleData(
      enabled: [
        for (final name in json['enabled'] as List<dynamic>? ?? const [])
          ?Module.values.asNameMap()[name],
      ],
      stepGoal: json['stepGoal'] as int? ?? d.stepGoal,
      move: BreakPlan.fromJson(json['move'], d.move),
      eyes: BreakPlan.fromJson(json['eyes'], d.eyes),
      moveLog: log('moveLog'),
      eyesLog: log('eyesLog'),
      breathLog: log('breathLog'),
      weights: [
        for (final w in rows('weights'))
          WeightEntry(time(w[0]), (w[1] as num).toDouble()),
      ],
      targetKg: (json['targetKg'] as num?)?.toDouble(),
      vitamins: [
        for (final v in rows('vitamins'))
          Vitamin(id: v[0] as int, name: v[1] as String, minutes: v[2] as int),
      ],
      taken: {
        for (final MapEntry(:key, :value)
            in (json['taken'] as Map<String, dynamic>? ?? const {}).entries)
          key: (value as List<dynamic>).cast<int>().toSet(),
      },
      fastHours: json['fastHours'] as int? ?? d.fastHours,
      fastStart: json['fastStart'] == null ? null : time(json['fastStart']),
      fasts: [for (final f in rows('fasts')) Fast(time(f[0]), time(f[1]))],
    );
  }

  int countToday(Map<String, int> log) => log[dayKey(appNow())] ?? 0;
}
