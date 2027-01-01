import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remindertodrinkwaterapp/content/messages.dart';
import 'package:remindertodrinkwaterapp/data/models.dart';
import 'package:remindertodrinkwaterapp/data/water_repository.dart';
import 'package:remindertodrinkwaterapp/modules/module.dart';
import 'package:remindertodrinkwaterapp/modules/module_data.dart';
import 'package:remindertodrinkwaterapp/modules/module_state.dart';
import 'package:remindertodrinkwaterapp/modules/steps.dart';
import 'package:remindertodrinkwaterapp/services/notification_service.dart';

import 'helpers.dart';

class _Steps extends StepSource {
  _Steps(this.access);

  final StepAccess access;
  bool recording = false;

  @override
  Future<StepAccess> start({bool ask = false}) async {
    recording = access == StepAccess.ok;
    return access;
  }

  @override
  Future<void> stop() async => recording = false;

  @override
  Future<List<StepDay>> read() async => [
    StepDay(dateOnly(appNow()), List.filled(24, 100), 1700),
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime(2026, 11, 12, 14, 20); // a Thursday

  setUp(() {
    useMemoryStorage();
    appNow = () => now;
  });
  tearDown(() => appNow = DateTime.now);

  ModuleState state([StepAccess access = StepAccess.ok]) => ModuleState(
    WaterRepository(),
    NotificationService.instance,
    stepSource: _Steps(access),
  );

  group('break reminders', () {
    test('come on the chosen days, between the chosen hours', () {
      const plan = BreakPlan(every: 60, from: 9 * 60, to: 12 * 60);
      final times = plan.next(DateTime(2026, 11, 13, 10, 30), days: 5);
      expect(times, [
        DateTime(2026, 11, 13, 11),
        DateTime(2026, 11, 13, 12),
        // Saturday and Sunday are free.
        DateTime(2026, 11, 16, 10),
        DateTime(2026, 11, 16, 11),
        DateTime(2026, 11, 16, 12),
        DateTime(2026, 11, 17, 10),
        DateTime(2026, 11, 17, 11),
        DateTime(2026, 11, 17, 12),
      ]);
    });

    test('stop when switched off or without a time span', () {
      const plan = BreakPlan(every: 60);
      expect(plan.copyWith(remind: false).next(now), isEmpty);
      expect(plan.copyWith(remind: false).perDay, 0);
      expect(plan.copyWith(from: 600, to: 500).perDay, 0);
      expect(plan.perDay, 9);
    });
  });

  test('everything the modules keep survives storage', () {
    final data = ModuleData(
      enabled: const [Module.steps, Module.fasting],
      stepGoal: 9500,
      move: const BreakPlan(every: 45, weekdays: {1, 6}, remind: false),
      moveLog: const {'2026-11-12': 3},
      breathLog: const {'2026-11-11': 5},
      weights: [WeightEntry(DateTime(2026, 11, 12), 72.4)],
      targetKg: 70,
      vitamins: const [Vitamin(id: 3, name: 'D', minutes: 540)],
      taken: const {
        '2026-11-12': {3},
      },
      fastHours: 14,
      fastStart: now,
      fasts: [Fast(DateTime(2026, 11, 10, 20), DateTime(2026, 11, 11, 12))],
    );
    final json = jsonEncode(data.toJson());
    final copy = ModuleData.fromJson(jsonDecode(json) as Map<String, dynamic>);
    expect(jsonEncode(copy.toJson()), json);
    expect(copy.fastEnd, now.add(const Duration(hours: 14)));
  });

  test('unknown modules are ignored, damaged data starts fresh', () async {
    final data = ModuleData.fromJson({
      'enabled': ['steps', 'teleport'],
    });
    expect(data.enabled, [Module.steps]);
    final repo = WaterRepository();
    await repo.setString(moduleDataKey, '{"weights": 3}');
    expect((await loadModuleData(repo)).enabled, isEmpty);
  });

  test('steps stay off without the permission', () async {
    final denied = state(StepAccess.denied);
    expect(await denied.toggle(Module.steps, true), isFalse);
    expect(denied.data.enabled, isEmpty);
    expect(denied.stepAccess, StepAccess.denied);
    denied.dispose();

    final ok = state();
    expect(await ok.toggle(Module.steps, true), isTrue);
    expect(ok.stepsToday.steps, 2400);
    await ok.toggle(Module.steps, false);
    expect(ok.data.enabled, isEmpty);
    expect((ok.stepSource as _Steps).recording, isFalse);
    ok.dispose();
  });

  test('reads what the phone recorded', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dwr/steps'),
          (call) async => {
            '2026-11-12': {'hours': List.filled(24, 10), 'meters': 0.0},
            '2026-11-11': {'hours': List.filled(24, 20), 'meters': 300.0},
            'rubbish': 4,
          },
        );
    final days = await const StepSource().read();
    expect(days.map((d) => d.steps), [480, 240]);
    expect(days.first.meters, 300);
    // No distance recorded: estimated from the steps.
    expect(days.last.meters, closeTo(172.8, 0.1));
  });

  test('one weight a day, the later one counts', () async {
    final s = state();
    await s.addWeight(73);
    await s.addWeight(72.6);
    expect(s.data.weights.single.kg, 72.6);
    await s.removeWeight(s.data.weights.single);
    expect(s.data.weights, isEmpty);
    s.dispose();
  });

  test('vitamins can be ticked and unticked, sorted by time', () async {
    final s = state();
    await s.saveVitamin(null, 'Magnesium', 21 * 60);
    await s.saveVitamin(null, 'D', 9 * 60);
    expect(s.data.vitamins.map((v) => v.name), ['D', 'Magnesium']);
    final d = s.data.vitamins.first;
    await s.setTaken(d, true);
    expect(s.takenToday, {d.id});
    await s.setTaken(d, false);
    expect(s.takenToday, isEmpty);
    s.dispose();
  });

  test('a fast shorter than an hour is not kept', () async {
    final s = state();
    await s.startFast(at: now.subtract(const Duration(minutes: 20)));
    await s.endFast();
    expect(s.data.fastStart, isNull);
    expect(s.data.fasts, isEmpty);
    await s.startFast(at: now.subtract(const Duration(hours: 15)));
    await s.endFast();
    expect(s.data.fasts.single.length.inHours, 15);
    s.dispose();
  });

  test('every tone has reminders in both languages, without repeats', () {
    for (final tone in ReminderTone.values) {
      final messages = reminderMessages(tone);
      expect(
        messages.length,
        greaterThanOrEqualTo(tone == ReminderTone.funny ? 60 : 12),
      );
      for (final lang in ['tr', 'en']) {
        final texts = messages.map((m) => m.of(lang)).toList();
        expect(texts.every((t) => t.trim().isNotEmpty), isTrue);
        expect(texts.toSet(), hasLength(texts.length));
      }
    }
    // A deck goes through all of them before one comes again.
    final funny = reminderMessages(ReminderTone.funny);
    final deck = MessageDeck(funny);
    expect({for (final _ in funny) deck.next()}, hasLength(funny.length));
  });
}
