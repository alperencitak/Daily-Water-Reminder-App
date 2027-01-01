// ignore_for_file: depend_on_referenced_packages
// Shared helpers for tools that render the app's widgets to PNG files.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remindertodrinkwaterapp/ui/bob/bob_clips.dart';
import 'package:remindertodrinkwaterapp/ui/bob/bob_perch.dart';
import 'package:remindertodrinkwaterapp/ui/shaders.dart';

/// Fonts are not loaded by flutter_test unless asked for.
Future<void> loadPreviewFonts() async {
  Future<void> load(String family, String path) async {
    final file = File(path);
    if (!file.existsSync()) return;
    final loader = FontLoader(family)
      ..addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
    await loader.load();
  }

  final flutter = File(Platform.resolvedExecutable).parent.path;
  // .../bin/cache/artifacts/engine/<platform>/flutter_tester
  final cache = flutter.split(RegExp(r'[\\/]artifacts[\\/]')).first;
  await load('Geist', 'assets/fonts/Geist.ttf');
  await load('Lucide', 'assets/fonts/Lucide.ttf');
  await load(
    'MaterialIcons',
    '$cache/artifacts/material_fonts/materialicons-regular.otf',
  );
  await Shaders.load();
  await BobStill.load(BobStill.values);
  await Future.wait([for (final perch in Perch.values) perch.load()]);
}

Future<ui.Image> capture(WidgetTester tester, GlobalKey key, double ratio) =>
    tester
        .runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          return boundary.toImage(pixelRatio: ratio);
        })
        .then((i) => i!);

Future<void> savePng(WidgetTester tester, ui.Image image, String path) =>
    tester.runAsync(() async {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File(path)
        ..createSync(recursive: true)
        ..writeAsBytesSync(data!.buffer.asUint8List());
    });
