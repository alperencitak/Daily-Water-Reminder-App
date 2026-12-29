import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remindertodrinkwaterapp/modules/module.dart';
import 'package:remindertodrinkwaterapp/ui/today/today_screen.dart';

import 'common.dart';
import 'shot.dart';

Widget page() => Scaffold(
  body: TodayScreen(onOpenFeatures: () {}, onOpenAnalysis: () {}),
);

void main() {
  setUpAll(loadPreviewFonts);
  const some = [Module.steps, Module.move];
  shot('today', page, modules: some);
  shot('today_mid', page, modules: some, scroll: 560);
  shot('today_low', page, share: 0.1, hour: 15);
  shot('today_dark', page, dark: true, share: 0.8, modules: some);
  shot('today_full_en', page, lang: 'en', share: 1.05, hour: 19);
  shot('today_morning', page, share: 0, hour: 8);
  shot('today_empty', page, share: 0, hour: 20, dark: true);
  shot('today_night', page, share: 0.5, hour: 23, dark: true);
  shot('today_big', page, textScale: 1.6);
}
