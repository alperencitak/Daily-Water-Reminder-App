import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:remindertodrinkwaterapp/content/language.dart';
import 'package:remindertodrinkwaterapp/data/activities.dart';
import 'package:remindertodrinkwaterapp/data/models.dart';
import 'package:remindertodrinkwaterapp/data/water_repository.dart';

import 'helpers.dart';

void main() {
  setUp(useMemoryStorage);

  test('quick taps never lose a drink', () async {
    final repo = WaterRepository();
    final now = DateTime.now();
    await Future.wait([
      for (var i = 0; i < 20; i++)
        repo.addDrink(100, at: now.add(Duration(milliseconds: i))),
    ]);
    final day = await repo.loadDay(now, const AppSettings(goalMl: 2000));
    expect(day.entries, hasLength(20));
  });

  test('undo works on an entry that was re-read from storage', () async {
    final repo = WaterRepository();
    final at = DateTime.now();
    await repo.addDrink(250, at: at);
    final day = await repo.removeEntry(DrinkEntry(at, 250));
    expect(day.entries, isEmpty);
  });

  test('undo removes only one of two identical drinks', () async {
    final repo = WaterRepository();
    final at = DateTime.now();
    await repo.addDrink(250, at: at);
    await repo.addDrink(250, at: at);
    final day = await repo.removeEntry(DrinkEntry(at, 250));
    expect(day.entries, hasLength(1));
  });

  test('reads data written by version 4', () async {
    final repo = WaterRepository();
    final at = DateTime(2026, 10, 1, 9, 30);
    await repo.setString(
      'day_2026-10-01',
      jsonEncode({
        'g': 2200,
        'e': [
          [at.millisecondsSinceEpoch, 300],
        ],
      }),
    );
    final day = (await repo.loadHistory()).single;
    expect(day.goalMl, 2200);
    expect(day.entries, [DrinkEntry(at, 300)]);
    // Still stored the same way.
    expect(day.entries.single.toJson(), [at.millisecondsSinceEpoch, 300]);
  });

  test('a drink added to a past day keeps the goal of that day', () async {
    final repo = WaterRepository();
    final past = DateTime.now().subtract(const Duration(days: 3));
    await repo.saveSettings(const AppSettings(goalMl: 1500));
    await repo.addDrink(200, at: past);
    await repo.saveSettings(const AppSettings(goalMl: 3000));
    final day = await repo.addDrink(200, at: past);
    expect(day.goalMl, 1500);
  });

  test('one damaged day does not hide the others', () async {
    final repo = WaterRepository();
    await repo.setString('day_2026-10-01', 'not json');
    await repo.addDrink(200);
    expect(await repo.loadHistory(), hasLength(1));
  });

  test('settings survive storage, unknown values fall back', () async {
    final repo = WaterRepository();
    final settings = const AppSettings().copyWith(
      tone: ReminderTone.coach,
      quietBeforeBed: 60,
      pausedUntil: () => DateTime(2026, 12, 1, 9),
      plan: const [PlanSlot(480, 300), PlanSlot(600, 250)],
      analysisReminder: false,
      onTime: true,
      language: () => 'tr',
      week: const [
        WeeklyActivity(
          id: 3,
          kind: ActivityKind.swim,
          days: {2, 6},
          minutes: 45,
          effort: Effort.hard,
          at: 7 * 60 + 30,
        ),
      ],
      adaptive: true,
      stepsRaiseGoal: false,
      heatRaisesGoal: true,
    );
    await repo.saveSettings(settings);
    expect((await repo.loadSettings()).toJson(), settings.toJson());

    await repo.setString(
      'settings',
      jsonEncode({'tone': 'pirate', 'goalMl': 1800}),
    );
    final odd = await repo.loadSettings();
    expect(odd.tone, ReminderTone.funny);
    expect(odd.goalMl, 1800);
    expect(odd.plan, isEmpty);
    expect(odd.week, isEmpty);
    expect(odd.adaptive, isFalse);
    expect(odd.stepsRaiseGoal, isTrue);
  });

  test('the chosen language also counts without a screen', () async {
    addTearDown(() => chosenLanguage = null);
    final repo = WaterRepository();
    await repo.saveSettings(const AppSettings(language: 'tr'));
    await repo.loadSettings();
    expect(systemLocalizations().localeName, 'tr');
    await repo.saveSettings(const AppSettings(language: 'en'));
    await repo.loadSettings();
    expect(systemLocalizations().localeName, 'en');
    // One the app doesn't speak.
    chosenLanguage = 'xx';
    expect(systemLocalizations().localeName, 'en');
  });
}
