import 'dart:math';

import '../content/bilingual.dart';
import '../content/format.dart';
import '../data/models.dart';
import 'insights.dart';
import 'period.dart';

enum FindingKind { strength, pattern, risk }

class Finding {
  const Finding(this.kind, this.title, this.detail);

  final FindingKind kind;
  final String title;
  final String detail;
}

/// A change the analysis suggests. The user applies it with one tap.
sealed class Advice {
  const Advice();

  Map<String, Object> toJson();

  /// Null for anything unknown or out of range: the AI doesn't get to set
  /// values the app itself wouldn't offer.
  static Advice? fromJson(Object? json) => switch (json) {
    {'type': 'set_goal', 'ml': final int ml}
        when ml >= minGoalMl && ml <= maxGoalMl =>
      GoalAdvice(ml),
    {'type': 'set_interval', 'minutes': final int m} when m >= 30 && m <= 240 =>
      IntervalAdvice(m),
    {'type': 'set_quiet', 'minutes': final int m} when m >= 30 && m <= 180 =>
      QuietAdvice(m),
    {'type': 'make_plan'} => const PlanAdvice(),
    _ => null,
  };
}

class GoalAdvice extends Advice {
  const GoalAdvice(this.ml);

  final int ml;

  @override
  Map<String, Object> toJson() => {'type': 'set_goal', 'ml': ml};
}

class IntervalAdvice extends Advice {
  const IntervalAdvice(this.minutes);

  final int minutes;

  @override
  Map<String, Object> toJson() => {'type': 'set_interval', 'minutes': minutes};
}

/// Keep the last [minutes] before bed free of reminders.
class QuietAdvice extends Advice {
  const QuietAdvice(this.minutes);

  final int minutes;

  @override
  Map<String, Object> toJson() => {'type': 'set_quiet', 'minutes': minutes};
}

/// Build a personal plan.
class PlanAdvice extends Advice {
  const PlanAdvice();

  @override
  Map<String, Object> toJson() => {'type': 'make_plan'};
}

/// The written analysis of one week or month.
class Analysis {
  const Analysis({
    required this.headline,
    required this.summary,
    required this.findings,
    required this.outlook,
    required this.advice,
    required this.byAi,
    required this.createdAt,
  });

  final String headline;
  final String summary;
  final List<Finding> findings;

  /// What to go for next.
  final String outlook;
  final List<Advice> advice;

  /// False for the one worked out on the phone.
  final bool byAi;
  final DateTime createdAt;

  Map<String, Object> toJson() => {
    'headline': headline,
    'summary': summary,
    'findings': [
      for (final f in findings)
        {'kind': f.kind.name, 'title': f.title, 'detail': f.detail},
    ],
    'outlook': outlook,
    'actions': [for (final a in advice) a.toJson()],
    'by_ai': byAi,
    'at': createdAt.millisecondsSinceEpoch,
  };

  /// Reads both the server's answer and the stored copy.
  factory Analysis.fromJson(Map<String, dynamic> json, {DateTime? now}) =>
      Analysis(
        headline: json['headline'] as String? ?? '',
        summary: json['summary'] as String? ?? '',
        findings: [
          for (final f in json['findings'] as List<dynamic>? ?? const [])
            if (f is Map)
              Finding(
                FindingKind.values.asNameMap()[f['kind']] ??
                    FindingKind.pattern,
                f['title'] as String? ?? '',
                f['detail'] as String? ?? '',
              ),
        ],
        outlook: json['outlook'] as String? ?? '',
        advice: [
          for (final a in json['actions'] as List<dynamic>? ?? const [])
            ?Advice.fromJson(a),
        ],
        byAi: json['by_ai'] as bool? ?? true,
        createdAt: switch (json['at']) {
          final int ms => DateTime.fromMillisecondsSinceEpoch(ms),
          _ => now ?? DateTime.now(),
        },
      );
}

/// The analysis without AI: the same shape, from fixed rules.
Analysis localAnalysis({
  required PeriodFacts facts,
  required PeriodFacts before,
  required List<Insight> insights,
  required AppSettings settings,
  required DateTime now,
  required String languageCode,
}) {
  final v = Volume(settings.unit, languageCode);
  String t(String en, String tr) => languageCode == 'tr' ? tr : en;
  final score = facts.score?.total ?? 0;
  final met = facts.goalDays;
  final days = max(1, facts.countedDays);

  final headline = switch (score) {
    >= 85 => t('A strong one', 'Güçlü bir dönem'),
    >= 65 => t('Solid, with room to grow', 'Sağlam, biraz daha yolu var'),
    >= 45 => t('Half way there', 'Yolun yarısı tamam'),
    _ => t('A dry one', 'Kurak geçti'),
  };
  final change = before.averageMl == 0
      ? null
      : ((facts.averageMl - before.averageMl) * 100 / before.averageMl).round();
  final summary = [
    t(
      'You averaged ${v(facts.averageMl)} a day and reached your goal on '
          '$met of $days days.',
      'Günde ortalama ${v(facts.averageMl)} içtin ve $days günün $met '
          'gününde hedefine ulaştın.',
    ),
    if (change != null && change.abs() >= 5)
      t(
        'That is ${change.abs()}% ${change > 0 ? 'more' : 'less'} than the '
            'period before.',
        'Bu, bir önceki döneme göre %${change.abs()} '
            '${change > 0 ? 'fazla' : 'az'}.',
      ),
  ].join(' ');

  final gaps = facts.longestGaps.values;
  final gap = gaps.isEmpty ? 0 : gaps.reduce((a, b) => a + b) ~/ gaps.length;
  final advice = <Advice>[
    if (met <= days ~/ 5 && settings.goalMl - 300 >= minGoalMl)
      GoalAdvice((settings.goalMl - 300) ~/ 100 * 100),
    if (gap > 240) const PlanAdvice(),
  ];
  return Analysis(
    headline: headline,
    summary: summary,
    findings: [
      if (gap >= 60)
        Finding(
          gap > 240 ? FindingKind.risk : FindingKind.strength,
          t('Longest dry stretch', 'En uzun susuz ara'),
          t(
            'About ${gap ~/ 60} hours a day on average. '
                '${gap > 240 ? 'Splitting it with one glass helps most.' : 'That is a good rhythm.'}',
            'Günde ortalama ${gap ~/ 60} saat kadar. '
                '${gap > 240 ? 'Araya tek bir bardak koymak en çok işe yarayan şey.' : 'Güzel bir ritim.'}',
          ),
        ),
      for (final i in insights.where((i) => i.kind != InsightKind.pace).take(3))
        Finding(
          i.good ? FindingKind.strength : FindingKind.pattern,
          i.title.of(languageCode),
          i.body.of(languageCode),
        ),
    ],
    outlook: score >= 85
        ? t(
            'Keep the rhythm. There is nothing to fix.',
            'Ritmini koru. Düzeltecek bir şey yok.',
          )
        : t(
            'Aim for ${min(days, met + 1)} goal days next time.',
            'Sırada ${min(days, met + 1)} gün hedefe ulaşmak var.',
          ),
    advice: advice,
    byAi: false,
    createdAt: now,
  );
}

/// One glass of a plan, with the reason for its place.
class PlanStep {
  const PlanStep(this.minutes, this.ml, this.note);

  final int minutes;
  final int ml;
  final String note;
}

/// When to drink how much.
class WaterPlan {
  const WaterPlan({
    required this.steps,
    required this.summary,
    required this.byAi,
  });

  final List<PlanStep> steps;
  final String summary;
  final bool byAi;

  int get totalMl => steps.fold(0, (s, p) => s + p.ml);

  List<PlanSlot> get slots => [
    for (final s in steps) PlanSlot(s.minutes, s.ml),
  ];

  Map<String, Object> toJson() => {
    'summary': summary,
    'slots': [
      for (final s in steps)
        {'time': clock(s.minutes), 'ml': s.ml, 'note': s.note},
    ],
    'by_ai': byAi,
  };

  /// Null when there is nothing usable in it.
  static WaterPlan? fromJson(Map<String, dynamic> json) {
    final steps = <PlanStep>[];
    for (final s in json['slots'] as List<dynamic>? ?? const []) {
      if (s is! Map) continue;
      final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch('${s['time']}');
      final ml = s['ml'];
      if (m == null || ml is! int || ml < minCupMl || ml > 600) continue;
      steps.add(
        PlanStep(
          int.parse(m[1]!) % 24 * 60 + min(59, int.parse(m[2]!)),
          ml,
          s['note'] as String? ?? '',
        ),
      );
    }
    if (steps.length < 3) return null;
    return WaterPlan(
      steps: steps,
      summary: json['summary'] as String? ?? '',
      byAi: json['by_ai'] as bool? ?? true,
    );
  }
}

/// A plan from fixed rules: a larger first glass, one with each meal, nothing
/// in the last hour and a half.
WaterPlan localPlan(AppSettings settings, String languageCode) {
  String t(Bi text) => text.of(languageCode);
  final span = settings.activeMinutes - 90;
  final count = (settings.goalMl / 300).round().clamp(5, 11);
  final each = (settings.goalMl / count / 10).round() * 10;
  var left = settings.goalMl;
  final steps = <PlanStep>[];
  for (var i = 0; i < count; i++) {
    // A little denser in the first half of the day.
    final share = pow(i / (count - 1), 1.12) * (span - 15) + 15;
    final minutes = settings.wakeMinutes + (share / 5).round() * 5;
    final ml = i == count - 1 ? left : each;
    left -= ml;
    final hour = minutes ~/ 60 % 24;
    steps.add(
      PlanStep(
        minutes % (24 * 60),
        max(minCupMl, ml),
        t(
          i == 0
              ? const Bi('Right after waking up', 'Uyanır uyanmaz')
              : i == count - 1
              ? const Bi(
                  'Last one, well before bed',
                  'Son bardak, yatmadan epey önce',
                )
              : hour >= 12 && hour < 14
              ? const Bi('Around lunch', 'Öğle yemeği civarı')
              : hour >= 18 && hour < 20
              ? const Bi('Around dinner', 'Akşam yemeği civarı')
              : hour < 12
              ? const Bi('Morning', 'Öğleden önce')
              : hour < 18
              ? const Bi('Afternoon', 'Öğleden sonra')
              : const Bi('Evening', 'Akşam'),
        ),
      ),
    );
  }
  return WaterPlan(
    steps: steps,
    summary: t(
      const Bi(
        'Spread evenly over your waking hours, with the last hour and a half '
            'left free.',
        'Uyanık olduğun saatlere dengeli dağıtıldı, yatmadan önceki bir buçuk '
            'saat boş bırakıldı.',
      ),
    ),
    byAi: false,
  );
}

/// What the AI read from a photo of a glass or bottle.
class Measurement {
  const Measurement({
    required this.found,
    required this.container,
    required this.ml,
    required this.sure,
    required this.note,
  });

  final bool found;
  final String container;
  final int ml;

  /// False when the user should have a second look.
  final bool sure;
  final String note;

  factory Measurement.fromJson(Map<String, dynamic> json) {
    final ml = json['ml'] as int? ?? 0;
    return Measurement(
      found: (json['found'] as bool? ?? false) && ml >= minCupMl,
      container: json['container'] as String? ?? '',
      ml: ml.clamp(minCupMl, maxCupMl),
      sure: json['confidence'] != 'low',
      note: json['note'] as String? ?? '',
    );
  }
}
