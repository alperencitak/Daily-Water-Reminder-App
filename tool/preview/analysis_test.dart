import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remindertodrinkwaterapp/ai/period.dart';
import 'package:remindertodrinkwaterapp/modules/module.dart';
import 'package:remindertodrinkwaterapp/ui/analysis/analysis_screen.dart';
import 'package:remindertodrinkwaterapp/ui/analysis/day_page.dart';
import 'package:remindertodrinkwaterapp/ui/analysis/plan_page.dart';
import 'package:remindertodrinkwaterapp/ui/analysis/report_page.dart';

import 'common.dart';
import 'sample.dart';
import 'shot.dart';

Widget page() => const Scaffold(body: AnalysisScreen());

Future<void> Function(WidgetTester, Sample) done(
  String lang, {
  Span span = Span.week,
}) => (tester, sample) async {
  sample.addAnalysis(span, DateTime(2026, 11, 12), lang);
};

void main() {
  setUpAll(loadPreviewFonts);
  final week = Period.around(Span.week, DateTime(2026, 11, 12));
  const steps = [Module.steps];
  shot('analysis', page);
  shot('analysis_done', page, act: done('tr'), plus: true);
  shot('analysis_dark_en', page, act: done('en'), dark: true, lang: 'en');
  shot('analysis_big', page, textScale: 1.6);
  shot('analysis_mid', page, scroll: 760, modules: steps);
  shot('analysis_low', page, scroll: 1500, modules: steps);
  shot(
    'analysis_month',
    page,
    dark: true,
    act: (tester, sample) async {
      await tester.tap(find.text('Ay'));
      await tester.pump(const Duration(milliseconds: 400));
    },
  );
  shot('report', () => ReportPage(period: week), act: done('tr'));
  shot(
    'report_low',
    () => ReportPage(period: week),
    act: done('tr'),
    scroll: 900,
  );
  shot(
    'report_dark_en',
    () => ReportPage(period: week),
    act: done('en'),
    dark: true,
    lang: 'en',
  );
  shot('plan', () => const PlanPage());
  shot('day', () => DayPage(DateTime(2026, 11, 10)), modules: steps);
  shot('analysis_new', page, days: 0, share: 0.2);
}
