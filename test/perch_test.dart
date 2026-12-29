import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remindertodrinkwaterapp/ui/bob/bob_perch.dart';

/// Bob on the edge of a card.
void main() {
  Widget page(Widget child, {bool still = false}) => MediaQuery(
    data: MediaQueryData(disableAnimations: still),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: child),
    ),
  );

  testWidgets('his films fit the place they are drawn in', (tester) async {
    await tester.runAsync(() async {
      for (final perch in Perch.values) {
        final codec = await ui.instantiateImageCodecFromBuffer(
          await rootBundle.loadBuffer(perch.asset),
        );
        final image = (await codec.getNextFrame()).image;
        expect(codec.frameCount, greaterThan(20), reason: perch.name);
        expect(image.width / 3, closeTo(perch.size.width, 0.5));
        expect(image.height / 3, closeTo(perch.size.height, 0.5));
        image.dispose();
        codec.dispose();
      }
    });
  });

  testWidgets('the card stays as large as it is and can be tapped', (
    tester,
  ) async {
    var taps = 0;
    const card = SizedBox(width: 320, height: 120);
    for (final perch in Perch.values) {
      await tester.pumpWidget(
        page(
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => taps++,
            child: PerchedBob(perch, child: card),
          ),
        ),
      );
      final area = tester.getRect(find.byType(PerchedBob));
      expect(area.size, const Size(320, 120));
      // Where his arms are.
      await tester.tapAt(area.topRight + const Offset(-50, 10));
    }
    expect(taps, Perch.values.length);
  });

  testWidgets('he rests between two movements', (tester) async {
    await tester.runAsync(Perch.hug.load);
    await tester.pumpWidget(
      page(const PerchedBob(Perch.hug, child: SizedBox(width: 320))),
    );
    Future<bool> movesAfter(Duration wait) async {
      await tester.pump(wait);
      await tester.pump(const Duration(milliseconds: 16));
      return tester.binding.hasScheduledFrame;
    }

    expect(await movesAfter(const Duration(seconds: 1)), isFalse);
    expect(await movesAfter(Perch.hug.rest), isTrue);
    for (var i = 0; i < 400 && tester.binding.hasScheduledFrame; i++) {
      // The decoder works outside of the test's own time.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 4)),
      );
      await tester.pump(const Duration(milliseconds: 40));
    }
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(await movesAfter(Perch.hug.rest), isTrue);

    await tester.pumpWidget(
      page(
        const PerchedBob(Perch.hug, child: SizedBox(width: 320)),
        still: true,
      ),
    );
    expect(await movesAfter(const Duration(seconds: 20)), isFalse);
  });
}
