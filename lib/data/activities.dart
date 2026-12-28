import 'package:flutter/widgets.dart';

import '../content/bilingual.dart';
import '../ui/icons.dart';

/// Things that make people need more water. The enum name is written to storage.
enum ActivityKind {
  walk(AppIcons.footprints, Bi('Walk', 'Yürüyüş'), 250, stepsPerMinute: 105),
  run(AppIcons.zap, Bi('Running', 'Koşu'), 600, stepsPerMinute: 160),
  gym(AppIcons.dumbbell, Bi('Gym', 'Spor salonu'), 450),
  cycling(AppIcons.bike, Bi('Cycling', 'Bisiklet'), 500),
  football(
    AppIcons.volleyball,
    Bi('Team sport', 'Takım sporu'),
    650,
    stepsPerMinute: 110,
  ),
  swim(AppIcons.waves, Bi('Swimming', 'Yüzme'), 450),
  yoga(AppIcons.flower2, Bi('Yoga, pilates', 'Yoga, pilates'), 250),
  dance(AppIcons.music, Bi('Dancing', 'Dans'), 450, stepsPerMinute: 90),
  tennis(
    AppIcons.circleDot,
    Bi('Tennis, padel', 'Tenis, padel'),
    550,
    stepsPerMinute: 80,
  ),
  hike(
    AppIcons.mountain,
    Bi('Hiking', 'Doğa yürüyüşü'),
    450,
    stepsPerMinute: 100,
  ),
  fight(AppIcons.swords, Bi('Martial arts', 'Dövüş sporu'), 650),
  work(AppIcons.hammer, Bi('Physical work', 'Bedensel iş'), 300),
  sauna(AppIcons.bath, Bi('Sauna, hammam', 'Sauna, hamam'), 900),
  other(AppIcons.activity, Bi('Other', 'Diğer'), 400),

  /// These two last the whole day.
  hot(AppIcons.thermometerSun, Bi('Hot day', 'Sıcak gün'), 0, wholeDayMl: 300),
  travel(
    AppIcons.plane,
    Bi('Flight, long trip', 'Uçak, uzun yol'),
    0,
    wholeDayMl: 250,
  );

  const ActivityKind(
    this.icon,
    this.title,
    this.mlPerHour, {
    this.stepsPerMinute = 0,
    this.wholeDayMl = 0,
  });

  final IconData icon;
  final Bi title;

  /// Water lost on top of an ordinary hour at a medium effort. On the careful
  /// side of the 0.4 to 0.8 litres an hour that sports medicine works with.
  final int mlPerHour;

  /// Lets counted steps of a planned walk not raise the goal a second time.
  final int stepsPerMinute;
  final int wholeDayMl;

  bool get isWholeDay => wholeDayMl > 0;

  /// In steps of 50 ml: anything finer would only look exact.
  int mlFor(int minutes, [Effort effort = Effort.medium]) => isWholeDay
      ? wholeDayMl
      : ((mlPerHour * minutes / 60 * effort.factor / 50).round() * 50).clamp(
          50,
          1500,
        );

  static ActivityKind? of(Object? name) => values.asNameMap()[name];

  /// What can be repeated every week.
  static final weekly = [
    for (final k in values)
      if (!k.isWholeDay) k,
  ];
}

enum Effort {
  easy(0.75),
  medium(1),
  hard(1.3);

  const Effort(this.factor);

  final double factor;
}

/// How many of them the free version holds.
const freeActivities = 2;

/// Something done on the same days every week.
class WeeklyActivity {
  const WeeklyActivity({
    required this.id,
    required this.kind,
    required this.days,
    this.minutes = 60,
    this.effort = Effort.medium,
    this.at,
  });

  final int id;
  final ActivityKind kind;

  /// [DateTime.monday] to [DateTime.sunday].
  final Set<int> days;
  final int minutes;
  final Effort effort;

  /// Start as minutes after midnight, for the reminders before and after it.
  /// Null when it differs.
  final int? at;

  int get ml => kind.mlFor(minutes, effort);

  Map<String, Object> toJson() => {
    'i': id,
    'k': kind.name,
    'd': days.toList()..sort(),
    'm': minutes,
    if (effort != Effort.medium) 'f': effort.name,
    'a': ?at,
  };

  static WeeklyActivity? fromJson(Object? json) {
    if (json is! Map) return null;
    final kind = ActivityKind.of(json['k']);
    final id = json['i'];
    if (kind == null || id is! int) return null;
    return WeeklyActivity(
      id: id,
      kind: kind,
      days: {
        for (final d in json['d'] as List<dynamic>? ?? const [])
          if (d is int && d >= 1 && d <= 7) d,
      },
      minutes: json['m'] as int? ?? 60,
      effort: Effort.values.asNameMap()[json['f']] ?? Effort.medium,
      at: json['a'] as int?,
    );
  }
}

/// Where an addition to today's goal comes from. Written to storage by name.
enum ExtraSource { planned, once, steps, weather }

/// Water added to the usual goal of one day.
class GoalExtra {
  const GoalExtra({
    required this.source,
    required this.ml,
    this.kind,
    this.minutes = 0,
    this.planId,
  });

  factory GoalExtra.planned(WeeklyActivity a) => GoalExtra(
    source: ExtraSource.planned,
    ml: a.ml,
    kind: a.kind,
    minutes: a.minutes,
    planId: a.id,
  );

  final ExtraSource source;
  final int ml;

  /// Null for steps and the weather.
  final ActivityKind? kind;
  final int minutes;

  /// The [WeeklyActivity] behind a planned one.
  final int? planId;

  Map<String, Object> toJson() => {
    's': source.name,
    'ml': ml,
    'k': ?kind?.name,
    if (minutes > 0) 'm': minutes,
    'p': ?planId,
  };

  static GoalExtra? fromJson(Object? json) {
    if (json is! Map) return null;
    final source = ExtraSource.values.asNameMap()[json['s']];
    final ml = json['ml'];
    if (source == null || ml is! int) return null;
    return GoalExtra(
      source: source,
      ml: ml,
      kind: ActivityKind.of(json['k']),
      minutes: json['m'] as int? ?? 0,
      planId: json['p'] as int?,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GoalExtra &&
      other.source == source &&
      other.ml == ml &&
      other.kind == kind &&
      other.minutes == minutes &&
      other.planId == planId;

  @override
  int get hashCode => Object.hash(source, ml, kind, minutes, planId);
}

/// An ordinary day on foot is already part of the usual goal.
const freeSteps = 5000;

/// Extra water for [steps] steps: 50 ml for every further 1,000. Steps that
/// belong to the walks and runs in [extras] are left out, as those have been
/// counted.
int stepExtraMl(int steps, Iterable<GoalExtra> extras) {
  final counted = extras.fold(
    0,
    (sum, e) => sum + (e.kind?.stepsPerMinute ?? 0) * e.minutes,
  );
  return (((steps - freeSteps - counted) ~/ 1000) * 50).clamp(0, 750);
}

/// Extra water for a day that gets as warm as [maxCelsius].
int heatExtraMl(num maxCelsius) => switch (maxCelsius) {
  >= 36 => 600,
  >= 32 => 450,
  >= 28 => 300,
  >= 24 => 150,
  _ => 0,
};
