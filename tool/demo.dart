// Starts the app with five weeks of made-up history, to try the analysis
// without waiting for weeks:
//
//   flutter run -t tool/demo.dart
//
// It writes over the water log of the app on that device. Add
// --dart-define=DEMO_PLUS=true to see the app as a Plus member, and
// --dart-define=BOB_API_URL=... for the AI (see server/README.md).
import 'dart:convert';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:remindertodrinkwaterapp/data/activities.dart';
import 'package:remindertodrinkwaterapp/data/models.dart';
import 'package:remindertodrinkwaterapp/data/water_repository.dart';
import 'package:remindertodrinkwaterapp/main.dart' as app;
import 'package:remindertodrinkwaterapp/modules/module.dart';
import 'package:remindertodrinkwaterapp/modules/module_data.dart';
import 'package:remindertodrinkwaterapp/modules/module_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = WaterRepository();
  const plus = bool.fromEnvironment('DEMO_PLUS');
  // Only until the app has checked with Google Play again.
  await repo.setString(
    'plus_until',
    plus
        ? '${DateTime.now().add(const Duration(days: 1)).millisecondsSinceEpoch}'
        : '0',
  );
  if (!await repo.getFlag('demo_v1')) {
    await _seed(repo);
    await repo.setFlag('demo_v1', true);
  }
  await app.main();
}

Future<void> _seed(WaterRepository repo) async {
  final now = DateTime.now();
  final random = Random(4);
  await repo.saveSettings(
    const AppSettings(
      goalMl: 2400,
      wakeMinutes: 7 * 60 + 30,
      sleepMinutes: 23 * 60,
      name: 'Deniz',
      week: [
        WeeklyActivity(
          id: 1,
          kind: ActivityKind.gym,
          days: {1, 4, 6},
          at: 19 * 60,
        ),
        WeeklyActivity(
          id: 2,
          kind: ActivityKind.walk,
          days: {7},
          minutes: 90,
          effort: Effort.easy,
        ),
      ],
    ),
  );
  for (var i = 36; i >= 0; i--) {
    final date = DateTime(now.year, now.month, now.day - i);
    // Busy mornings, dry evenings, worse at weekends.
    final weekend = date.weekday > 5;
    final entries = <DrinkEntry>[
      for (final (h, m, ml, chance) in const [
        (7, 40, 250, 0.98),
        (9, 0, 250, 0.95),
        (10, 20, 250, 0.9),
        (11, 40, 330, 0.9),
        (13, 10, 250, 0.9),
        (14, 30, 250, 0.8),
        (16, 0, 330, 0.75),
        (18, 10, 250, 0.7),
        (20, 0, 250, 0.6),
        (21, 20, 200, 0.5),
      ])
        if (random.nextDouble() < chance - (weekend ? 0.2 : 0))
          DrinkEntry(
            DateTime(
              date.year,
              date.month,
              date.day,
              h,
              m,
            ).add(Duration(minutes: random.nextInt(50))),
            ml,
          ),
    ].where((e) => e.time.isBefore(now)).toList();
    await repo.setString(
      'day_${dayKey(date)}',
      jsonEncode(DayLog(date: date, goalMl: 2400, entries: entries).toJson()),
    );
  }
  await saveModuleData(repo, const ModuleData(enabled: [Module.move]));
  await repo.setFlag(WaterRepository.onboardedKey, true);
  await repo.setFlag(WaterRepository.permissionAskedKey, true);
}
