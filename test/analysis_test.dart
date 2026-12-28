import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:remindertodrinkwaterapp/ai/ai_client.dart';
import 'package:remindertodrinkwaterapp/ai/analysis.dart';
import 'package:remindertodrinkwaterapp/ai/insights.dart';
import 'package:remindertodrinkwaterapp/ai/period.dart';
import 'package:remindertodrinkwaterapp/data/models.dart';
import 'package:remindertodrinkwaterapp/data/stats.dart';
import 'package:remindertodrinkwaterapp/data/water_repository.dart';
import 'package:remindertodrinkwaterapp/modules/module_state.dart';
import 'package:remindertodrinkwaterapp/services/notification_service.dart';
import 'package:remindertodrinkwaterapp/state/analysis_state.dart';
import 'package:remindertodrinkwaterapp/state/app_state.dart';

import 'helpers.dart';

http.Response json(Object body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status);

/// A server that opens a session and answers everything else with [answer].
AiClient client(
  Future<http.Response> Function(http.Request) answer, {
  VoidCallback? onSession,
}) => AiClient(
  WaterRepository(),
  baseUrl: 'https://ai.test',
  client: MockClient((request) async {
    if (request.url.path != '/v1/session') return answer(request);
    onSession?.call();
    return json({
      'token': 't5',
      'plus': false,
      'remaining': {'analysis': 1, 'plan': 0, 'measure': 1},
      'expires_at':
          DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/
          1000,
    });
  }),
);

const written = {
  'headline': 'Güçlü sabahlar',
  'summary': 'Akşamlar kuru.',
  'findings': [
    {'kind': 'risk', 'title': 'Akşam', 'detail': '4 saat ara'},
    {'kind': 'prophecy', 'title': 'x', 'detail': 'y'},
  ],
  'outlook': 'Bir bardak ekle.',
  'actions': [
    {'type': 'set_quiet', 'minutes': 60},
    {'type': 'set_goal', 'ml': 90000},
    {'type': 'launch_rocket'},
  ],
  'remaining': 0,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(useMemoryStorage);
  tearDown(() => appNow = DateTime.now);

  const settings = AppSettings(goalMl: 2000, name: 'Ada');
  final now = DateTime(2026, 11, 12, 14); // a Thursday
  final week = Period.around(Span.week, now);

  group('periods', () {
    test('a week runs from Monday to Sunday, across months', () {
      final w = Period.around(Span.week, DateTime(2026, 11, 1));
      expect(w.start, DateTime(2026, 10, 26));
      expect(w.end, DateTime(2026, 11, 1));
      expect(w.days, hasLength(7));
      expect(w.previous.start, DateTime(2026, 10, 19));
    });

    test('months go back over the turn of the year', () {
      final m = Period.around(Span.month, DateTime(2027, 1, 31), back: 2);
      expect(m.start, DateTime(2026, 11));
      expect(m.end, DateTime(2026, 11, 30));
      expect(m.key, 'month:2026-11-01');
    });
  });

  group('facts', () {
    PeriodFacts of(List<DayLog> history) =>
        PeriodFacts.of(week, history, settings, now);

    test(
      'leave out the unfinished day and the time before the first record',
      () {
        final facts = of([
          dayWith(DateTime(2026, 11, 10), drinks: [(9, 1000), (15, 1000)]),
          dayWith(DateTime(2026, 11, 11), drinks: [(9, 1000)]),
          dayWith(now, drinks: [(9, 100)]),
        ]);
        expect(facts.averageMl, 1500);
        expect(facts.goalDays, 1);
        expect(facts.countedDays, 2);
        expect(facts.trackedDays, 3);
        // Two finished days say nothing yet.
        expect(facts.canAnalyse, isFalse);
      },
    );

    test('a regular week scores higher than one big gulp a day', () {
      List<DayLog> days(List<(int, int)> drinks) => [
        for (var d = 9; d <= 11; d++)
          dayWith(DateTime(2026, 11, d), drinks: drinks),
      ];
      final steady = of(days([for (var h = 9; h <= 21; h += 2) (h, 300)]));
      final gulp = of(days([(10, 2100)]));
      expect(steady.score!.total, greaterThan(90));
      expect(gulp.score!.total, lessThan(steady.score!.total - 15));
      expect(steady.score!.goal, 1);
    });

    test('the longest gap ends an hour before bed', () {
      // Awake from 9 to 23.
      final day = dayWith(now, drinks: [(10, 200), (13, 200)]);
      expect(longestGap(day, settings), 9 * 60);
    });
  });

  test('the AI sees amounts and times, but no name', () {
    final history = [
      ...goalDays(now, 9),
      dayWith(now, drinks: [(9, 300)]),
    ];
    final digest = periodDigest(
      facts: PeriodFacts.of(week, history, settings, now),
      before: PeriodFacts.of(week.previous, history, settings, now),
      settings: settings,
      stats: WaterStats.from(history, now),
      now: now,
      languageCode: 'tr',
      steps: {DateTime(2026, 11, 10): 8123},
    );
    final text = jsonEncode(digest);
    expect(text, isNot(contains('Ada')));
    expect(digest['days'], hasLength(4));
    expect(text, contains('"steps":8123'));
    expect(text, contains('"first":"09:00"'));
  });

  group('insights', () {
    List<Insight> build(List<DayLog> past, DayLog today, {DateTime? at}) {
      final history = [...past, today];
      final time = at ?? now;
      return buildInsights(
        history: history,
        today: today,
        stats: WaterStats.from(history, time),
        settings: settings,
        now: time,
      );
    }

    test('say nothing without data', () {
      expect(build(const [], dayWith(now)), isEmpty);
    });

    test('find the dry part of the day', () {
      final past = [
        for (var i = 10; i >= 1; i--)
          dayWith(
            DateTime(2026, 11, 12 - i),
            drinks: [(9, 900), (11, 500), (20, 600)],
          ),
      ];
      final dry = build(
        past,
        dayWith(now),
      ).firstWhere((i) => i.kind == InsightKind.dryPart);
      expect(dry.title.tr, contains('öğleden sonra'));
    });

    test('never ask to rush at the end of a dry day', () {
      final late = build(
        goalDays(now, 10),
        dayWith(now, drinks: [(9, 200)]),
        at: DateTime(2026, 11, 12, 22, 30),
      );
      expect(late.where((i) => i.kind == InsightKind.pace && !i.good), isEmpty);
    });
  });

  group('plans', () {
    test('the one made on the phone adds up and leaves the evening free', () {
      for (final goal in [900, 2000, 2450, 4000, 6000]) {
        for (final (wake, sleep) in [(540, 1380), (360, 1320), (600, 60)]) {
          final s = AppSettings(
            goalMl: goal,
            wakeMinutes: wake,
            sleepMinutes: sleep,
          );
          final plan = localPlan(s, 'tr');
          expect(plan.totalMl, closeTo(goal, 60), reason: '$goal $wake');
          final last = plan.steps.last.minutes;
          final bed = wake + s.activeMinutes;
          expect(
            bed - (last < wake ? last + 1440 : last),
            greaterThanOrEqualTo(85),
          );
          expect(plan.steps.every((p) => p.ml >= minCupMl), isTrue);
        }
      }
    });

    test('unusable steps are dropped, and too short a plan is none', () {
      Map<String, Object> slot(Object time, Object ml) => {
        'time': time,
        'ml': ml,
        'note': '',
      };
      final plan = WaterPlan.fromJson({
        'slots': [
          slot('08:00', 300),
          slot('noon', 300),
          slot('12:30', 250),
          slot('18:00', 5000),
          slot('20:05', 200),
        ],
      })!;
      expect(plan.slots, const [
        PlanSlot(480, 300),
        PlanSlot(750, 250),
        PlanSlot(1205, 200),
      ]);
      expect(
        WaterPlan.fromJson({
          'slots': [slot('08:00', 300)],
        }),
        isNull,
      );
      expect(WaterPlan.fromJson(const {}), isNull);
    });
  });

  group('AiClient', () {
    test('gets a session once and reads the analysis', () async {
      var sessions = 0;
      final ai = client((request) async {
        expect(request.headers['authorization'], 'Bearer t5');
        expect(request.url.path, '/v1/analysis');
        return json(written);
      }, onSession: () => sessions++);
      final analysis = await ai.analyse(const {});
      await ai.analyse(const {});
      expect(analysis.headline, 'Güçlü sabahlar');
      expect(analysis.findings.map((f) => f.kind), [
        FindingKind.risk,
        FindingKind.pattern,
      ]);
      // Values out of range and unknown actions are never offered.
      expect((analysis.advice.single as QuietAdvice).minutes, 60);
      expect(ai.freeLeft(AiFeature.analysis), 0);
      expect(ai.freeLeft(AiFeature.plan), 0);
      expect(ai.freeLeft(AiFeature.measure), 1);
      expect(sessions, 1);
    });

    test('renews an expired session once', () async {
      var sessions = 0;
      final ai = client(
        (_) async => sessions < 2
            ? json({'error': 'session_expired'}, 401)
            : json(written),
        onSession: () => sessions++,
      );
      await ai.analyse(const {});
      expect(sessions, 2);
    });

    for (final (error, status, failure) in [
      ('free_used_up', 402, AiFailure.freeUsedUp),
      ('daily_limit', 429, AiFailure.dailyLimit),
      ('declined', 422, AiFailure.declined),
      ('whatever', 500, AiFailure.unavailable),
    ]) {
      test('explains $error', () async {
        final ai = client((_) async => json({'error': error}, status));
        await expectLater(
          ai.analyse(const {}),
          throwsA(
            isA<AiException>().having((e) => e.failure, 'failure', failure),
          ),
        );
      });
    }

    test('remembers what is left of the free use until next month', () async {
      final ai = client((_) async => json(written));
      expect(ai.freeLeft(AiFeature.analysis), freePerMonth);
      await ai.analyse(const {});
      await pumpEventQueue();

      final again = client((_) async => json(written));
      await again.load();
      expect(again.freeLeft(AiFeature.analysis), 0);
      expect(again.freeLeft(AiFeature.measure), 1);

      await WaterRepository().setString(
        'ai_left_v1',
        jsonEncode({'month': '2020-01', 'analysis': 0}),
      );
      final later = client((_) async => json(written));
      await later.load();
      expect(later.freeLeft(AiFeature.analysis), freePerMonth);
    });

    test('a refusal counts as used up', () async {
      final ai = client((_) async => json({'error': 'free_used_up'}, 402));
      await expectLater(
        ai.plan(const {}, wishes: ''),
        throwsA(isA<AiException>()),
      );
      expect(ai.freeLeft(AiFeature.plan), 0);
    });

    test('reports a missing connection as offline', () async {
      final ai = client((_) async => throw http.ClientException('no net'));
      await expectLater(
        ai.plan(const {}, wishes: ''),
        throwsA(
          isA<AiException>().having(
            (e) => e.failure,
            'failure',
            AiFailure.offline,
          ),
        ),
      );
    });

    test('sends the photo with its type', () async {
      final ai = client((request) async {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['media_type'], 'image/png');
        expect(body['locale'], 'tr');
        return json({
          'found': true,
          'container': 'Kupa',
          'ml': 320,
          'confidence': 'low',
          'note': '',
        });
      });
      final m = await ai.measure(
        Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 1, 2]),
        locale: 'tr',
      );
      expect((m.found, m.ml, m.sure), (true, 320, false));
    });
  });

  group('AnalysisState', () {
    late AppState water;

    AnalysisState state(AiClient ai) {
      appNow = () => now;
      final repo = WaterRepository();
      water = AppState(repo, NotificationService.instance)
        ..settings = settings
        ..today = dayWith(now, drinks: [(9, 300)]);
      water.history = [...goalDays(now, 9), water.today];
      final modules = ModuleState(repo, NotificationService.instance);
      return AnalysisState(repo, water, modules, ai);
    }

    test('keeps what the AI wrote, also after a restart', () async {
      final s = state(client((_) async => json(written)));
      await s.analyse(week, 'tr');
      expect(s.of(week)!.byAi, isTrue);
      expect(s.failures, isEmpty);
      await Future<void>.delayed(Duration.zero);

      final again = state(client((_) async => json(written)));
      await again.load();
      expect(again.of(week)!.headline, 'Güçlü sabahlar');
    });

    test('falls back to the phone and says why', () async {
      final s = state(client((_) async => throw http.ClientException('x')));
      await s.analyse(week, 'en');
      expect(s.of(week)!.byAi, isFalse);
      expect(s.of(week)!.headline, isNotEmpty);
      expect(s.failures[week.key], AiFailure.offline);
      expect(s.busy, isNull);
    });

    test('a failure never replaces what the AI wrote', () async {
      var online = true;
      final s = state(
        client(
          (_) async => online ? json(written) : throw http.ClientException('x'),
        ),
      );
      await s.analyse(week, 'tr');
      online = false;
      await s.analyse(week, 'tr');
      expect(s.of(week)!.byAi, isTrue);
    });

    test('offers nothing instead when the free tries are gone', () async {
      final s = state(
        client((_) async => json({'error': 'free_used_up'}, 402)),
      );
      await s.analyse(week, 'tr');
      expect(s.of(week), isNull);
      expect(await s.draftPlan('', 'tr'), isNull);
    });

    test('works without a server at all', () async {
      final s = state(AiClient(WaterRepository(), baseUrl: ''));
      expect(s.aiConfigured, isFalse);
      await s.analyse(week, 'tr');
      expect(s.of(week)!.byAi, isFalse);
      expect((await s.draftPlan('', 'tr'))!.byAi, isFalse);
    });

    test('a plan changes nothing until it is used', () async {
      final s = state(AiClient(WaterRepository(), baseUrl: ''));
      final draft = (await s.draftPlan('', 'tr'))!;
      expect(water.settings.followsPlan, isFalse);
      await s.usePlan(draft);
      expect(water.settings.plan, draft.slots);

      // Another goal scales the plan along.
      await water.updateSettings(water.settings.copyWith(goalMl: 3000));
      final total = water.settings.plan.fold(0, (a, p) => a + p.ml);
      expect(total, closeTo(3000, 60));

      await s.dropPlan();
      expect(water.settings.followsPlan, isFalse);
    });
  });
}
