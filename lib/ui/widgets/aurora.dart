import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../icons.dart';
import '../shaders.dart';
import '../theme.dart';
import 'shader_image.dart';

/// The colours of an [Aurora]: the ground and three ribbons of light.
class AuroraLook {
  const AuroraLook._(this.ground, this.first, this.second, this.third);

  final Color ground;
  final Color first;
  final Color second;
  final Color third;

  /// Under white writing, in the light and the dark theme.
  static const day = AuroraLook._(
    Color(0xFF0B62AA),
    Color(0xFF1784D6),
    Color(0xFF3FAEF2),
    Color(0xFF8FDCFF),
  );
  static const night = AuroraLook._(
    Color(0xFF0A2238),
    Color(0xFF0F5088),
    Color(0xFF1B86C6),
    Color(0xFF49B9EE),
  );

  /// The air above light water, under dark writing.
  static const air = AuroraLook._(
    Color(0xFFDDF1FD),
    Color(0xFFFFFFFF),
    Color(0xFFC3E8FC),
    Color(0xFFEFFBFF),
  );
}

/// Slow ribbons of light in blue water, under white writing in either theme: AI
/// content, Plus and the one thing on a page that matters most.
class Aurora extends StatefulWidget {
  const Aurora({
    super.key,
    required this.child,
    this.radius = 28,
    this.working = false,
    this.deep = false,
    this.padding = const EdgeInsets.all(22),
  });

  final Widget child;
  final double radius;

  /// Livelier while the AI is busy.
  final bool working;

  /// Dark in the light theme as well.
  final bool deep;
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
    if (dt < 1 / 14) return;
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
            child: CustomPaint(
              painter: _AuroraPainter(
                _clock,
                widget.deep || context.isDark
                    ? AuroraLook.night
                    : AuroraLook.day,
              ),
            ),
          ),
        ),
        Padding(padding: widget.padding, child: widget.child),
      ],
    ),
  );
}

class _AuroraClock extends ChangeNotifier {
  final picture = ShaderImage(scale: 0.2, every: 0);
  double time = 20;
  double energy = 0;

  void step(double dt, bool working) {
    time += dt;
    energy += ((working ? 1 : 0) - energy) * (dt * 2.4).clamp(0, 1);
    notifyListeners();
  }

  @override
  void dispose() {
    picture.dispose();
    super.dispose();
  }
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter(this.clock, this.look) : super(repaint: clock);

  final _AuroraClock clock;
  final AuroraLook look;

  @override
  void paint(Canvas canvas, Size size) => clock.picture.paint(
    canvas,
    Offset.zero & size,
    clock.time,
    (size, look),
    (size, _) => auroraShader(clock, look, size, clock.time, clock.energy),
  );

  @override
  bool shouldRepaint(_AuroraPainter old) =>
      old.clock != clock || old.look != look;
}

final _shaders = Expando<ui.FragmentShader>();

/// The ribbons of [look] at [time], for a surface of [size]. Every surface needs a
/// shader of its own, which is kept under [owner].
ui.Shader auroraShader(
  Object owner,
  AuroraLook look,
  Size size,
  double time, [
  double energy = 0,
]) {
  final program = Shaders.aurora;
  if (program == null) {
    return ui.Gradient.linear(
      Offset(size.width, 0),
      Offset(0, size.height),
      [look.second, look.first, look.ground],
      const [0, 0.35, 1],
    );
  }
  final shader = (_shaders[owner] ??= program.fragmentShader())
    ..setFloat(0, size.width)
    ..setFloat(1, size.height)
    ..setFloat(2, time)
    ..setFloat(3, energy);
  var i = 4;
  for (final c in [look.ground, look.first, look.second, look.third]) {
    shader
      ..setFloat(i++, c.r)
      ..setFloat(i++, c.g)
      ..setFloat(i++, c.b);
  }
  return shader;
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
