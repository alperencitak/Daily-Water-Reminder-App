import 'dart:math';

import 'package:flutter/painting.dart';

import '../theme.dart';

/// Draws what Bob says in a bubble between [left] and [right], with its tail
/// pointing at [mouth]. It stays between [top] and [bottom]. [grown] opens it
/// from 0 to 1.
void paintSpeech(
  Canvas canvas,
  String line, {
  required Offset mouth,
  required double left,
  required double right,
  required double top,
  required double bottom,
  required double scale,
  required double grown,
}) {
  if (grown <= 0) return;
  const pad = EdgeInsets.fromLTRB(15, 11, 15, 12);
  final text = _layout(
    line,
    scale,
    right - left - pad.horizontal,
    max(1, ((bottom - top - pad.vertical) / (15.5 * scale * 1.28)).floor()),
  );
  final width = text.width + pad.horizontal;
  final height = text.height + pad.vertical;
  final y = (mouth.dy - height * 0.62)
      .clamp(top, max(top, bottom - height))
      .toDouble();
  final box = Rect.fromLTWH(right - width, y, width, height);
  final tail = mouth.dy.clamp(box.top + 17, box.bottom - 17).toDouble();
  final bubble = RRect.fromRectAndRadius(box, const Radius.circular(20));
  final point = Path()
    ..moveTo(box.right - 4, tail - 9)
    ..quadraticBezierTo(box.right + 6, tail - 3, box.right + 13, tail + 5)
    ..quadraticBezierTo(box.right + 3, tail + 8, box.right - 6, tail + 8)
    ..close();
  final white = Paint()..color = const Color(0xFFFFFFFF);
  final from = Offset(box.right + 12, tail + 4);
  canvas
    ..save()
    ..translate(from.dx, from.dy)
    ..scale(grown)
    ..translate(-from.dx, -from.dy)
    ..drawShadow(Path()..addRRect(bubble), const Color(0x66063A63), 7, false)
    ..drawRRect(bubble, white)
    ..drawPath(point, white);
  text.paint(canvas, box.topLeft + Offset(pad.left, pad.top));
  canvas.restore();
}

/// The last line, as it is drawn in many frames in a row.
(Object, TextPainter)? _last;

TextPainter _layout(String line, double scale, double maxWidth, int maxLines) {
  final key = (line, scale, maxWidth, maxLines);
  if (_last case (final Object old, final text) when old == key) return text;
  _last?.$2.dispose();
  final text = TextPainter(
    text: TextSpan(
      text: line,
      style: geist(15.5 * scale, 550, color: Sea.ink, height: 1.28),
    ),
    textDirection: TextDirection.ltr,
    ellipsis: '…',
    maxLines: maxLines,
  )..layout(maxWidth: maxWidth);
  _last = (key, text);
  return text;
}
