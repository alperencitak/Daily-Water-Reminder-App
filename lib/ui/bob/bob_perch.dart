import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// The places Bob has found on the cards of the app. The part of him that is
/// behind the card is cut away in the picture, his arms reach over its edge.
enum Perch {
  /// Around the upper right corner, holding it tight now and then.
  hug(Size(100, 91.3), edge: 58.4, corner: 18.5, rest: Duration(seconds: 5)),

  /// On the edge, reading along.
  sit(Size(113.3, 102.7), edge: 66.9, rest: Duration(seconds: 3)),

  /// Asleep on the edge.
  lie(Size(112, 85.3), edge: 52.7, rest: Duration(milliseconds: 500)),

  /// Behind the card, only his eyes and two hands to be seen.
  peek(Size(78, 70.7), edge: 49.9, rest: Duration(seconds: 6));

  const Perch(
    this.size, {
    required this.edge,
    this.corner = 0,
    required this.rest,
  });

  final Size size;

  /// How far below the top of the picture the card begins.
  final double edge;

  /// How far the picture goes beyond the right side of the card.
  final double corner;

  /// Between two movements.
  final Duration rest;

  static final _still = <Perch, ui.Image>{};

  String get asset => 'assets/bob/perch_$name.webp';

  Future<ui.Codec> _open() async =>
      ui.instantiateImageCodecFromBuffer(await rootBundle.loadBuffer(asset));

  /// Decodes the picture he rests in.
  Future<void> load() async {
    if (_still.containsKey(this)) return;
    final codec = await _open();
    final image = (await codec.getNextFrame()).image;
    codec.dispose();
    if (_still.containsKey(this)) {
      image.dispose();
    } else {
      _still[this] = image;
    }
  }
}

/// A card with Bob on it. He takes no room of his own: leave [Perch.edge] free
/// above the card.
class PerchedBob extends StatelessWidget {
  const PerchedBob(
    this.perch, {
    super.key,
    this.right = 0,
    required this.child,
  });

  final Perch perch;

  /// From the right side of the card.
  final double right;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      child,
      Positioned(
        top: -perch.edge,
        right: right - perch.corner,
        width: perch.size.width,
        height: perch.size.height,
        child: IgnorePointer(
          child: RepaintBoundary(child: _Film(perch, key: ValueKey(perch))),
        ),
      ),
    ],
  );
}

/// Moves for two or three seconds, then rests without costing anything.
class _Film extends StatefulWidget {
  const _Film(this.perch, {super.key});

  final Perch perch;

  @override
  State<_Film> createState() => _FilmState();
}

class _FilmState extends State<_Film> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _frame = ValueNotifier<ui.Image?>(null);
  Timer? _rest;
  ui.Codec? _codec;
  bool _busy = false;

  Duration _last = Duration.zero;

  /// Until the next frame is due.
  Duration _wait = Duration.zero;

  /// The frame on show, and the one after it.
  int _index = 0;
  ui.FrameInfo? _next;

  Perch get perch => widget.perch;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      await perch.load();
    } catch (e) {
      debugPrint('Bob ${perch.name}: $e');
      return;
    }
    if (mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _rest?.cancel();
      _rest = null;
      _ticker.stop();
      _show(null);
    } else if (!_ticker.isActive && _rest == null) {
      _pause();
    }
  }

  void _pause() => _rest = Timer(perch.rest, () {
    _rest = null;
    _last = Duration.zero;
    // Stands still as long as the page isn't on show.
    _ticker.start();
  });

  void _tick(Duration elapsed) {
    _wait -= elapsed - _last;
    _last = elapsed;
    final next = _next;
    if (_wait <= Duration.zero && next != null) {
      // Late frames are shown late, none of them is skipped.
      _wait = next.duration;
      _show(next.image);
      _next = null;
      _index++;
    }
    final codec = _codec;
    if (codec != null &&
        _index >= codec.frameCount - 1 &&
        _wait <= Duration.zero) {
      // The last one leads back to the first.
      _ticker.stop();
      _show(null);
      _index = 0;
      _pause();
    } else if (_next == null &&
        !_busy &&
        (codec == null || _index < codec.frameCount - 1)) {
      _decode();
    }
  }

  Future<void> _decode() async {
    _busy = true;
    try {
      final codec = _codec ??= await perch._open();
      // He is in the first pose already.
      if (mounted && _index == 0) (await codec.getNextFrame()).image.dispose();
      final next = mounted ? await codec.getNextFrame() : null;
      if (mounted) {
        _next = next;
      } else {
        next?.image.dispose();
      }
    } catch (e) {
      // He rests.
      debugPrint('Bob ${perch.name}: $e');
      if (mounted) _ticker.stop();
    }
    _busy = false;
    if (!mounted) _codec?.dispose();
  }

  void _show(ui.Image? image) {
    final old = _frame.value;
    _frame.value = image;
    old?.dispose();
  }

  @override
  void dispose() {
    _rest?.cancel();
    _ticker.dispose();
    _next?.image.dispose();
    _frame.value?.dispose();
    _frame.dispose();
    // Otherwise the decoder is still at it and cleans up when it is done.
    if (!_busy) _codec?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: perch.size,
    painter: _FilmPainter(_frame, Perch._still[perch]),
  );
}

class _FilmPainter extends CustomPainter {
  _FilmPainter(this.frame, this.still) : super(repaint: frame);

  final ValueListenable<ui.Image?> frame;
  final ui.Image? still;

  @override
  void paint(Canvas canvas, Size size) {
    final image = frame.value ?? still;
    if (image == null) return;
    canvas.drawImageRect(
      image,
      Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(_FilmPainter old) => old.still != still;
}
