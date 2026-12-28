import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remindertodrinkwaterapp/data/water_repository.dart';
import 'package:remindertodrinkwaterapp/modules/module.dart';
import 'package:remindertodrinkwaterapp/ui/analysis/measure_sheet.dart';
import 'package:remindertodrinkwaterapp/ui/icons.dart';
import 'package:remindertodrinkwaterapp/ui/onboarding/news_sheet.dart';
import 'package:remindertodrinkwaterapp/ui/shell.dart';
import 'package:remindertodrinkwaterapp/ui/today/amount_sheet.dart';
import 'package:remindertodrinkwaterapp/ui/today/reminder_card.dart';
import 'package:remindertodrinkwaterapp/ui/widgets/permission_sheet.dart';

import 'common.dart';
import 'sample.dart';
import 'shot.dart';

/// Whole screens with the navigation, and the sheets on top of them.
void main() {
  setUpAll(loadPreviewFonts);
  setUp(mockPackageInfo);
  Widget page() => AppShell(repo: WaterRepository());
  const some = [Module.steps, Module.move];

  void sheet(
    String name,
    Future<void> Function(BuildContext) open, {
    bool dark = false,
  }) => shot(
    name,
    page,
    dark: dark,
    act: (tester, sample) async {
      sample.app.notificationsAllowed = true;
      open(tester.element(find.byIcon(AppIcons.layoutGrid)));
    },
  );

  shot('shell', page, modules: some, plus: true);
  shot(
    'shell_features_dark',
    page,
    modules: some,
    dark: true,
    act: (tester, _) => tester.tap(find.byIcon(AppIcons.layoutGrid)),
  );
  sheet('sheet_amount', (c) => showAmountSheet(c, ml: 250));
  sheet('sheet_pause', showPauseSheet, dark: true);
  sheet('sheet_news', showNews);
  sheet('sheet_permission', showPermissionSheet);
  sheet('sheet_measure', showMeasureSheet, dark: true);
}
