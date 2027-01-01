// Draws the launcher icon: a glass of water in the app's light blue.
//
//   flutter test tool/icon/icon_test.dart
//   python tool/icon/pack.py
//
// The first command writes the layers to build/icon, the second one puts them
// into every size Android and the store need (Pillow has to be installed).
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Matrix4;
import 'package:remindertodrinkwaterapp/ui/widgets/glass_icon.dart';

import '../preview/common.dart';

/// Android's icon layers are 108 dp wide, of which the middle 72 are visible
/// and the middle 66 are never cut off.
const _layer = 108.0;
const _pixels = 1296;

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
    await layer('foreground', _glass);
    await layer('monochrome', _shape);
  });
}

/// Stands a little low, as the water makes its lower half heavier.
const _box = ui.Rect.fromLTWH(35.2, 30.2, 37.6, 47.6);
const _wall = 3.3;

/// The water inside the glass, with its surface at [y] in the glass's height.
ui.Path _water(double y, {double height = 2.6, bool mirrored = false}) {
  final surface = wave(_layer, 0, height);
  final path = surface
    ..lineTo(_layer, _layer)
    ..lineTo(0, _layer)
    ..close();
  // One wave is as wide as the glass.
  final scale = _box.width / _layer;
  final at = Matrix4.translationValues(
    mirrored ? _box.right : _box.left,
    _box.top + _box.height * y,
    0,
  )..scaleByDouble(mirrored ? -scale : scale, 1, 1, 1);
  return path.transform(at.storage);
}

void _glass(ui.Canvas canvas) {
  final glass = glassPath(_box);
  canvas
    ..drawPath(
      glass.shift(const ui.Offset(0, 2.4)),
      ui.Paint()
        ..color = const ui.Color(0x47064A80)
        ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 3),
    )
    // The empty part is thick, frosted glass.
    ..drawPath(glass, ui.Paint()..color = const ui.Color(0xFFE9F7FF))
    ..save()
    ..clipPath(glass)
    ..drawPath(
      _water(0.36, mirrored: true),
      ui.Paint()..color = const ui.Color(0xFF7FD3FC),
    )
    ..drawPath(
      _water(0.41),
      ui.Paint()
        ..shader = ui.Gradient.linear(
          ui.Offset(0, _box.top + _box.height * 0.4),
          _box.bottomCenter,
          const [ui.Color(0xFF2FA6F0), ui.Color(0xFF0B6FC2)],
        ),
    )
    ..restore();
  // A reflection along the left side.
  canvas
    ..drawLine(
      const ui.Offset(42.6, 53.2),
      const ui.Offset(43.8, 65),
      ui.Paint()
        ..color = const ui.Color(0x8CFFFFFF)
        ..strokeWidth = 2.4
        ..strokeCap = ui.StrokeCap.round,
    )
    ..drawPath(
      glass,
      ui.Paint()
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = _wall
        ..strokeJoin = ui.StrokeJoin.round
        ..color = const ui.Color(0xFFFFFFFF),
    );
}

/// Only the shape, for themed icons.
void _shape(ui.Canvas canvas) {
  final glass = glassPath(_box);
  final white = ui.Paint()..color = const ui.Color(0xFFFFFFFF);
  canvas
    ..save()
    ..clipPath(glass)
    ..drawPath(_water(0.41), white)
    ..restore()
    ..drawPath(
      glass,
      ui.Paint()
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = _wall
        ..strokeJoin = ui.StrokeJoin.round
        ..color = const ui.Color(0xFFFFFFFF),
    );
}

void _background(ui.Canvas canvas) {
  const all = ui.Rect.fromLTWH(0, 0, _layer, _layer);
  canvas
    ..drawRect(
      all,
      ui.Paint()
        ..shader = ui.Gradient.linear(
          const ui.Offset(30, 14),
          const ui.Offset(78, 98),
          const [ui.Color(0xFF7FD8FF), ui.Color(0xFF3DB2F6)],
        ),
    )
    ..drawRect(
      all,
      ui.Paint()
        ..shader = ui.Gradient.radial(const ui.Offset(78, 22), 52, const [
          ui.Color(0x80FFFFFF),
          ui.Color(0x00FFFFFF),
        ]),
    );
}
