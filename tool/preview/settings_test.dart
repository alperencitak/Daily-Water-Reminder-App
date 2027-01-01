import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remindertodrinkwaterapp/state/premium_state.dart';
import 'package:remindertodrinkwaterapp/ui/onboarding/onboarding_screen.dart';
import 'package:remindertodrinkwaterapp/ui/plus/paywall_screen.dart';
import 'package:remindertodrinkwaterapp/ui/settings/goal_page.dart';
import 'package:remindertodrinkwaterapp/ui/settings/reminders_page.dart';
import 'package:remindertodrinkwaterapp/ui/settings/settings_screen.dart';

import 'common.dart';
import 'sample.dart';
import 'shot.dart';

Widget page() => const Scaffold(body: SettingsScreen());

Future<void> offers(WidgetTester tester, Sample sample) async {
  // ignore: invalid_use_of_visible_for_testing_member
  sample.premium.debugSet(status: StoreStatus.ready, offer: sampleOffer);
}

void main() {
  setUpAll(loadPreviewFonts);
  setUp(mockPackageInfo);
  shot('settings', page);
  shot('settings_low', page, scroll: 900);
  shot('settings_plus_dark', page, dark: true, plus: true);
  shot('settings_big_en', page, lang: 'en', textScale: 1.6);
  shot(
    'settings_dark_en',
    page,
    dark: true,
    lang: 'en',
    plus: true,
    scroll: 260,
  );
  shot('goal', () => const GoalPage());
  shot('reminders', () => const RemindersPage());
  shot('reminders_low', () => const RemindersPage(), scroll: 900);
  Future<void> pickTime(WidgetTester tester, Sample sample) =>
      tester.tap(find.byType(IntrinsicWidth).first);
  shot('time_en', () => const RemindersPage(), act: pickTime, lang: 'en');
  shot('time_dark', () => const RemindersPage(), act: pickTime, dark: true);
  shot('paywall', () => const PaywallScreen(), act: offers);
  shot(
    'paywall_closed',
    () => const PaywallScreen(),
    act: (tester, sample) async =>
        // ignore: invalid_use_of_visible_for_testing_member
        sample.premium.debugSet(status: StoreStatus.unavailable),
  );
  shot('paywall_low', () => const PaywallScreen(), act: offers, scroll: 2000);
  shot(
    'paywall_big_en',
    () => const PaywallScreen(),
    act: offers,
    lang: 'en',
    textScale: 1.4,
  );
  for (var step = 0; step < 5; step++) {
    shot(
      'onboarding$step',
      () => OnboardingScreen(onDone: () async {}),
      dark: step == 2,
      act: (tester, sample) async {
        for (var i = 0; i < step; i++) {
          await tester.tap(find.text(i == 0 ? 'Başlayalım' : 'Devam'));
          await tester.pump(const Duration(milliseconds: 800));
        }
      },
    );
  }
}
