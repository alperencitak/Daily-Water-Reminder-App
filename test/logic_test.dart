import 'package:flutter_test/flutter_test.dart';
import 'package:remindertodrinkwaterapp/content/format.dart';
import 'package:remindertodrinkwaterapp/content/messages.dart';
import 'package:remindertodrinkwaterapp/data/activities.dart';
import 'package:remindertodrinkwaterapp/data/models.dart';
import 'package:remindertodrinkwaterapp/data/stats.dart';
import 'package:remindertodrinkwaterapp/services/reminder_planner.dart';

DayLog _day(DateTime date, {int goal = 2000, List<int> drinks = const []}) =>
    DayLog(
      date: dateOnly(date),
      goalMl: goal,
      entries: [for (final ml in drinks) DrinkEntry(date, ml)],
    );

void main() {
  group('planReminders', () {
    const settings = AppSettings(
      goalMl: 2000,
      cupMl: 250,
      wakeMinutes: 9 * 60,
      sleepMinutes: 21 * 60,
      intervalMinutes: 60,
    );

    test('only plans future slots inside the active window', () {
      final now = DateTime(2026, 10, 27, 12, 30);
      final plan = planReminders(
        settings: settings,
        today: _day(now, drinks: [100]),
        now: now,
      );
      expect(plan.first.time, DateTime(2026, 10, 27, 13));
      final todays = plan.where((r) => dateOnly(r.time) == dateOnly(now));
      expect(todays.map((r) => r.time.hour), [
        13,
        14,
        15,
        16,
        17,
        18,
        19,
        20,
        21,
      ]);
      expect(plan.every((r) => r.time.hour >= 9 && r.time.hour <= 21), isTrue);
      expect(plan.length, lessThanOrEqualTo(maxScheduledReminders));
    });

    test('skips the rest of today once the goal is met, keeps tomorrow', () {
      final now = DateTime(2026, 10, 27, 12, 30);
      final plan = planReminders(
        settings: settings,
        today: _day(now, drinks: [2000]),
        now: now,
      );
      expect(plan.first.time, DateTime(2026, 10, 28, 9));
      expect(plan.first.kind, ReminderKind.morning);
    });

    test('skips slots right after a drink', () {
      final now = DateTime(2026, 10, 27, 12, 50);
      final today = DayLog(
        date: dateOnly(now),
        goalMl: 2000,
        entries: [DrinkEntry(DateTime(2026, 10, 27, 12, 45), 250)],
      );
      final plan = planReminders(settings: settings, today: today, now: now);
      expect(plan.first.time, DateTime(2026, 10, 27, 14));
    });

    test('handles a bed time after midnight', () {
      final late = settings.copyWith(wakeMinutes: 10 * 60, sleepMinutes: 60);
      final now = DateTime(2026, 10, 27, 23, 30);
      final plan = planReminders(settings: late, today: _day(now), now: now);
      expect(plan.first.time, DateTime(2026, 10, 28, 0));
      expect(plan[1].time, DateTime(2026, 10, 28, 1));
      expect(plan[2].time, DateTime(2026, 10, 28, 10));
    });

    test('stays quiet until a pause is over', () {
      final now = DateTime(2026, 10, 27, 12, 30);
      final plan = planReminders(
        settings: settings.copyWith(
          pausedUntil: () => DateTime(2026, 10, 27, 15, 30),
        ),
        today: _day(now),
        now: now,
      );
      expect(plan.first.time, DateTime(2026, 10, 27, 16));
    });

    test('leaves the time before bed free', () {
      final now = DateTime(2026, 10, 27, 8);
      final plan = planReminders(
        settings: settings.copyWith(quietBeforeBed: 90),
        today: _day(now),
        now: now,
      );
      // Bed time is 21:00.
      expect(plan.map((r) => r.time.hour).reduce((a, b) => a > b ? a : b), 19);
    });

    test('follows a personal plan, amounts included', () {
      final now = DateTime(2026, 10, 27, 10);
      final plan = planReminders(
        settings: settings.copyWith(
          sleepMinutes: 60,
          plan: const [
            PlanSlot(9 * 60 + 15, 300),
            PlanSlot(13 * 60, 250),
            // After midnight, so it belongs to the evening before.
            PlanSlot(20, 150),
          ],
        ),
        today: _day(now, drinks: [100]),
        now: now,
      );
      expect(plan.take(4).map((r) => (r.time, r.ml, r.kind)), [
        (DateTime(2026, 10, 27, 13), 250, ReminderKind.regular),
        (DateTime(2026, 10, 28, 0, 20), 150, ReminderKind.regular),
        (DateTime(2026, 10, 28, 9, 15), 300, ReminderKind.morning),
        (DateTime(2026, 10, 28, 13), 250, ReminderKind.regular),
      ]);
    });

    test('nothing when reminders are disabled', () {
      final now = DateTime(2026, 10, 27, 8);
      final plan = planReminders(
        settings: settings.copyWith(remindersEnabled: false),
        today: _day(now),
        now: now,
      );
      expect(plan, isEmpty);
    });

    test('one evening nudge when a streak is at risk', () {
      final now = DateTime(2026, 10, 27, 12, 30);
      List<PlannedReminder> savers({int streak = 5, int drunk = 500}) =>
          planReminders(
            settings: settings,
            today: _day(now, drinks: [drunk]),
            now: now,
            streak: streak,
          ).where((r) => r.kind == ReminderKind.streakSaver).toList();
      // Bed time is 21:00.
      expect(savers().single.time, DateTime(2026, 10, 27, 18, 30));
      expect(savers(streak: 0), isEmpty);
      expect(savers(drunk: 2000), isEmpty);
    });

    test('an evening without a single glass gets its own call', () {
      final now = DateTime(2026, 10, 27, 12, 30);
      List<PlannedReminder> plan(List<int> drinks) => planReminders(
        settings: settings,
        today: _day(now, drinks: drinks),
        now: now,
        streak: 3,
      );
      List<DateTime> calls(List<int> drinks) => [
        for (final r in plan(drinks))
          if (r.kind == ReminderKind.empty) r.time,
      ];
      // Bed time is 21:00.
      expect(calls([]).first, DateTime(2026, 10, 27, 17, 30));
      // One glass is enough for today; the days to come are still open.
      expect(calls([100]).first, DateTime(2026, 10, 28, 17, 30));
      // Its neighbours stay away.
      final times = plan([]).map((r) => r.time);
      expect(times, isNot(contains(DateTime(2026, 10, 27, 17))));
      expect(times, isNot(contains(DateTime(2026, 10, 27, 18))));
      expect(times, contains(DateTime(2026, 10, 27, 16)));
    });

    test('automatic interval spreads glasses over the day', () {
      // 14 h window, 2400 ml in 200 ml glasses = 12 glasses -> 70 min -> 75.
      const s = AppSettings(goalMl: 2400, cupMl: 200);
      expect(s.autoIntervalMinutes, 75);
    });
  });

  group('reminders around an activity', () {
    // Tuesday to Thursday; the run is on Tuesdays at 18:00.
    final now = DateTime(2026, 10, 27, 12, 30);
    const run = WeeklyActivity(
      id: 1,
      kind: ActivityKind.run,
      days: {DateTime.tuesday},
      at: 18 * 60,
    );
    const settings = AppSettings(
      adaptive: true,
      goalMl: 2000,
      cupMl: 250,
      wakeMinutes: 9 * 60,
      sleepMinutes: 21 * 60,
      intervalMinutes: 60,
      week: [run],
    );
    DateTime at(int h, [int m = 0]) => DateTime(2026, 10, 27, h, m);
    List<PlannedReminder> plan(AppSettings s, [DayLog? today]) => planReminders(
      settings: s,
      today: (today ?? _day(now)).synced(s),
      now: now,
    );
    bool isAround(PlannedReminder r) => r.activity != null;

    test('one before to fill up, one after to make up', () {
      final around = plan(settings).where(isAround).toList();
      expect(around.map((r) => (r.time, r.kind, r.activity)), [
        (at(17, 15), ReminderKind.beforeActivity, ActivityKind.run),
        (at(19, 10), ReminderKind.afterActivity, ActivityKind.run),
      ]);
      // Half of what the run takes.
      expect(around.last.ml, 300);
    });

    test('push the ordinary ones next to them aside', () {
      final times = plan(settings).map((r) => r.time).toList();
      expect(times, isNot(contains(at(17))));
      expect(times, isNot(contains(at(19))));
      expect(times, containsAll([at(16), at(18), at(20)]));
    });

    test('are left out when it is skipped or has no time', () {
      expect(
        plan(settings, _day(now).copyWith(skipped: {1})).where(isAround),
        isEmpty,
      );
      expect(
        plan(
          settings.copyWith(
            week: const [
              WeeklyActivity(id: 1, kind: ActivityKind.run, days: {2}),
            ],
          ),
        ).where(isAround),
        isEmpty,
      );
    });

    test('never wake anyone up', () {
      final early = settings.copyWith(
        week: const [
          WeeklyActivity(
            id: 1,
            kind: ActivityKind.run,
            days: {DateTime.wednesday},
            at: 7 * 60,
          ),
        ],
      );
      expect(plan(early).where(isAround), isEmpty);
    });

    test('come closer together on a day with more to drink', () {
      final auto = settings.copyWith(
        intervalMinutes: 0,
        week: const [
          WeeklyActivity(
            id: 1,
            kind: ActivityKind.run,
            days: {DateTime.wednesday},
            minutes: 120,
          ),
        ],
      );
      int on(int day) => plan(auto).where((r) => r.time.day == day).length;
      expect(on(28), greaterThan(on(29)));
    });

    test('a personal plan grows with the goal of the day', () {
      final slots = dailySlots(
        settings.copyWith(plan: const [PlanSlot(600, 300), PlanSlot(900, 200)]),
        goalMl: 3000,
      );
      expect(slots.map((s) => s.ml), [450, 300]);
    });
  });

  test('litres are rounded the way people do it', () {
    const volume = Volume(VolumeUnit.ml, 'tr');
    expect(volume.litres(4050), '4,1 L');
    expect(volume.short(2400), '2,4');
    expect(volume.short(2849), '2,8');
    expect(const Volume(VolumeUnit.oz, 'en').short(2400), '81');
  });

  group('WaterStats', () {
    test('streaks and averages', () {
      final now = DateTime(2026, 10, 27, 10);
      final history = [
        _day(DateTime(2026, 10, 20), drinks: [2000]),
        _day(DateTime(2026, 10, 21), drinks: [2000]),
        _day(DateTime(2026, 10, 22), drinks: [2000]),
        _day(DateTime(2026, 10, 24), drinks: [500]),
        _day(DateTime(2026, 10, 25), drinks: [2100]),
        _day(DateTime(2026, 10, 26), drinks: [2000]),
        _day(now, drinks: [300]),
      ];
      final stats = WaterStats.from(history, now);
      expect(
        stats.currentStreak,
        2,
      ); // today not finished yet, doesn't break it
      expect(stats.bestStreak, 3);
      expect(stats.goalDaysLast30, 5);
      expect(stats.averageMl, (2000 * 4 + 500 + 2100 + 300) ~/ 7);
    });
  });

  test('Bob knows how the day is going', () {
    const settings = AppSettings(
      goalMl: 2000,
      wakeMinutes: 8 * 60,
      sleepMinutes: 23 * 60,
    );
    BobMood at(int hour, List<int> drinks) {
      final now = DateTime(2026, 10, 27, hour);
      return bobMood(_day(now, drinks: drinks), settings, now);
    }

    expect(at(9, []), BobMood.calm);
    expect(at(13, []), BobMood.low);
    expect(at(20, []), BobMood.empty);
    expect(at(20, [250]), BobMood.low);
    expect(at(20, [2000]), BobMood.full);
    expect(at(2, []), BobMood.night);
  });
}
