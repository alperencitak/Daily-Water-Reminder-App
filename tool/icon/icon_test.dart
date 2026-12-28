// Draws the launcher icon with the app's own fish and colours.
//
//   flutter test tool/icon/icon_test.dart
//   python tool/icon/pack.py
//
// The first command writes the layers to build/icon, the second one puts them
// into every size Android and the store need (Pillow has to be installed).
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:remindertodrinkwaterapp/ui/tank/fish_painter.dart';
import 'package:remindertodrinkwaterapp/ui/tank/tank_painter.dart';

import '../preview/common.dart';

/// Android's icon layers are 108 dp wide, of which the middle 72 are visible
/// and the middle 66 are never cut off.
const _layer = 108.0;
const _pixels = 1296;

/// Body length of the fish; with its tail it is about 1.6 times as long.
const _fish = 37.5;

void main() {
  testWidgets('icon layers', (tester) async {
    Future<void> layer(String name, void Function(ui.Canvas) draw) async {
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder)..scale(_pixels / _layer);
      draw(canvas);
      final picture = recorder.endRecording();
      final image = await tester.runAsync(
        () => picture.toImage(_pixels, _pixels),
      );
      await savePng(tester, image!, 'build/icon/$name.png');
    }

    await layer('background', _background);
    await layer('foreground', _drawFish);
  });
}

void _drawFish(ui.Canvas canvas) {
  canvas
    ..translate(_layer / 2 + _fish * 0.29, _layer / 2 + 1.5)
    ..rotate(-0.07)
    ..scale(_fish);
  FishPainter(FishStyle.of('ember').palette)
      .paint(canvas, const FishPose(time: 1.4, speed: 0.2));
}

void _background(ui.Canvas canvas) {
  const all = ui.Rect.fromLTWH(0, 0, _layer, _layer);
  void glow(double x, double y, double radius, int color) => canvas.drawRect(
    all,
    ui.Paint()
      ..shader = ui.Gradient.radial(ui.Offset(x, y), radius, [
        ui.Color(color),
        ui.Color(color & 0xFFFFFF),
      ]),
  );
  canvas.drawRect(all, ui.Paint()..color = const ui.Color(0xFF0E1330));
  glow(84, 16, 52, 0xE68A48F0);
  glow(28, 22, 40, 0x994257F0);

  double surface(double x) => 35.5 + 1.8 * sin(x / _layer * 4 * pi + 0.6);
  final line = ui.Path()..moveTo(0, surface(0));
  for (var x = 1.0; x <= _layer; x++) {
    line.lineTo(x, surface(x));
  }
  final body = ui.Path.from(line)
    ..lineTo(_layer, _layer)
    ..lineTo(0, _layer)
    ..close();
  canvas.drawPath(
    body,
    ui.Paint()
      ..shader = ui.Gradient.linear(
        const ui.Offset(0, 33),
        const ui.Offset(0, 100),
        const [ui.Color(0xFF4A74FF), TankLook.mid, ui.Color(0xFF1B1E66)],
        const [0, 0.55, 1],
      ),
  );
  canvas.drawPath(
    line,
    ui.Paint()
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = const ui.Color(0xD9E4EAFF),
  );
  for (final (x, y, r) in const [(83.0, 46.0, 1.8), (78.5, 41.0, 1.1)]) {
    canvas.drawCircle(
      ui.Offset(x, y),
      r,
      ui.Paint()..color = const ui.Color(0x73FFFFFF),
    );
  }
}
