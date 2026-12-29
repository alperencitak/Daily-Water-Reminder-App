import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

/// A costly but soft shader, drawn small and only now and then, and stretched
/// over its place in every frame. Saves most of the work of the graphics chip.
class ShaderImage {
  ShaderImage({required this.scale, required this.every});

  /// Pixels of the picture per logical pixel on the screen.
  final double scale;

  /// Seconds a picture lasts.
  final double every;

  ui.Image? _image;
  double _time = 0;
  Object? _state;

  /// Fills [rect]. [shader] gets the size of the small picture and how much
  /// smaller it is. A new [state] asks for a new picture at once.
  void paint(
    Canvas canvas,
    Rect rect,
    double time,
    Object state,
    ui.Shader Function(Size size, double scale) shader,
  ) {
    if (rect.isEmpty) return;
    var image = _image;
    if (image == null || state != _state || (time - _time).abs() >= every) {
      final width = (rect.width * scale).ceil();
      final height = (rect.height * scale).ceil();
      final size = Size(width.toDouble(), height.toDouble());
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawRect(
        Offset.zero & size,
        Paint()..shader = shader(size, width / rect.width),
      );
      final picture = recorder.endRecording();
      image?.dispose();
      image = _image = picture.toImageSync(width, height);
      picture.dispose();
      _time = time;
      _state = state;
    }
    canvas.drawImageRect(
      image,
      Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
      rect,
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  void dispose() {
    _image?.dispose();
    _image = null;
  }
}
