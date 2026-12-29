import 'dart:math';

import '../data/activities.dart';
import '../data/models.dart';
import '../data/stats.dart';

enum Span { week, month }

/// One calendar week (from Monday) or month.
class Period {
  const Period(this.span, this.start, this.end);

  /// The one [back] weeks or months before the one that contains [day].
  factory Period.around(Span span, DateTime day, {int back = 0}) {
    final d = dateOnly(day);
    if (span == Span.week) {
      final start = DateTime(d.year, d.month, d.day - d.weekday + 1 - back * 7);
      return Period(
        span,
        start,
        DateTime(start.year, start.month, start.day + 6),
      );
    }
    final start = DateTime(d.year, d.month - back);
    return Period(span, start, DateTime(start.year, start.month + 1, 0));
  }

  final Span span;
  final DateTime start;

  /// Last day, inclusive.
  final DateTime end;

  Period get previous => Period.around(span, start, back: 1);

  String get key => '${span.name}:${dayKey(start)}';

  bool contains(DateTime day) => !day.isBefore(start) && !day.isAfter(end);

  List<DateTime> get days => [
    for (
      var d = start;
      !d.isAfter(end);
      d = DateTime(d.year, d.month, d.day + 1)
    )
      d,
  ];
}

/// How a period went, 0 to 100, from three things anyone can check in the log.
class Score {
  const Score(this.goal, this.regularity, this.consistency);

  /// Each from 0 to 1.
  final double goal;
  final double regularity;
  final double consistency;

  static const goalWeight = 50;
  static const regularityWeight = 30;
  static const consistencyWeight = 20;

  int get total =>
      (goal * goalWeight +
              regularity * regularityWeight +
              consistency * consistencyWeight)
          .round();
}

/// Numbers of one period, all worked out on the phone.
class PeriodFacts {
  PeriodFacts._({
    required this.period,
    required this.days,
    required this.logged,
    required this.score,
    required this.averageMl,
    required this.goalDays,
    required this.countedDays,
    required this.trackedDays,
    required this.hours,
    required this.longestGaps,
  });

  /// [history] oldest first. Days before the first record aren't counted
  /// against the user, and neither is an unfinished today.
  factory PeriodFacts.of(
    Period period,
    List<DayLog> history,
    AppSettings settings,
    DateTime now,
  ) {
    final today = dateOnly(now);
    final byDate = {for (final d in history) d.date: d};
    final first = history.where((d) => d.entries.isNotEmpty).firstOrNull?.date;
    final days = [
      for (final d in period.days)
        if (!d.isAfter(today))
          byDate[d] ?? DayLog(date: d, goalMl: settings.goalMl),
    ];
    final counted = [
      for (final d in days)
        if (first != null &&
            !d.date.isBefore(first) &&
            (d.date != today || d.goalMet))
          d,
    ];
    final logged = days.where((d) => d.entries.isNotEmpty).toList();
    final finished = counted.where((d) => d.entries.isNotEmpty).toList();

    final hours = List.filled(24, 0.0);
    for (final d in logged) {
      for (final e in d.entries) {
        hours[e.time.hour] += e.ml / logged.length;
      }
    }
    final gaps = {for (final d in finished) d.date: longestGap(d, settings)};

    Score? score;
    if (finished.length >= minScoredDays) {
      final goal =
          counted.fold(0.0, (s, d) => s + min(1.0, d.progress)) /
          counted.length;
      final regularity =
          gaps.values.fold(
            0.0,
            (s, g) => s + (1 - (g - 150) / 330).clamp(0.0, 1.0),
          ) /
          gaps.length;
      final mean = counted.fold(0.0, (s, d) => s + d.progress) / counted.length;
      final variance =
          counted.fold(0.0, (s, d) => s + pow(d.progress - mean, 2)) /
          counted.length;
      final spread = mean == 0 ? 1.0 : sqrt(variance) / mean;
      score = Score(goal, regularity, (1 - spread * 1.6).clamp(0.0, 1.0));
    }
    return PeriodFacts._(
      period: period,
      days: days,
      logged: logged,
      score: score,
      averageMl: finished.isEmpty
          ? 0
          : finished.fold(0, (s, d) => s + d.totalMl) ~/ finished.length,
      goalDays: days.where((d) => d.goalMet).length,
      countedDays: counted.length,
      trackedDays: first == null
          ? 0
          : days.where((d) => !d.date.isBefore(first)).length,
      hours: hours,
      longestGaps: gaps,
    );
  }

  /// Fewer days say nothing about habits.
  static const minScoredDays = 3;

  final Period period;

  /// Days of the period up to today.
  final List<DayLog> days;
  final List<DayLog> logged;

  /// Null with too little to go on.
  final Score? score;
  final int averageMl;
  final int goalDays;
  final int countedDays;

  /// Days since the first record, today included.
  final int trackedDays;

  /// Average amount by hour of the day.
  final List<double> hours;

  /// Longest dry stretch of each finished day, in minutes.
  final Map<DateTime, int> longestGaps;

  int get drinks => logged.fold(0, (s, d) => s + d.entries.length);

  bool get canAnalyse => score != null;
}

/// Longest waking stretch without a drink, up to an hour before bed.
int longestGap(DayLog day, AppSettings settings) {
  final start = settings.wakeMinutes;
  final end = min(24 * 60, start + settings.activeMinutes) - 60;
  var last = start;
  var longest = 0;
  for (final e in day.entries) {
    final m = e.time.hour * 60 + e.time.minute;
    if (m > last) longest = max(longest, min(m, end) - last);
    last = max(last, m);
  }
  return max(longest, end - last);
}

/// What the AI gets to see: amounts and times, no name and no free text.
Map<String, Object?> periodDigest({
  required PeriodFacts facts,
  required PeriodFacts before,
  required AppSettings settings,
  required WaterStats stats,
  required DateTime now,
  required String languageCode,
  Map<DateTime, int> steps = const {},
}) {
  final score = facts.score;
  return {
    'period': facts.period.span.name,
    'from': dayKey(facts.period.start),
    'to': dayKey(facts.period.end),
    'today': dayKey(now),
    'locale': languageCode,
    'unit': settings.unit.name,
    'settings': settingsDigest(settings),
    'days': [
      for (final d in facts.days)
        {
          'date': dayKey(d.date),
          'weekday': d.date.weekday,
          'ml': d.totalMl,
          'goal_ml': d.goalMl,
          'drinks': d.entries.length,
          if (d.entries.isNotEmpty) ...{
            'first': clock(
              d.entries.first.time.hour * 60 + d.entries.first.time.minute,
            ),
            'last': clock(
              d.entries.last.time.hour * 60 + d.entries.last.time.minute,
            ),
          },
          'longest_gap_min': ?facts.longestGaps[d.date],
          if (d.extras.isNotEmpty)
            'special': [for (final e in d.extras) _extraText(e)],
          'steps': ?steps[d.date],
        },
    ],
    'average_ml_by_hour': [for (final h in facts.hours) h.round()],
    'previous': {
      'average_ml': before.averageMl,
      'goal_days': before.goalDays,
      'days': before.countedDays,
      'score': ?before.score?.total,
    },
    if (score != null)
      'score': {
        'total': score.total,
        'goal_reached': (score.goal * 100).round(),
        'regularity': (score.regularity * 100).round(),
        'consistency': (score.consistency * 100).round(),
      },
    'streak': {'current': stats.currentStreak, 'best': stats.bestStreak},
  };
}

/// "run 45 min +450 ml", "steps +100 ml".
String _extraText(GoalExtra e) => [
  e.kind?.name ?? e.source.name,
  if (e.minutes > 0) '${e.minutes} min',
  '+${e.ml} ml',
].join(' ');

Map<String, Object?> settingsDigest(AppSettings s) => {
  'goal_ml': s.goalMl,
  'cup_ml': s.cupMl,
  'wake': clock(s.wakeMinutes),
  'sleep': clock(s.sleepMinutes),
  'reminders': s.remindersEnabled,
  if (s.followsPlan)
    'plan': [for (final p in s.plan) '${clock(p.minutes)} ${p.ml} ml']
  else
    'reminder_interval_min': s.effectiveIntervalMinutes,
  'quiet_before_bed_min': s.quietBeforeBed,
  if (s.adaptive && s.week.isNotEmpty)
    'weekly_activities': [
      for (final a in s.week)
        {
          'kind': a.kind.name,
          'weekdays': a.days.toList()..sort(),
          'minutes': a.minutes,
          if (a.at case final at?) 'start': clock(at),
          'extra_ml': a.ml,
        },
    ],
};

/// 545 → "09:05".
String clock(int minutes) =>
    '${(minutes ~/ 60 % 24).toString().padLeft(2, '0')}:'
    '${(minutes % 60).toString().padLeft(2, '0')}';
