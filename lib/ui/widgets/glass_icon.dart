import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// A glass of water, the same as on the app icon. The more [ml], the larger.
class GlassIcon extends StatelessWidget {
  const GlassIcon(this.ml, {super.key, required this.size, this.color});

  final int ml;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(size * 0.8, size),
    painter: _GlassPainter(
      color ?? IconTheme.of(context).color ?? Colors.white,
      // 100 ml is a small glass, 500 ml a large one.
      0.72 + 0.28 * ((ml - 100) / 400).clamp(0.0, 1.0),
    ),
  );
}

class _GlassPainter extends CustomPainter {
  _GlassPainter(this.color, this.scale);

  final Color color;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    // All glasses stand on the same line.
    final h = size.height * 0.92 * scale;
    final w = h * 0.78;
    canvas.translate((size.width - w) / 2, size.height * 0.96 - h);
    final stroke = max(1.6, size.height * 0.075);
    final glass = glassPath(Rect.fromLTWH(0, 0, w, h).deflate(stroke / 2));
    canvas
      ..save()
      ..clipPath(glass)
      ..drawPath(
        wave(w, h * 0.42, h * 0.045)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close(),
        Paint()..color = color.withValues(alpha: color.a * 0.42),
      )
      ..restore()
      ..drawPath(
        glass,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeJoin = StrokeJoin.round
          ..color = color,
      );
  }

  @override
  bool shouldRepaint(_GlassPainter old) =>
      old.color != color || old.scale != scale;
}

/// A tumbler that gets narrower towards a rounded foot.
Path glassPath(Rect r) {
  final inset = r.width * 0.15;
  final round = r.width * 0.16;
  // The side leans in, so the foot starts a little inside of it.
  final lean = inset * round / r.height;
  return Path()
    ..moveTo(r.left, r.top)
    ..lineTo(r.right, r.top)
    ..lineTo(r.right - inset + lean, r.bottom - round)
    ..quadraticBezierTo(
      r.right - inset,
      r.bottom,
      r.right - inset - round,
      r.bottom,
    )
    ..lineTo(r.left + inset + round, r.bottom)
    ..quadraticBezierTo(
      r.left + inset,
      r.bottom,
      r.left + inset - lean,
      r.bottom - round,
    )
    ..close();
}

/// The surface of the water at [y], from the left edge to [width].
Path wave(double width, double y, double height) => Path()
  ..moveTo(0, y)
  ..cubicTo(
    width * 0.25,
    y - height * 1.6,
    width * 0.4,
    y - height * 1.2,
    width * 0.5,
    y,
  )
  ..cubicTo(
    width * 0.6,
    y + height * 1.2,
    width * 0.75,
    y + height * 1.6,
    width,
    y,
  );
