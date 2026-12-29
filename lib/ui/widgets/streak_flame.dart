import 'dart:math';

import 'package:flutter/widgets.dart';

import 'loop.dart';

/// The flame of the daily streak, from red to yellow, with a quiet flicker.
class StreakFlame extends StatelessWidget {
  const StreakFlame({super.key, this.size = 22});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Loop(
      duration: const Duration(milliseconds: 2400),
      still: 0,
      builder: (_, t, _) => CustomPaint(painter: _FlamePainter(t)),
    ),
  );
}

class _FlamePainter extends CustomPainter {
  _FlamePainter(this.t);

  final double t;

  // In a box of 24. ic_widget_flame.xml has the same shapes.
  static final _outer = Path()
    ..moveTo(13.2, 0.8)
    ..cubicTo(14.0, 4.3, 12.3, 6.2, 10.3, 8.4)
    ..cubicTo(9.9, 7.5, 9.6, 6.8, 9.5, 5.9)
    ..cubicTo(6.6, 8.3, 4.4, 11.4, 4.4, 15.0)
    ..cubicTo(4.4, 19.7, 7.8, 23.2, 12, 23.2)
    ..cubicTo(16.2, 23.2, 19.6, 19.8, 19.6, 15.2)
    ..cubicTo(19.6, 12.2, 18.3, 10.0, 17.1, 8.2)
    ..cubicTo(16.8, 9.5, 16.3, 10.4, 15.4, 11.0)
    ..cubicTo(16.2, 6.9, 15.9, 3.2, 13.2, 0.8)
    ..close();
  static final _inner = Path()
    ..moveTo(12.3, 11.6)
    ..cubicTo(12.3, 14.0, 8.4, 15.0, 8.4, 18.3)
    ..cubicTo(8.4, 20.7, 10.0, 22.2, 12, 22.2)
    ..cubicTo(14.0, 22.2, 15.6, 20.7, 15.6, 18.4)
    ..cubicTo(15.6, 15.6, 13.6, 14.4, 12.3, 11.6)
    ..close();

  Shader _gradient(List<Color> colors, Rect rect, [List<double>? stops]) =>
      LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
        stops: stops,
      ).createShader(rect);

  @override
  void paint(Canvas canvas, Size size) {
    final a = t * 2 * pi;
    // Rooted at the bottom, the tip sways.
    void sway(double lean, double stretch) => canvas
      ..translate(12, 23)
      ..skew(lean, 0)
      ..scale(1, 1 + stretch)
      ..translate(-12, -23);
    canvas
      ..save()
      ..scale(size.width / 24)
      ..save();
    sway(sin(a) * 0.05, sin(a * 2) * 0.025);
    canvas
      ..drawPath(
        _outer,
        Paint()
          ..shader = _gradient(
            const [Color(0xFFF7452B), Color(0xFFFF8A1F), Color(0xFFFFC02E)],
            const Rect.fromLTRB(4, 1, 20, 23),
            const [0.05, 0.55, 1],
          ),
      )
      ..restore();
    sway(-sin(a + 0.8) * 0.06, sin(a * 2 + 1) * 0.06);
    canvas
      ..drawPath(
        _inner,
        Paint()
          ..shader = _gradient(const [
            Color(0xFFFFD84A),
            Color(0xFFFFF3B8),
          ], const Rect.fromLTRB(8, 12, 16, 22)),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_FlamePainter old) => old.t != t;
}
