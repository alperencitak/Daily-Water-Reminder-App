import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remindertodrinkwaterapp/data/activities.dart';
import 'package:remindertodrinkwaterapp/data/water_repository.dart';
import 'package:remindertodrinkwaterapp/modules/module.dart';
import 'package:remindertodrinkwaterapp/ui/shell.dart';
import 'package:remindertodrinkwaterapp/ui/widgets/nav_bar.dart';

import '../tool/preview/common.dart';
import '../tool/preview/sample.dart';

final testNow = DateTime(2026, 11, 12, 14, 20);

/// The water never stops moving, so pumpAndSettle would never return.
Future<void> frames(WidgetTester tester, [int count = 20]) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Takes the app down and lets its last timers run out.
Future<void> close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 12));
}

Future<Sample> openApp(
  WidgetTester tester, {
  Greeting greeting = Greeting.none,
  double share = 0.4,
  bool plus = false,
  int days = 20,
  String lang = 'en',
  bool dark = false,
  String aiUrl = 'https://ai.example',
  List<Module> modules = const [],
  List<WeeklyActivity> week = const [],
  Future<void> Function(WaterRepository repo)? prepare,
}) async {
  final sample = await Sample.create(
    now: testNow,
    share: share,
    plus: plus,
    days: days,
    aiUrl: aiUrl,
    enabled: modules,
    week: week,
  );
  final repo = WaterRepository();
  await repo.setFlag(WaterRepository.permissionAskedKey, true);
  await prepare?.call(repo);
  await tester.pumpWidget(
    sample.wrap(
      AppRoot(repo: repo, greeting: greeting),
      locale: Locale(lang),
      dark: dark,
    ),
  );
  await frames(tester, 6);
  return sample;
}

void selectTab(WidgetTester tester, int tab) =>
    tester.widget<NavBar>(find.byType(NavBar)).onChanged(tab);

Future<void> tapText(WidgetTester tester, String text) async {
  // Lists only build what is near the screen.
  for (var i = 0; i < 8 && find.text(text).evaluate().isEmpty; i++) {
    await tester.drag(
      find.byType(Scrollable).hitTestable().first,
      const Offset(0, -300),
    );
    await tester.pump();
  }
  await tester.ensureVisible(find.text(text).first);
  await tester.pump();
  await tester.tap(find.text(text).first);
  await frames(tester);
}

/// Fonts, and a phone without ads or a home screen widget.
void setUpApp() {
  setUpAll(loadPreviewFonts);

  setUp(() {
    mockPackageInfo();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    // No ad unit, so nothing tries to load an ad.
    messenger.setMockMethodCallHandler(
      const MethodChannel('dwr/native'),
      (call) async => call.method == 'adUnitId' ? '' : null,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('home_widget'),
      (call) async =>
          call.method == 'getInstalledWidgets' ? const <Object>[] : true,
    );
  });
}
