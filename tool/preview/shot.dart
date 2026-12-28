import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remindertodrinkwaterapp/data/activities.dart';
import 'package:remindertodrinkwaterapp/modules/module.dart';

import 'common.dart';
import 'sample.dart';

/// Renders one page to build/preview/[name].png.
void shot(
  String name,
  Widget Function() page, {
  int hour = 14,
  double share = 0.62,
  bool plus = false,
  bool dark = false,
  int days = 34,
  String lang = 'tr',
  double scroll = 0,
  double textScale = 1,
  List<Module> modules = const [],
  String aiUrl = 'https://ai.example',
  String? fish,
  List<WeeklyActivity> week = const [],
  Future<void> Function(WidgetTester tester, Sample sample)? act,
}) => testWidgets(name, (tester) async {
  debugDisableShadows = false;
  usePhone(tester);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  final sample = await Sample.create(
    now: DateTime(2026, 11, 12, hour, 20),
    share: share,
    plus: plus,
    days: days,
    enabled: modules,
    aiUrl: aiUrl,
    fish: fish,
    week: week,
  );
  final key = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: sample.wrap(page(), locale: Locale(lang), dark: dark),
    ),
  );
  Future<void> settle(int frames) async {
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 40));
    }
  }

  // Lets assets such as shaders load.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 250)),
  );
  await settle(40);
  if (act != null) {
    await act(tester, sample);
    await settle(30);
  }
  if (scroll > 0) {
    final position = tester
        .stateList<ScrollableState>(find.byType(Scrollable))
        .firstWhere((s) => s.position.axis == Axis.vertical)
        .position;
    position.jumpTo(scroll.clamp(0, position.maxScrollExtent));
    await settle(4);
  }
  await savePng(
    tester,
    await capture(tester, key, 1.3),
    'build/preview/$name.png',
  );
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 11));
  tester.platformDispatcher.clearTextScaleFactorTestValue();
  debugDisableShadows = true;
});
