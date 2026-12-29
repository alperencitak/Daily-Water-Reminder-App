import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remindertodrinkwaterapp/ai/period.dart';
import 'package:remindertodrinkwaterapp/data/places.dart';
import 'package:remindertodrinkwaterapp/modules/module.dart';
import 'package:remindertodrinkwaterapp/services/nudges.dart';
import 'package:remindertodrinkwaterapp/state/premium_state.dart';
import 'package:remindertodrinkwaterapp/ui/analysis/plan_page.dart';
import 'package:remindertodrinkwaterapp/ui/analysis/report_page.dart';
import 'package:remindertodrinkwaterapp/ui/features/figures.dart';
import 'package:remindertodrinkwaterapp/ui/features/guide_page.dart';
import 'package:remindertodrinkwaterapp/ui/features/module_tile.dart';
import 'package:remindertodrinkwaterapp/ui/goal/activity_sheet.dart';
import 'package:remindertodrinkwaterapp/ui/goal/city_page.dart';
import 'package:remindertodrinkwaterapp/ui/goal/once_sheet.dart';
import 'package:remindertodrinkwaterapp/ui/goal/week_page.dart';
import 'package:remindertodrinkwaterapp/ui/nudge_sheet.dart';
import 'package:remindertodrinkwaterapp/ui/plus/paywall_screen.dart';
import 'package:remindertodrinkwaterapp/ui/settings/goal_page.dart';
import 'package:remindertodrinkwaterapp/ui/settings/language_sheet.dart';
import 'package:remindertodrinkwaterapp/ui/settings/reminders_page.dart';
import 'package:remindertodrinkwaterapp/ui/shell.dart';
import 'package:remindertodrinkwaterapp/ui/widgets/nav_bar.dart';

import '../tool/preview/sample.dart';
import 'app_helpers.dart';

void main() {
  setUpApp();

  // An overflowing row fails the test by itself.
  for (final (name, size, scale, lang, dark, plus) in [
    ('a phone', const Size(411, 891), 1.0, 'tr', false, false),
    ('a small phone', const Size(360, 640), 1.0, 'tr', false, true),
    ('a small phone in English', const Size(360, 640), 1.0, 'en', true, false),
    ('large text', const Size(411, 891), 1.5, 'tr', false, false),
    (
      'large text on a small phone',
      const Size(360, 640),
      1.3,
      'en',
      false,
      true,
    ),
    ('a tablet', const Size(800, 1280), 1.0, 'en', true, false),
    ('landscape', const Size(891, 411), 1.0, 'tr', false, false),
  ]) {
    testWidgets('everything fits $name', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = size
        ..padding = const FakeViewPadding(top: 24, bottom: 16)
        ..viewPadding = const FakeViewPadding(top: 24, bottom: 16);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      /// Looks at the whole page, not just what is on screen first.
      Future<void> check(String page) async {
        await frames(tester, 14);
        expect(tester.takeException(), isNull, reason: page);
        for (final s
            in tester
                .stateList<ScrollableState>(
                  find.byType(Scrollable, skipOffstage: true),
                )
                .where((s) => s.position.axis == Axis.vertical)
                .toList()) {
          for (var y = 0.0; y < s.position.maxScrollExtent; y += 350) {
            s.position.jumpTo(y);
            await tester.pump();
          }
        }
        expect(tester.takeException(), isNull, reason: '$page, scrolled');
      }

      final sample = await openApp(
        tester,
        lang: lang,
        dark: dark,
        plus: plus,
        modules: Module.values,
        week: sampleWeek,
      );
      sample.app.settings = sample.app.settings.copyWith(heatRaisesGoal: true);
      sample
        ..addAnalysis(Span.week, testNow, lang)
        // ignore: invalid_use_of_visible_for_testing_member
        ..premium.debugSet(status: StoreStatus.ready, offers: sampleOffers)
        // ignore: invalid_use_of_visible_for_testing_member
        ..weather.debugSet(
          Forecast(date: testNow, maxCelsius: 34, fetchedAt: testNow),
        );
      for (var tab = 0; tab < 4; tab++) {
        selectTab(tester, tab);
        await check('tab $tab');
      }
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      for (final page in <Widget>[
        for (final m in Module.values) modulePage(m),
        GuidePage(module: Module.move, steps: stretchSteps),
        ReportPage(period: Period.around(Span.week, testNow)),
        const PlanPage(),
        const WeekPage(),
        const CityPage(),
        const GoalPage(),
        const RemindersPage(),
        const PaywallScreen(),
        const PaywallScreen(topic: PlusTopic.adaptiveGoal),
      ]) {
        navigator.push(MaterialPageRoute<void>(builder: (_) => page));
        await check('$page');
        navigator.pop();
        await frames(tester, 10);
      }
      final context = tester.element(find.byType(NavBar));
      for (final (name, open) in [
        ('once', () => showOnceSheet(context)),
        ('activity', () => showActivitySheet(context, sampleWeek.first)),
        ('language', () => showLanguageSheet(context)),
        for (final n in Nudge.values) ('$n', () => showNudge(context, n)),
      ]) {
        unawaited(open());
        await check('$name sheet');
        navigator.pop();
        await frames(tester, 10);
      }
      await close(tester);
    });
  }

  testWidgets('every step of the first run fits a small phone', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(360, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openApp(tester, greeting: Greeting.firstRun, lang: 'tr');
    for (final button in ['Başlayalım', 'Devam', 'Devam', 'Devam']) {
      await tester.tap(find.text(button));
      await frames(tester);
      expect(tester.takeException(), isNull);
    }
    expect(find.text("Bob'la tanış"), findsOneWidget);
    await close(tester);
  });
}
