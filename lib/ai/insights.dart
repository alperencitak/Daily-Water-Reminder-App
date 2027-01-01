import 'dart:math';

import '../content/bilingual.dart';
import '../content/format.dart';
import '../data/models.dart';
import '../data/stats.dart';

enum InsightKind { pace, dryPart, trend, weekday, firstDrink, goal, steps }

class Insight {
  const Insight(this.kind, this.title, this.body, {this.good = false});

  final InsightKind kind;

  /// Something that goes well, not something to work on.
  final bool good;
  final Bi title;
  final Bi body;
}

/// Parts of the day used to talk about habits.
enum DayPart {
  morning(5, 12, Bi('morning', 'sabah')),
  afternoon(12, 18, Bi('afternoon', 'öğleden sonra')),
  evening(18, 29, Bi('evening', 'akşam'));

  const DayPart(this.from, this.to, this.label);

  final int from;

  /// Exclusive; values above 24 run past midnight.
  final int to;
  final Bi label;

  static DayPart of(DateTime t) {
    final h = t.hour < 5 ? t.hour + 24 : t.hour;
    return values.firstWhere((p) => h >= p.from && h < p.to);
  }
}

const _weekdays = [
  Bi('Mondays', 'pazartesi'),
  Bi('Tuesdays', 'salı'),
  Bi('Wednesdays', 'çarşamba'),
  Bi('Thursdays', 'perşembe'),
  Bi('Fridays', 'cuma'),
  Bi('Saturdays', 'cumartesi'),
  Bi('Sundays', 'pazar'),
];

/// When today's goal will be reached at the speed so far. Null while there is
/// too little to go on, or when it wouldn't happen before bed time.
DateTime? goalForecast(DayLog today, AppSettings settings, DateTime now) {
  if (today.goalMet || today.totalMl == 0) return null;
  final wake = DateTime(now.year, now.month, now.day, 0, settings.wakeMinutes);
  final first = today.entries.first.time;
  final start = first.isBefore(wake) ? first : wake;
  final elapsed = now.difference(start).inMinutes;
  if (elapsed < 60) return null;
  final minutesLeft = (today.goalMl - today.totalMl) * elapsed ~/ today.totalMl;
  final at = now.add(Duration(minutes: minutesLeft));
  final bed = wake.add(Duration(minutes: settings.activeMinutes));
  return at.isAfter(bed) ? null : at;
}

/// Observations worked out on the device from the drink log. Every sentence
/// states something measured; nothing is shown without enough data behind it.
List<Insight> buildInsights({
  required List<DayLog> history,
  required DayLog today,
  required WaterStats stats,
  required AppSettings settings,
  required DateTime now,
  Map<DateTime, int> steps = const {},
}) {
  final result = <Insight>[];
  final en = Volume(settings.unit, 'en');
  final tr = Volume(settings.unit, 'tr');
  final past = [
    for (final d in history)
      if (d.date != today.date && d.entries.isNotEmpty) d,
  ];
  DateTime back(int days) =>
      DateTime(today.date.year, today.date.month, today.date.day - days);

  // Today: will the goal be reached?
  final at = goalForecast(today, settings, now);
  if (at != null) {
    final clock =
        '${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}';
    result.add(
      Insight(
        InsightKind.pace,
        const Bi('On track', 'Yolundasın'),
        Bi(
          'At this pace you reach your goal around $clock.',
          'Bu tempoyla hedefine $clock gibi ulaşırsın.',
        ),
        good: true,
      ),
    );
  } else if (!today.goalMet &&
      today.totalMl > 0 &&
      now.difference(today.entries.first.time).inMinutes >= 60 &&
      !settings.isAsleep(now)) {
    final bed = DateTime(
      now.year,
      now.month,
      now.day,
      0,
      settings.wakeMinutes + settings.activeMinutes,
    );
    final hours = max(1, bed.difference(now).inMinutes / 60);
    final perHour = (today.goalMl - today.totalMl) / hours;
    // Never suggest rushing to catch up.
    if (perHour <= 400) {
      result.add(
        Insight(
          InsightKind.pace,
          const Bi('A little behind', 'Biraz geridesin'),
          Bi(
            'About ${en(perHour)} an hour until bed gets you there.',
            'Yatana kadar saatte ${tr(perHour)} kadarı yeter.',
          ),
        ),
      );
    }
  }

  final month = past.where((d) => !d.date.isBefore(back(28))).toList();
  if (month.length >= 5) {
    // The part of the day with the smallest share.
    final byPart = {for (final p in DayPart.values) p: 0};
    var total = 0;
    for (final d in month) {
      for (final e in d.entries) {
        byPart.update(DayPart.of(e.time), (v) => v + e.ml);
        total += e.ml;
      }
    }
    final driest = byPart.entries.reduce((a, b) => a.value <= b.value ? a : b);
    final share = (driest.value * 100 / max(1, total)).round();
    if (share < 25) {
      result.add(
        Insight(
          InsightKind.dryPart,
          Bi(
            'You drink least in the ${driest.key.label.en}',
            'En az ${driest.key.label.tr} içiyorsun',
          ),
          share == 0
              ? const Bi(
                  'There is hardly any record from these hours. One glass there '
                      'evens things out.',
                  'Bu saatlerde neredeyse hiç kaydın yok. Araya bir bardak '
                      'eklemek dengeyi kurar.',
                )
              : Bi(
                  'Only $share% of what you drink falls in the '
                      '${driest.key.label.en}. One extra glass there evens '
                      'things out.',
                  'İçtiklerinin sadece %$share kadarı bu saatlere düşüyor. '
                      'Araya bir bardak eklemek dengeyi kurar.',
                ),
        ),
      );
    }

    final firsts = [
      for (final d in month)
        d.entries.first.time.hour * 60 + d.entries.first.time.minute,
    ];
    final averageFirst = firsts.reduce((a, b) => a + b) ~/ firsts.length;
    if (averageFirst - settings.wakeMinutes > 120) {
      final clock =
          '${(averageFirst ~/ 60).toString().padLeft(2, '0')}:${(averageFirst % 60).toString().padLeft(2, '0')}';
      result.add(
        Insight(
          InsightKind.firstDrink,
          const Bi('Late first glass', 'İlk bardak geç geliyor'),
          Bi(
            'Your first drink is around $clock on average. A glass right after '
                'waking up is the easiest one of the day.',
            'İlk içeceğin ortalama $clock civarında. Uyanır uyanmaz içilen '
                'bardak günün en kolayıdır.',
          ),
        ),
      );
    }
  }

  // This week against the one before.
  int? average(int from, int to) {
    final days = past.where(
      (d) => !d.date.isBefore(back(from)) && d.date.isBefore(back(to)),
    );
    if (days.length < 4) return null;
    return days.fold<int>(0, (s, d) => s + d.totalMl) ~/ days.length;
  }

  final thisWeek = average(7, 0);
  final lastWeek = average(14, 7);
  if (thisWeek != null && lastWeek != null && lastWeek > 0) {
    final change = ((thisWeek - lastWeek) * 100 / lastWeek).round();
    if (change.abs() >= 8) {
      final up = change > 0;
      result.add(
        Insight(
          InsightKind.trend,
          up
              ? const Bi(
                  'Drinking more than before',
                  'Eskisinden çok içiyorsun',
                )
              : const Bi(
                  'Drinking less than before',
                  'Eskisinden az içiyorsun',
                ),
          Bi(
            'You averaged ${en(thisWeek)} a day this week, '
                '${change.abs()}% ${up ? 'more' : 'less'} than the week before.',
            'Bu hafta günde ortalama ${tr(thisWeek)} içtin, önceki haftadan '
                '%${change.abs()} ${up ? 'fazla' : 'az'}.',
          ),
          good: up,
        ),
      );
    }
  }

  // A weekday that is clearly harder than the rest.
  if (past.length >= 21) {
    final sums = List.filled(7, 0.0);
    final counts = List.filled(7, 0);
    for (final d in past.where((d) => !d.date.isBefore(back(56)))) {
      sums[d.date.weekday - 1] += d.progress;
      counts[d.date.weekday - 1]++;
    }
    var worst = -1;
    var all = 0.0;
    var n = 0;
    for (var i = 0; i < 7; i++) {
      all += sums[i];
      n += counts[i];
      if (counts[i] < 3) continue;
      if (worst < 0 || sums[i] / counts[i] < sums[worst] / counts[worst]) {
        worst = i;
      }
    }
    if (worst >= 0 && n > 0) {
      final gap = all / n - sums[worst] / counts[worst];
      if (gap > 0.12) {
        final percent = (sums[worst] / counts[worst] * 100).round();
        result.add(
          Insight(
            InsightKind.weekday,
            Bi(
              '${_weekdays[worst].en} are the hardest',
              'En zor günün ${_weekdays[worst].tr}',
            ),
            Bi(
              'You reach $percent% of your goal on average then. A bottle on '
                  'the desk helps.',
              'O günlerde ortalama hedefinin %$percent kadarına ulaşıyorsun. '
                  'Masaya bir şişe koymak işe yarar.',
            ),
          ),
        );
      }
    }
  }

  // A goal nobody reaches isn't a goal.
  final twoWeeks = past.where((d) => !d.date.isBefore(back(14))).toList();
  if (twoWeeks.length >= 7) {
    final met = twoWeeks.where((d) => d.goalMet).length;
    if (met <= twoWeeks.length ~/ 5) {
      result.add(
        Insight(
          InsightKind.goal,
          const Bi('Try a smaller step', 'Daha küçük bir adım dene'),
          Bi(
            'You met your goal on $met of the last ${twoWeeks.length} days. A '
                'slightly lower goal you can keep beats a high one you miss.',
            'Son ${twoWeeks.length} günün $met gününde hedefe ulaştın. '
                'Tutturabildiğin biraz düşük bir hedef, kaçırdığın yüksek '
                'hedeften iyidir.',
          ),
        ),
      );
    }
  }

  // Busy days against quiet ones, when the step counter is on.
  final walked = [
    for (final d in past)
      if ((steps[d.date] ?? 0) > 500) (d, steps[d.date]!),
  ]..sort((a, b) => a.$2.compareTo(b.$2));
  if (walked.length >= 6) {
    final half = walked.length ~/ 2;
    int mean(Iterable<(DayLog, int)> days) =>
        days.fold(0, (s, d) => s + d.$1.totalMl) ~/ days.length;
    final quiet = mean(walked.take(half));
    final busy = mean(walked.skip(walked.length - half));
    final gap = busy - quiet;
    if (gap.abs() >= 150) {
      result.add(
        Insight(
          InsightKind.steps,
          gap > 0
              ? const Bi(
                  'You keep up when you walk',
                  'Yürüyünce daha çok içiyorsun',
                )
              : const Bi(
                  'Active days run short',
                  'Hareketli günlerde eksik kalıyor',
                ),
          Bi(
            'On your most active days you drink ${en(gap.abs())} '
                '${gap > 0 ? 'more' : 'less'} than on quiet ones.',
            'En hareketli günlerinde, sakin günlere göre ${tr(gap.abs())} '
                '${gap > 0 ? 'fazla' : 'daha az'} içiyorsun.',
          ),
          good: gap > 0,
        ),
      );
    }
  }
  return result;
}
