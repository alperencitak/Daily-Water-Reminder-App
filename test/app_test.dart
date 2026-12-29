import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:remindertodrinkwaterapp/ai/period.dart';
import 'package:remindertodrinkwaterapp/data/activities.dart';
import 'package:remindertodrinkwaterapp/data/models.dart';
import 'package:remindertodrinkwaterapp/data/water_repository.dart';
import 'package:remindertodrinkwaterapp/main.dart';
import 'package:remindertodrinkwaterapp/modules/module.dart';
import 'package:remindertodrinkwaterapp/services/notification_service.dart';
import 'package:remindertodrinkwaterapp/ui/analysis/report_page.dart';
import 'package:remindertodrinkwaterapp/ui/features/break_page.dart';
import 'package:remindertodrinkwaterapp/ui/features/breath_page.dart';
import 'package:remindertodrinkwaterapp/ui/features/fasting_page.dart';
import 'package:remindertodrinkwaterapp/ui/features/features_screen.dart';
import 'package:remindertodrinkwaterapp/ui/features/figures.dart';
import 'package:remindertodrinkwaterapp/ui/features/guide_page.dart';
import 'package:remindertodrinkwaterapp/ui/goal/week_page.dart';
import 'package:remindertodrinkwaterapp/ui/kit.dart';
import 'package:remindertodrinkwaterapp/ui/onboarding/onboarding_screen.dart';
import 'package:remindertodrinkwaterapp/ui/plus/adaptive_goal_banner.dart';
import 'package:remindertodrinkwaterapp/ui/plus/paywall_screen.dart';
import 'package:remindertodrinkwaterapp/ui/shell.dart';
import 'package:remindertodrinkwaterapp/ui/tank/tank_card.dart';
import 'package:remindertodrinkwaterapp/ui/widgets/nav_bar.dart';
import 'package:remindertodrinkwaterapp/ui/widgets/weekday_picker.dart';

import '../tool/preview/sample.dart';
import 'app_helpers.dart';

void main() {
  setUpApp();

  testWidgets('the first run sets goal, hours and extras', (tester) async {
    usePhone(tester);
    final sample = await openApp(
      tester,
      greeting: Greeting.firstRun,
      share: 0,
      days: 0,
    );
    await tapText(tester, 'Get started');
    await tester.enterText(find.byType(TextField), '  Ada ');
    await tapText(tester, 'Continue');
    await tapText(tester, 'Regular workouts');
    await tapText(tester, 'Continue');
    await tapText(tester, 'Movement break');
    await tapText(tester, 'Continue');
    expect(find.text('Ada, your daily goal'), findsOneWidget);
    await tester.tap(find.text('Meet Bob'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));

    // The old page fades out over the new one instead of vanishing, which
    // used to flash a black screen.
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.byType(AppShell), findsOneWidget);
    await frames(tester);
    expect(find.byType(OnboardingScreen), findsNothing);

    expect(sample.app.settings.name, 'Ada');
    expect(sample.app.settings.goalMl, 2500);
    expect(sample.modules.data.enabled, [Module.move]);
    expect(await WaterRepository().getFlag(WaterRepository.onboardedKey), true);
    await close(tester);
  });

  testWidgets('drinking fills the day and can be undone', (tester) async {
    usePhone(tester);
    final sample = await openApp(tester, share: 0, days: 0);
    await tapText(tester, '+250 ml');
    expect(sample.app.today.totalMl, 250);
    await tapText(tester, 'Undo');
    expect(sample.app.today.totalMl, 0);
    await close(tester);
  });

  testWidgets('Bob answers when he is tapped, then falls silent', (
    tester,
  ) async {
    usePhone(tester);
    await openApp(tester, share: 1);
    String? said() => tester
        .widgetList<Semantics>(
          find.descendant(
            of: find.byType(TankCard),
            matching: find.byType(Semantics),
          ),
        )
        .first
        .properties
        .value;
    await tester.tap(find.byType(TankCard));
    await tester.pump();
    expect(said(), isNotEmpty);
    await frames(tester, 240);
    expect(said(), isNull);
    await close(tester);
  });

  testWidgets('a feature is switched on and its page opens', (tester) async {
    usePhone(tester);
    final sample = await openApp(tester);
    selectTab(tester, 2);
    await frames(tester, 6);

    Future<void> switchOn(Module m) async {
      final title = find.descendant(
        of: find.byType(FeaturesScreen),
        matching: find.text(m.title.en),
      );
      await tester.scrollUntilVisible(
        title,
        200,
        scrollable: find
            .descendant(
              of: find.byType(FeaturesScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.drag(find.byType(FeaturesScreen), const Offset(0, -160));
      await frames(tester, 6);
      await tester.tap(
        find.descendant(
          of: find.ancestor(of: title, matching: find.byType(SurfaceCard)),
          matching: find.byType(Switch),
        ),
      );
      await frames(tester);
    }

    // Free users get a part of what Plus has, not a closed door.
    await switchOn(Module.fasting);
    expect(find.byType(FastingPage), findsOneWidget);
    expect(find.byType(PaywallScreen), findsNothing);
    await tester.binding.handlePopRoute();
    await frames(tester);

    await switchOn(Module.move);
    expect(find.byType(BreakPage), findsOneWidget);
    expect(sample.modules.data.enabled, [Module.fasting, Module.move]);
    await close(tester);
  });

  testWidgets('an activity in the weekly plan raises the goal', (tester) async {
    usePhone(tester);
    final sample = await openApp(tester, plus: true);
    expect(sample.app.today.goalMl, 2400);
    await tapText(tester, 'Weekly plan');
    expect(find.byType(WeekPage), findsOneWidget);

    Future<void> add(Set<int> days) async {
      await tapText(tester, 'Add an activity');
      final save = find.widgetWithText(PrimaryButton, 'Save');
      // Without a day there is nothing to save.
      expect(tester.widget<PrimaryButton>(save).onTap, isNull);
      tester.widget<WeekdayPicker>(find.byType(WeekdayPicker)).onChanged(days);
      await frames(tester, 6);
      await tester.ensureVisible(save);
      await tester.tap(save);
      await frames(tester);
    }

    await add({DateTime.thursday});
    expect(sample.app.settings.week.single.kind, ActivityKind.gym);
    expect(sample.app.today.goalMl, 2850);
    await add({DateTime.sunday});
    expect(sample.app.today.goalMl, 2850);

    // Without Plus the plan is kept, but no longer counts.
    await sample.app.setAdaptive(false);
    expect(sample.app.settings.week, hasLength(2));
    expect(sample.app.today.goalMl, 2400);
    await sample.app.setAdaptive(true);
    expect(sample.app.today.goalMl, 2850);
    await close(tester);
  });

  testWidgets('the plan, weather and steps lead to Plus', (tester) async {
    usePhone(tester);
    final sample = await openApp(tester, week: sampleWeek);
    expect(sample.app.today.goalMl, 2400);
    final banner = find.byType(AdaptiveGoalBanner);
    await tester.ensureVisible(banner);
    await tester.pump();
    await tester.tap(banner);
    await frames(tester);
    expect(find.byType(WeekPage), findsNothing);
    expect(find.byType(PaywallScreen), findsOneWidget);
    expect(find.text('A goal that follows your day'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await frames(tester);

    selectTab(tester, 3);
    await frames(tester);
    await tapText(tester, 'Weekly plan');
    expect(find.byType(WeekPage), findsOneWidget);
    await tester.binding.handlePopRoute();
    await frames(tester);

    // Members have the plan itself in its place.
    // ignore: invalid_use_of_visible_for_testing_member
    sample.premium.debugSet(plus: true);
    selectTab(tester, 0);
    await frames(tester);
    expect(banner, findsNothing);
    await close(tester);
  });

  testWidgets('the weekly plan can be tried before Plus comes up', (
    tester,
  ) async {
    usePhone(tester);
    final sample = await openApp(tester);
    selectTab(tester, 2);
    await frames(tester);
    await tapText(tester, "Let's make my plan");
    expect(find.byType(WeekPage), findsOneWidget);
    expect(find.byType(PaywallScreen), findsNothing);
    expect(find.text('Use this plan'), findsNothing);

    // One tap adds an activity, another takes it off again.
    await tapText(tester, 'Swimming');
    await tapText(tester, 'Gym');
    await tapText(tester, 'Swimming');
    expect(sample.app.settings.week.single.kind, ActivityKind.gym);
    expect(sample.app.settings.week.single.days, hasLength(3));
    // The goal itself stays as it was.
    expect(sample.app.today.goalMl, 2400);

    await tapText(tester, 'Use this plan');
    expect(find.byType(PaywallScreen), findsOneWidget);
    // ignore: invalid_use_of_visible_for_testing_member
    sample.premium.debugSet(plus: true);
    await tester.binding.handlePopRoute();
    await frames(tester);
    expect(find.byType(WeekPage), findsOneWidget);
    expect(find.text('Use this plan'), findsNothing);
    expect(sample.app.settings.week, hasLength(1));
    await close(tester);
  });

  /// The app comes back after [away]. In a test the store never answers, so the
  /// first visit passes without a suggestion.
  Future<void> comeBack(WidgetTester tester, Duration away) async {
    await frames(tester, 110);
    expect(find.text('Not now'), findsNothing);
    final binding = tester.binding;
    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      binding.handleAppLifecycleStateChanged(state);
    }
    appNow = () => testNow.add(away);
    for (final state in const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      binding.handleAppLifecycleStateChanged(state);
    }
    await frames(tester, 50);
  }

  Future<void> usedForAWeek(WaterRepository repo) =>
      repo.setString('nudges', jsonEncode({'first': '2026-11-05'}));

  // The next one is in nudges_test.dart.
  for (final plus in [false, true]) {
    testWidgets('the widget is suggested to ${plus ? 'members' : 'all'}', (
      tester,
    ) async {
      usePhone(tester);
      await openApp(tester, plus: plus, prepare: usedForAWeek);
      await comeBack(tester, const Duration(hours: 1));
      expect(find.text('Your water on the home screen'), findsOneWidget);
      await tapText(tester, 'Not now');
      expect(find.text('Your water on the home screen'), findsNothing);
      await comeBack(tester, const Duration(hours: 3));
      expect(find.text('Not now'), findsNothing);
      await close(tester);
    });
  }

  testWidgets('a short look elsewhere brings no suggestion', (tester) async {
    usePhone(tester);
    await openApp(tester, prepare: usedForAWeek);
    await comeBack(tester, const Duration(minutes: 5));
    expect(find.text('Not now'), findsNothing);
    await close(tester);
  });

  testWidgets('the suggestion for Plus shows what it adds', (tester) async {
    usePhone(tester);
    await openApp(
      tester,
      prepare: (repo) => repo.setString(
        'nudges',
        jsonEncode({
          'first': '2026-11-01',
          'last': '2026-11-08',
          'widgetAt': '2026-11-08',
          'widgets': 1,
        }),
      ),
    );
    await comeBack(tester, const Duration(hours: 1));
    await tapText(tester, 'Discover Plus');
    expect(find.byType(PaywallScreen), findsOneWidget);
    await close(tester);
  });

  testWidgets('today can be raised once, and that can be undone', (
    tester,
  ) async {
    usePhone(tester);
    final sample = await openApp(tester);
    await tapText(tester, 'Add to today');
    await tapText(tester, 'Running');
    await tapText(tester, 'Add 600 ml to the goal');
    expect(sample.app.today.goalMl, 3000);
    expect(sample.app.settings.week, isEmpty);
    await tapText(tester, 'Undo');
    expect(sample.app.today.goalMl, 2400);
    await close(tester);
  });

  testWidgets('the language changes right away', (tester) async {
    usePhone(tester);
    final sample = await openApp(tester);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: sample.app),
          ChangeNotifierProvider.value(value: sample.modules),
          ChangeNotifierProvider.value(value: sample.analysis),
          ChangeNotifierProvider.value(value: sample.premium),
          ChangeNotifierProvider.value(value: sample.weather),
        ],
        child: WaterApp(
          home: AppRoot(repo: WaterRepository(), greeting: Greeting.none),
        ),
      ),
    );
    await frames(tester, 6);
    selectTab(tester, 3);
    await frames(tester, 6);
    await tester.scrollUntilVisible(
      find.text('Language'),
      200,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    await tapText(tester, 'Language');
    await tapText(tester, 'Türkçe');
    expect(sample.app.settings.language, 'tr');
    expect(find.text('Ayarlar'), findsWidgets);
    expect(find.text('Settings'), findsNothing);
    await close(tester);
  });

  testWidgets('without a server the analysis is made on the phone', (
    tester,
  ) async {
    usePhone(tester);
    await openApp(tester, aiUrl: '');
    selectTab(tester, 1);
    await frames(tester, 6);
    // Nothing claims to be AI, and nothing is offered that can't work.
    expect(find.text('AI'), findsNothing);
    expect(find.text('Measure your glass'), findsNothing);
    await tapText(tester, 'Analyse the week');
    expect(find.byType(ReportPage), findsOneWidget);
    expect(find.text('Made on your phone'), findsWidgets);
    await close(tester);
  });

  testWidgets('asks before anything is sent to the AI', (tester) async {
    usePhone(tester);
    final sample = await openApp(tester);
    sample.analysis.consented = false;
    selectTab(tester, 1);
    await frames(tester, 6);
    await tapText(tester, 'Analyse the week');
    expect(find.text('Know what is sent'), findsOneWidget);
    await tapText(tester, 'Not now');
    expect(sample.analysis.consented, false);
    expect(sample.analysis.of(Period.around(Span.week, testNow)), isNull);
    await close(tester);
  });

  testWidgets('a tapped notification opens the right place', (tester) async {
    usePhone(tester);
    final opened = NotificationService.instance.opened;
    await openApp(tester, modules: const [Module.eyes]);
    opened.value = 'analysis:month';
    await frames(tester, 8);
    expect(tester.widget<NavBar>(find.byType(NavBar)).index, 1);
    expect(find.text('October 2026'), findsOneWidget);

    opened.value = 'eyes';
    await frames(tester, 12);
    expect(find.byType(BreakPage), findsOneWidget);
    expect(opened.value, isNull);
    await close(tester);
  });

  testWidgets('back goes to today before it leaves the app', (tester) async {
    usePhone(tester);
    await openApp(tester);
    await tester.tap(find.text('Settings'));
    await frames(tester, 6);
    expect(tester.widget<NavBar>(find.byType(NavBar)).index, 3);
    await tester.binding.handlePopRoute();
    await frames(tester, 6);
    expect(tester.widget<NavBar>(find.byType(NavBar)).index, 0);
    await close(tester);
  });

  testWidgets('a guided break runs by itself and is counted', (tester) async {
    final sample = await openApp(tester, modules: const [Module.move]);
    final before = sample.modules.data.countToday(sample.modules.data.moveLog);
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => GuidePage(module: Module.move, steps: stretchSteps),
          ),
        );
    await frames(tester);
    expect(find.text(stretchSteps[0].title.en), findsOneWidget);
    for (final step in stretchSteps) {
      for (var s = 0; s < step.seconds; s++) {
        await tester.pump(const Duration(seconds: 1));
      }
    }
    await frames(tester);
    expect(find.text(stretchSteps.last.title.en), findsNothing);
    expect(
      sample.modules.data.countToday(sample.modules.data.moveLog),
      before + 1,
    );
    await close(tester);
  });

  testWidgets('a breathing exercise ends and its minutes count', (
    tester,
  ) async {
    final sample = await openApp(tester, plus: true);
    final log = sample.modules.data.breathLog;
    final before = sample.modules.data.countToday(log);
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => BreathPlayer(rhythm: rhythms.first, minutes: 1),
          ),
        );
    // The player never counts more than a tenth of a second per frame.
    for (var i = 0; i < 720; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(
      sample.modules.data.countToday(sample.modules.data.breathLog),
      before + 1,
    );
    await close(tester);
  });
}
