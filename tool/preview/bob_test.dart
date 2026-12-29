import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remindertodrinkwaterapp/ui/bob/bob_clips.dart';
import 'package:remindertodrinkwaterapp/ui/bob/bob_perch.dart';
import 'package:remindertodrinkwaterapp/ui/tank/tank_card.dart';

import 'common.dart';
import 'sample.dart';

/// Lets Bob live in the tank and puts a picture of every second side by side:
/// build/preview/bob_[name].png.
void film(
  String name, {
  required double share,
  int hour = 14,
  int seconds = 24,
  bool dark = false,
  Map<int, Future<void> Function(WidgetTester, Sample)> at = const {},
}) => testWidgets('bob $name', (tester) async {
  usePhone(tester);
  final sample = await Sample.create(
    now: DateTime(2026, 11, 12, hour, 20),
    share: share,
  );
  final key = GlobalKey();
  await tester.pumpWidget(
    sample.wrap(
      Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: RepaintBoundary(key: key, child: const TankCard()),
          ),
        ),
      ),
      locale: const Locale('tr'),
      dark: dark,
    ),
  );
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  const across = 6;
  Size cell = Size.zero;
  for (var frame = 0; frame < seconds * 20; frame++) {
    // The decoder works outside of the test's own time.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 12)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    if (frame % 20 != 10) continue;
    final second = frame ~/ 20;
    await at[second]?.call(tester, sample);
    final box =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = (await tester.runAsync(() => box.toImage(pixelRatio: 0.9)))!;
    cell = Size(image.width + 8, image.height + 8);
    canvas.drawImage(
      image,
      Offset(second % across * cell.width, second ~/ across * cell.height),
      Paint(),
    );
  }
  final sheet = await tester.runAsync(
    () => recorder.endRecording().toImage(
      (cell.width * across).round(),
      (cell.height * (seconds / across).ceil()).round(),
    ),
  );
  await savePng(tester, sheet!, 'build/preview/bob_$name.png');
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 12));
});

void main() {
  setUpAll(loadPreviewFonts);

  testWidgets('every clip can be played', (tester) async {
    await tester.runAsync(() async {
      for (final clip in BobClip.values) {
        final codec = await ui.instantiateImageCodecFromBuffer(
          await DefaultAssetBundle.of(tester.binding.rootElement!)
              .loadBuffer(clip.asset),
        );
        expect(codec.frameCount, greaterThan(20), reason: clip.name);
        codec.dispose();
      }
    });
  });

  testWidgets('bob on cards', (tester) async {
    usePhone(tester);
    final key = GlobalKey();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(),
          child: Center(
            child: RepaintBoundary(
              key: key,
              child: ColoredBox(
                color: const Color(0xFFEFF7FD),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final perch in Perch.values)
                      Padding(
                        padding: EdgeInsets.fromLTRB(8, perch.edge, 20, 4),
                        child: PerchedBob(
                          perch,
                          child: const SizedBox(
                            width: 140,
                            height: 50,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Color(0xFF1776C8),
                                borderRadius: BorderRadius.all(
                                  Radius.circular(28),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    var size = Size.zero;
    const pictures = 11;
    for (var i = 0; i < pictures * 14; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 12)),
      );
      await tester.pump(const Duration(milliseconds: 50));
      if (i % 14 != 13) continue;
      final image = await capture(tester, key, 1.2);
      size = Size(image.width.toDouble(), image.height.toDouble());
      canvas.drawImage(image, Offset(i ~/ 14 * size.width, 0), Paint());
    }
    final sheet = await tester.runAsync(
      () => recorder.endRecording().toImage(
        (size.width * pictures).round(),
        size.height.round(),
      ),
    );
    await savePng(tester, sheet!, 'build/preview/bob_cards.png');
    await tester.pumpWidget(const SizedBox());
  });

  film(
    'day',
    share: 0.55,
    at: {14: (tester, sample) async => sample.app.addDrink(1750)},
  );
  film('empty', share: 0, hour: 20, seconds: 18, dark: true);
  film(
    'goal',
    share: 0.95,
    hour: 17,
    seconds: 18,
    at: {5: (tester, sample) async => sample.app.addDrink(2400)},
  );
  film('night', share: 0.6, hour: 23, seconds: 12, dark: true);
}
