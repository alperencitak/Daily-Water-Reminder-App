import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../icons.dart';
import '../shaders.dart';
import '../theme.dart';

/// A piece of the night sky, dark in either theme: AI content, Plus and the
/// one thing on a page that matters most.
class Aurora extends StatefulWidget {
  const Aurora({
    super.key,
    required this.child,
    this.radius = 28,
    this.working = false,
    this.padding = const EdgeInsets.all(22),
  });

  final Widget child;
  final double radius;

  /// Livelier while the AI is busy.
  final bool working;
  final EdgeInsetsGeometry padding;

  @override
  State<Aurora> createState() => _AuroraState();
}

class _AuroraState extends State<Aurora> with SingleTickerProviderStateMixin {
  final _clock = _AuroraClock();
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;

  void _tick(Duration elapsed) {
    // Slow ribbons don't need every frame.
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    if (dt < 1 / 32) return;
    _last = elapsed;
    _clock.step(dt.clamp(0, 0.1), widget.working);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _ticker.stop();
    } else if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(widget.radius),
    child: Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(painter: _AuroraPainter(_clock)),
          ),
        ),
        Padding(padding: widget.padding, child: widget.child),
      ],
    ),
  );
}

class _AuroraClock extends ChangeNotifier {
  double time = 20;
  double energy = 0;

  void step(double dt, bool working) {
    time += dt;
    energy += ((working ? 1 : 0) - energy) * (dt * 2.4).clamp(0, 1);
    notifyListeners();
  }
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter(this.clock) : super(repaint: clock);

  final _AuroraClock clock;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Offset.zero & size,
    Paint()..shader = auroraShader(clock, size, clock.time, clock.energy),
  );

  @override
  bool shouldRepaint(_AuroraPainter old) => old.clock != clock;
}

final _shaders = Expando<ui.FragmentShader>();

/// The night sky at [time], for a surface of [size]. Every surface needs a
/// shader of its own, which is kept under [owner].
ui.Shader auroraShader(
  Object owner,
  Size size,
  double time, [
  double energy = 0,
]) {
  final program = Shaders.aurora;
  if (program == null) {
    return ui.Gradient.linear(
      Offset(size.width, 0),
      Offset(0, size.height),
      const [Color(0xFF3A4FE0), Color(0xFF172150), NightSky.night],
      const [0, 0.45, 1],
    );
  }
  return (_shaders[owner] ??= program.fragmentShader())
    ..setFloat(0, size.width)
    ..setFloat(1, size.height)
    ..setFloat(2, time)
    ..setFloat(3, energy);
}

/// "Yapay zekâ" with its spark, for use on an [Aurora].
class AiTag extends StatelessWidget {
  const AiTag({super.key, this.label, this.onPhone = false});

  /// Replaces the default text.
  final String? label;

  /// For what was worked out on the phone, without AI.
  final bool onPhone;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(9, 5, 11, 5),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          onPhone ? AppIcons.smartphone : AppIcons.sparkles,
          size: 14,
          color: Colors.white,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label ??
                (onPhone
                    ? AppLocalizations.of(context).byPhone
                    : AppLocalizations.of(context).aiLabel),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: geist(13, 600, color: Colors.white),
          ),
        ),
      ],
    ),
  );
}

/// Colours for text on an [Aurora].
const onAurora = Colors.white;
const onAuroraSoft = Color(0xD1FFFFFF);
