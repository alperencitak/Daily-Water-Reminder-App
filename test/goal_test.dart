import 'package:flutter_test/flutter_test.dart';
import 'package:remindertodrinkwaterapp/data/activities.dart';
import 'package:remindertodrinkwaterapp/data/goal.dart';
import 'package:remindertodrinkwaterapp/data/models.dart';
import 'package:remindertodrinkwaterapp/data/pace.dart';
import 'package:remindertodrinkwaterapp/data/water_repository.dart';
import 'package:remindertodrinkwaterapp/services/notification_service.dart';
import 'package:remindertodrinkwaterapp/state/app_state.dart';
import 'package:remindertodrinkwaterapp/ui/settings/export.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Awake from 9 to 23.
  const settings = AppSettings(goalMl: 2000, adaptive: true);
  final day = DateTime(2026, 11, 12); // a Thursday
  DateTime at(int h, [int m = 0]) => DateTime(2026, 11, 12, h, m);

  const gym = WeeklyActivity(id: 1, kind: ActivityKind.gym, days: {1, 4});
  const walk = WeeklyActivity(
    id: 2,
    kind: ActivityKind.walk,
    days: {4, 7},
    minutes: 120,
  );

  test('the pace runs from waking up to an hour before bed', () {
    final today = dayWith(day);
    expect(paceNow(today, settings, at(8)), 0);
    expect(paceNow(today, settings, at(9)), 0);
    expect(paceNow(today, settings, at(15, 30)), 1000);
    expect(paceNow(today, settings, at(22)), 2000);
    expect(paceNow(today, settings, at(23, 30)), 2000);
  });

  test('being behind is a share of the goal, and over once it is met', () {
    expect(lagNow(dayWith(day), settings, at(15, 30)), 0.5);
    final some = dayWith(day, drinks: [(10, 1200)]);
    expect(lagNow(some, settings, at(15, 30)), 0);
    final done = dayWith(day, drinks: [(10, 2000)]);
    expect(lagNow(done, settings, at(22)), 0);
  });

  group('the recommended goal', () {
    test('grows with weight and activity', () {
      expect(
        recommendedGoal(80, Activity.moving),
        greaterThan(recommendedGoal(60, Activity.moving)),
      );
      expect(
        recommendedGoal(70, Activity.hard),
        greaterThan(recommendedGoal(70, Activity.calm)),
      );
    });

    test('is a round number between the lowest goal and four litres', () {
      for (final activity in Activity.values) {
        for (var kg = 20; kg <= 250; kg += 7) {
          final goal = recommendedGoal(kg, activity);
          expect(goal % 50, 0);
          expect(goal, inInclusiveRange(minGoalMl, 4000));
        }
      }
    });
  });

  group('what an activity adds', () {
    test('grows with time and effort, in steps of 50 ml', () {
      for (final kind in ActivityKind.weekly) {
        var last = 0;
        for (final minutes in [15, 45, 90, 240]) {
          final ml = kind.mlFor(minutes);
          expect(ml % 50, 0);
          expect(ml, inInclusiveRange(50, 1500));
          expect(ml, greaterThanOrEqualTo(last), reason: kind.name);
          last = ml;
        }
        expect(
          kind.mlFor(60, Effort.hard),
          greaterThan(kind.mlFor(60, Effort.easy)),
        );
      }
    });

    test('is a fixed amount for things that last all day', () {
      expect(ActivityKind.hot.mlFor(15), ActivityKind.hot.mlFor(600));
      expect(ActivityKind.weekly, isNot(contains(ActivityKind.hot)));
      expect(ActivityKind.weekly, isNot(contains(ActivityKind.travel)));
    });

    test('has a name in both languages', () {
      for (final lang in ['tr', 'en']) {
        final names = {for (final k in ActivityKind.values) k.title.of(lang)};
        expect(names, hasLength(ActivityKind.values.length));
      }
    });

    test('for steps leaves out an ordinary day and counted walks', () {
      expect(stepExtraMl(0, const []), 0);
      expect(stepExtraMl(freeSteps + 999, const []), 0);
      expect(stepExtraMl(freeSteps + 3000, const []), 150);
      expect(stepExtraMl(80000, const []), 750);
      // Two hours of walking are 12,600 steps that already count.
      final planned = [GoalExtra.planned(walk)];
      expect(stepExtraMl(freeSteps + 12000, planned), 0);
      expect(stepExtraMl(freeSteps + 15000, planned), 100);
    });

    test('for heat starts at 24 degrees', () {
      expect(heatExtraMl(-5), 0);
      expect(heatExtraMl(23.9), 0);
      expect([24, 28, 32, 36, 45].map(heatExtraMl), [150, 300, 450, 600, 600]);
    });
  });

  group('a day', () {
    final week = settings.copyWith(week: const [gym, walk]);

    test('takes over the activities planned for it', () {
      expect(week.goalOn(DateTime(2026, 11, 10)), 2000); // Tuesday
      expect(week.goalOn(DateTime(2026, 11, 9)), 2000 + gym.ml); // Monday
      expect(week.goalOn(day), 2000 + gym.ml + walk.ml);
    });

    test('never asks for more than two litres on top', () {
      final hard = settings.copyWith(
        week: const [
          WeeklyActivity(
            id: 1,
            kind: ActivityKind.sauna,
            days: {4},
            minutes: 240,
          ),
          WeeklyActivity(
            id: 2,
            kind: ActivityKind.run,
            days: {4},
            minutes: 240,
          ),
        ],
      );
      expect(hard.goalOn(day), 2000 + maxExtraMl);
      expect(hard.copyWith(goalMl: 6000).goalOn(day), maxGoalMl);
    });

    test('keeps its extras in storage', () {
      final log = dayWith(day, drinks: [(9, 300)])
          .copyWith(skipped: {1})
          .synced(week)
          .withExtra(ExtraSource.steps, 150)
          .withExtra(ExtraSource.weather, 300);
      final again = DayLog.fromJson(day, log.toJson());
      expect(again.extras, log.extras);
      expect(again.skipped, {1});
      expect(again.baseGoalMl, 2000);
      expect(again.goalMl, 2000 + walk.ml + 450);
    });

    test('from an older version has no extras', () {
      final old = DayLog.fromJson(day, {
        'g': 1800,
        'e': [
          [day.millisecondsSinceEpoch, 200],
        ],
      });
      expect(old.goalMl, 1800);
      expect(old.extras, isEmpty);
    });

    test('ignores activities it does not know', () {
      final again = AppSettings.fromJson({
        'week': [
          gym.toJson(),
          {
            'i': 9,
            'k': 'quidditch',
            'd': [1],
          },
          'rubbish',
        ],
      });
      expect(again.week.single.kind, ActivityKind.gym);
      expect(again.week.single.toJson(), gym.toJson());
    });
  });

  group('AppState', () {
    late AppState state;

    setUp(() async {
      useMemoryStorage();
      mockNotifications();
      appNow = () => at(12);
      await WaterRepository().saveSettings(settings);
      state = AppState(WaterRepository(), NotificationService.instance);
      await state.refresh();
      state.loaded = true;
    });
    tearDown(() {
      state.dispose();
      appNow = DateTime.now;
    });

    /// The goal now, and the same after a restart.
    Future<int> goal() async {
      final stored = await WaterRepository().loadDay(
        at(13),
        await WaterRepository().loadSettings(),
      );
      expect(stored.goalMl, state.today.goalMl);
      return state.today.goalMl;
    }

    test('a planned activity raises today right away', () async {
      await state.saveActivity(gym);
      expect(await goal(), 2000 + gym.ml);
      await state.saveActivity(
        const WeeklyActivity(
          id: 1,
          kind: ActivityKind.gym,
          days: {4},
          minutes: 120,
        ),
      );
      expect(state.settings.week, hasLength(1));
      expect(await goal(), 2900);
      await state.removeActivity(state.settings.week.single);
      expect(await goal(), 2000);
    });

    test('a skipped activity counts for nothing today, only today', () async {
      await state.saveActivity(gym);
      await state.removeExtra(state.today.extras.single);
      expect(await goal(), 2000);
      expect(state.settings.goalOn(DateTime(2026, 11, 19)), 2000 + gym.ml);
      // Drinking doesn't bring it back.
      await state.addDrink(200);
      expect(await goal(), 2000);
      await state.unskip(1);
      expect(await goal(), 2000 + gym.ml);
    });

    test('something out of the ordinary can be added and undone', () async {
      final extra = await state.addExtra(ActivityKind.run, 60, Effort.medium);
      expect(await goal(), 2600);
      await state.addExtra(ActivityKind.hot, 60, Effort.hard);
      expect(await goal(), 2900);
      await state.removeExtra(extra);
      expect(await goal(), 2300);
      // Tomorrow is an ordinary day.
      appNow = () => DateTime(2026, 11, 13, 8);
      await state.refresh();
      expect(state.today.goalMl, 2000);
      expect(state.dayLog(day).goalMl, 2300);
    });

    test('steps raise the goal, unless a walk is behind them', () async {
      await state.stepsChanged(9200);
      expect(await goal(), 2200);
      await state.addExtra(ActivityKind.walk, 60, Effort.medium);
      expect(state.today.extra(ExtraSource.steps), isNull);
      expect(await goal(), 2250);
      await state.updateSettings(
        state.settings.copyWith(stepsRaiseGoal: false),
      );
      await state.stepsChanged(20000);
      expect(await goal(), 2250);
    });

    test('a goal that has been reached stays reached', () async {
      await state.stepsChanged(6000);
      await state.addDrink(2050);
      expect(state.today.goalMet, isTrue);
      await state.stepsChanged(15000);
      expect(await goal(), 2050);
      expect(state.today.goalMet, isTrue);
    });

    test('a restart keeps steps and heat until they are read again', () async {
      await state.updateSettings(state.settings.copyWith(heatRaisesGoal: true));
      await state.stepsChanged(8000);
      await state.heatChanged(33);
      expect(await goal(), 2600);

      final again = AppState(WaterRepository(), NotificationService.instance);
      await again.refresh();
      again.loaded = true;
      await again.stepsChanged(8100);
      expect(again.today.goalMl, 2600);
      await again.heatChanged(null);
      expect(again.today.goalMl, 2150);
      again.dispose();
    });

    test('without Plus only what is added by hand counts', () async {
      await state.updateSettings(
        state.settings.copyWith(week: const [gym], heatRaisesGoal: true),
      );
      await state.stepsChanged(9200);
      await state.heatChanged(33);
      expect(await goal(), greaterThan(2450));

      await state.setAdaptive(false);
      expect(await goal(), 2000);
      expect(state.settings.week, [gym]);
      await state.stepsChanged(12000);
      await state.heatChanged(35);
      expect(await goal(), 2000);
      await state.addExtra(ActivityKind.walk, 60, Effort.medium);
      expect(await goal(), greaterThan(2000));
    });

    test('heat only counts when it was asked for', () async {
      await state.heatChanged(38);
      expect(await goal(), 2000);
    });

    test('another usual goal keeps the extras', () async {
      await state.saveActivity(gym);
      await state.addExtra(ActivityKind.travel, 60, Effort.medium);
      await state.updateSettings(state.settings.copyWith(goalMl: 2500));
      expect(await goal(), 2500 + gym.ml + 250);
    });
  });

  test('the export has one line per drink', () {
    final lines = logToCsv([
      dayWith(DateTime(2026, 3, 5), drinks: [(8, 200), (14, 300)]),
      dayWith(DateTime(2026, 3, 6), goal: 2500, drinks: [(9, 200)]),
    ]).split('\r\n');
    expect(lines, [
      'date,time,ml,day_goal_ml',
      '2026-03-05,08:00,200,2000',
      '2026-03-05,14:00,300,2000',
      '2026-03-06,09:00,200,2500',
      '',
    ]);
  });
}
