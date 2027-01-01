import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

/// Fragment shaders, loaded once at the start. Without them (very old GPUs, a
/// failed load) the painters fall back to plain gradients.
abstract final class Shaders {
  static ui.FragmentProgram? water;
  static ui.FragmentProgram? aurora;

  static Future<void> load() async {
    Future<ui.FragmentProgram?> one(String name) async {
      try {
        return await ui.FragmentProgram.fromAsset('shaders/$name.frag');
      } catch (e) {
        debugPrint('Shader $name: $e');
        return null;
      }
    }

    water ??= await one('water');
    aurora ??= await one('aurora');
  }
}
