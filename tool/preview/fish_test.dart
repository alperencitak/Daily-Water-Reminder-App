// Bob on his own, large: every colour, and the poses that differ most.
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remindertodrinkwaterapp/ui/tank/fish_painter.dart';

import 'common.dart';

void main() {
  testWidgets('fish', (tester) async {
    const cell = Size(460, 330);
    const poses = [
      FishPose(time: 8.4),
      FishPose(time: 11.2, speed: 0.8, climb: -0.4),
      FishPose(time: 6.1, energy: 0.2),
    ];
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    for (final (row, style) in fishStyles.indexed) {
      for (final (column, pose) in poses.indexed) {
        final at = Offset(column * cell.width, row * cell.height) & cell;
        canvas.drawRect(
          at,
          Paint()
            ..shader = ui.Gradient.linear(at.topCenter, at.bottomCenter, const [
              Color(0xFF3F62F2),
              Color(0xFF15184C),
            ]),
        );
        canvas
          ..save()
          ..translate(at.center.dx + 60, at.center.dy)
          ..scale(230);
        FishPainter(style.palette).paint(canvas, pose);
        canvas.restore();
      }
    }
    final image = await tester.runAsync(
      () => recorder.endRecording().toImage(
        (cell.width * poses.length).round(),
        (cell.height * fishStyles.length).round(),
      ),
    );
    await savePng(tester, image!, 'build/preview/fish.png');
  });
}
