import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remindertodrinkwaterapp/data/activities.dart';
import 'package:remindertodrinkwaterapp/data/models.dart';
import 'package:remindertodrinkwaterapp/data/places.dart';
import 'package:remindertodrinkwaterapp/modules/module.dart';
import 'package:remindertodrinkwaterapp/ui/goal/activity_sheet.dart';
import 'package:remindertodrinkwaterapp/ui/goal/city_page.dart';
import 'package:remindertodrinkwaterapp/ui/goal/once_sheet.dart';
import 'package:remindertodrinkwaterapp/ui/goal/week_page.dart';
import 'package:remindertodrinkwaterapp/ui/icons.dart';
import 'package:remindertodrinkwaterapp/ui/today/today_screen.dart';

import 'common.dart';
import 'sample.dart';
import 'shot.dart';

/// A warm day with a good walk behind it.
Future<void> warm(WidgetTester tester, Sample sample) async {
  final app = sample.app;
  app
    ..settings = app.settings.copyWith(heatRaisesGoal: true)
    ..today = app.today
        .withExtra(ExtraSource.steps, 150)
        .withExtra(ExtraSource.weather, 300);
  // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
  app.notifyListeners();
  // ignore: invalid_use_of_visible_for_testing_member
  sample.weather.debugSet(
    Forecast(date: app.today.date, maxCelsius: 29.4, fetchedAt: appNow()),
  );
}

void main() {
  setUpAll(loadPreviewFonts);
  Widget page() => const WeekPage();
  Widget today() => Scaffold(
    body: TodayScreen(onOpenFeatures: () {}, onOpenAnalysis: () {}),
  );
  const steps = [Module.steps];
  shot('week', page, week: sampleWeek, modules: steps);
  shot(
    'week_plus_dark',
    page,
    week: sampleWeek,
    modules: steps,
    plus: true,
    dark: true,
    act: warm,
    scroll: 400,
  );
  shot('week_empty_en', page, lang: 'en');
  shot('week_big', page, week: sampleWeek, textScale: 1.6);
  shot(
    'goal_card',
    today,
    week: sampleWeek,
    plus: true,
    act: warm,
    scroll: 420,
  );
  shot('goal_card_plain', today, scroll: 900, dark: true);
  shot('city', () => const CityPage());
  shot(
    'sheet_once',
    today,
    act: (tester, _) async {
      final context = tester.element(find.byIcon(AppIcons.plus).first);
      showOnceSheet(context).ignore();
    },
  );
  shot(
    'sheet_activity',
    page,
    week: sampleWeek,
    dark: true,
    act: (tester, _) async {
      final context = tester.element(find.byIcon(AppIcons.lock).first);
      showActivitySheet(context, sampleWeek.first).ignore();
    },
  );
}
