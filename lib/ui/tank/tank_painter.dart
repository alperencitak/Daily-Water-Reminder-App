import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../bob/bob.dart';
import '../bob/speech.dart';
import '../widgets/shader_image.dart';
import '../shaders.dart';
import '../theme.dart';
import '../widgets/aurora.dart';
import 'water_sim.dart';

/// The colours of a tank: clear light water with dark writing by day, deep
/// water with white writing in the dark theme.
class TankLook {
  const TankLook._({
    required this.air,
    required this.shallow,
    required this.mid,
    required this.deep,
    required this.light,
    required this.shade,
    required this.ink,
    required this.soft,
    required this.bar,
    required this.track,
    required this.ground,
    required this.skin,
    required this.edge,
  });

  static TankLook of(BuildContext context) => context.isDark ? night : day;

  final AuroraLook air;

  /// The water from the surface down.
  final Color shallow;
  final Color mid;
  final Color deep;

  /// Strength of the light in the water, and how much the corners darken.
  final double light;
  final double shade;

  /// The writing, and the progress bar under it.
  final Color ink;
  final Color soft;
  final Color bar;
  final Color track;

  /// Calms the water behind the writing at the bottom.
  final Color ground;

  /// The surface seen from the side, and the edge of the glass.
  final Color skin;
  final Color edge;

  static const day = TankLook._(
    air: AuroraLook.air,
    shallow: Color(0xFF93D9FC),
    mid: Color(0xFF5DBFF7),
    deep: Color(0xFF35A3EC),
    light: 0.62,
    shade: 0.08,
    ink: Color(0xFF05263F),
    soft: Color(0xE605263F),
    bar: Color(0xFF0A6CB6),
    track: Color(0x240A4A7C),
    ground: Color(0xFF8AD3FA),
    skin: Color(0xF2FFFFFF),
    edge: Color(0x99FFFFFF),
  );

  static const night = TankLook._(
    air: AuroraLook.night,
    shallow: Color(0xFF1B7FC4),
    mid: Color(0xFF0E5590),
    deep: Color(0xFF08304F),
    light: 0.6,
    shade: 0.3,
    ink: Color(0xFFFFFFFF),
    soft: Color(0xE6FFFFFF),
    bar: Color(0xFFFFFFFF),
    track: Color(0x3DFFFFFF),
    ground: Color(0xFF08304F),
    skin: Color(0xB3BFE8FF),
    edge: Color(0x24FFFFFF),
  );
}

/// Everything written on the glass.
class TankHud {
  const TankHud({
    required this.scale,
    required this.number,
    required this.amount,
    required this.unit,
    required this.percent,
    required this.goal,
    required this.pace,
    required this.progress,
    required this.expected,
    required this.title,
    required this.note,
    this.line,
    this.lineRight = 0,
    this.lineAge = _shown,
    required this.behind,
  });

  final double scale;
  final String Function(num) number;
  final String amount;
  final String unit;
  final String percent;
  final String goal;
  final String pace;
  final double progress;

  /// Share of the goal that would be on schedule now.
  final double? expected;

  /// What is left to do.
  final String title;
  final String note;

  /// What Bob is saying, and since how many seconds: his bubble opens first.
  final String? line;
  final double Function() lineAge;

  /// Right edge of the bubble.
  final double lineRight;

  static double _shown() => 1;
  final bool behind;
}

/// The air and the water of one tank, kept between frames.
class TankScenery {
  /// The air is nothing but soft clouds.
  final air = ShaderImage(scale: 0.2, every: 0.12);
  final water = ShaderImage(scale: 1.1, every: 0.06);

  void dispose() {
    air.dispose();
    water.dispose();
  }
}

class TankPainter extends CustomPainter {
  TankPainter({
    required this.sim,
    required this.scenery,
    this.bob,
    this.bobSize = 0,
    required this.look,
    this.hud,
    this.framed = true,
  }) : super(repaint: sim);

  final WaterSim sim;
  final TankScenery scenery;
  final Bob? bob;

  /// Side of the square he is drawn in.
  final double bobSize;

  final TankLook look;

  /// Nothing is written on the glass without it.
  final TankHud? hud;

  /// Draws the edge of the glass.
  final bool framed;

  static ui.FragmentShader? _shader;
  static final _sky = Object();

  static const _pad = 24.0;

  /// Where the small line under the progress bar is written, from top to
  /// bottom, for text of this [scale].
  static (double, double) smallLine(double scale) {
    final top = 22 + 64 * scale + 16 + 7 + 12;
    return (top, top + 19 * scale);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    scenery.air.paint(canvas, rect, sim.time, (
      size,
      look,
    ), (size, _) => auroraShader(_sky, look.air, size, sim.time * 0.8 + 20));

    final water = Path()..moveTo(0, sim.surface(0));
    final skin = Path()..moveTo(0, sim.surface(0));
    for (var x = 5.0; x < size.width + 5; x += 5) {
      final y = sim.surface(x);
      water.lineTo(x, y);
      skin.lineTo(x, y);
    }
    water
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    _pour(canvas, size);

    canvas.save();
    canvas.clipPath(water);
    scenery.water.paint(canvas, rect, sim.time, (
      size,
      look,
      sim.restY.round(),
    ), _waterShader);
    for (final b in sim.bubbles) {
      canvas
        ..drawCircle(
          Offset(b.x, b.y),
          b.r,
          Paint()..color = Colors.white.withValues(alpha: 0.13),
        )
        ..drawCircle(
          Offset(b.x - b.r * 0.3, b.y - b.r * 0.35),
          b.r * 0.32,
          Paint()..color = Colors.white.withValues(alpha: 0.5),
        );
    }
    canvas.restore();
    // In a puddle his head is in the air.
    bob?.paint(
      canvas,
      bobSize,
      water: water,
      surface: sim.restY + 14,
      tint: look.mid,
      ink: look.ink,
    );
    canvas
      ..save()
      ..clipPath(water);
    if (hud != null) {
      // The writing in the corner needs calm ground.
      final reach = size.width * 0.8;
      canvas.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.radial(
            Offset.zero,
            reach,
            [
              look.ground.withValues(alpha: 0.85),
              look.ground.withValues(alpha: 0.6),
              look.ground.withValues(alpha: 0),
            ],
            const [0, 0.45, 1],
            TileMode.clamp,
            (Matrix4.translationValues(
              0,
              size.height,
              0,
            )..scaleByDouble(1, 140 / reach, 1, 1)).storage,
          ),
      );
    }
    canvas.restore();

    canvas.drawPath(
      skin,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = look.skin,
    );
    for (final d in sim.droplets) {
      canvas.drawCircle(
        Offset(d.x, d.y),
        d.r,
        Paint()..color = Color.lerp(look.shallow, Colors.white, 0.45)!,
      );
    }
    _writing(canvas, size);
    _status(canvas, size);

    if (!framed) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(0.75), const Radius.circular(31.5)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = look.edge,
    );
  }

  ui.Shader _waterShader(Size size, double scale) {
    final top = sim.restY * scale;
    final program = Shaders.water;
    if (program == null) {
      return ui.Gradient.linear(
        Offset(0, top),
        Offset(0, size.height),
        [look.shallow, look.mid, look.deep],
        const [0, 0.45, 1],
      );
    }
    final shader = _shader ??= program.fragmentShader();
    var i = 0;
    void f(double v) => shader.setFloat(i++, v);
    void rgb(Color c) {
      f(c.r);
      f(c.g);
      f(c.b);
    }

    f(size.width);
    f(size.height);
    f(sim.time);
    f(top);
    f(look.light);
    f(look.shade);
    rgb(look.shallow);
    rgb(look.mid);
    rgb(look.deep);
    return shader;
  }

  void _pour(Canvas canvas, Size size) {
    for (final p in sim.pours) {
      final y = sim.surface(p.x);
      final from = y * p.end;
      final to = (y + 6) * p.tip;
      if (to <= from) continue;
      final path = Path();
      const w = 6.0;
      for (var k = 0; k <= 12; k++) {
        final t = from + (to - from) * k / 12;
        final sway = sin(t * 0.05 + p.age * 16) * 1.3;
        final half = w * (1 - 0.32 * t / max(1, y));
        k == 0
            ? path.moveTo(p.x - half + sway, t)
            : path.lineTo(p.x - half + sway, t);
      }
      for (var k = 12; k >= 0; k--) {
        final t = from + (to - from) * k / 12;
        final sway = sin(t * 0.05 + p.age * 16) * 1.3;
        path.lineTo(p.x + w * (1 - 0.32 * t / max(1, y)) + sway, t);
      }
      canvas.drawPath(
        path..close(),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(p.x - w, 0),
            Offset(p.x + w, 0),
            [
              look.shallow.withValues(alpha: 0.85),
              Color.lerp(look.shallow, Colors.white, 0.6)!,
              look.shallow.withValues(alpha: 0.85),
            ],
            const [0, 0.4, 1],
          ),
      );
    }
  }

  static final _cache = <(String, TextStyle, double), TextPainter>{};

  static TextPainter _text(String text, TextStyle style, double maxWidth) {
    if (_cache.length > 90) {
      for (final p in _cache.values) {
        p.dispose();
      }
      _cache.clear();
    }
    return _cache.putIfAbsent(
      (text, style, maxWidth),
      () => TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
        maxLines: 2,
        ellipsis: '…',
      )..layout(maxWidth: maxWidth),
    );
  }

  void _writing(Canvas canvas, Size size) {
    final hud = this.hud;
    if (hud == null) return;
    final TankLook(:ink, :soft) = look;
    final s = hud.scale;
    final width = size.width - _pad * 2;

    final number = _text(
      sim.shownAmount == sim.targetAmount
          ? hud.amount
          : hud.number(sim.shownAmount),
      geist(64 * s, 600, color: ink, height: 1, tabular: true),
      width,
    );
    number.paint(canvas, const Offset(_pad - 3, 22));
    final base =
        22 + number.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    void onBaseline(TextPainter t, double x) => t.paint(
      canvas,
      Offset(
        x,
        base - t.computeDistanceToActualBaseline(TextBaseline.alphabetic),
      ),
    );
    onBaseline(
      _text(hud.unit, geist(21 * s, 500, color: soft), width),
      _pad + number.width + 4,
    );
    final percent = _text(
      hud.percent,
      geist(21 * s, 600, color: ink, tabular: true),
      width,
    );
    onBaseline(percent, size.width - _pad - percent.width);

    // Progress, with a notch where the day should be by now.
    final y = 22 + number.height + 16;
    const h = 7.0;
    RRect bar(double a, double b) => RRect.fromLTRBR(
      _pad + width * a,
      y,
      _pad + width * b,
      y + h,
      const Radius.circular(h / 2),
    );
    canvas.drawRRect(bar(0, 1), Paint()..color = look.track);
    if (hud.progress > 0) {
      canvas.drawRRect(
        bar(0, max(hud.progress, h / width)),
        Paint()..color = look.bar,
      );
    }
    final expected = hud.expected;
    if (expected != null && expected > 0.01) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(_pad + width * expected, y + h / 2),
            width: 2.5,
            height: h + 10,
          ),
          const Radius.circular(2),
        ),
        Paint()..color = ink,
      );
    }
    final small = geist(15 * s, 500, color: soft);
    final pace = _text(hud.pace, small, width * 0.55);
    pace.paint(canvas, Offset(size.width - _pad - pace.width, y + h + 12));
    _text(hud.goal, small, width * 0.5).paint(canvas, Offset(_pad, y + h + 12));
  }

  /// What is left, and what Bob has to say.
  void _status(Canvas canvas, Size size) {
    final hud = this.hud;
    if (hud == null) return;
    final s = hud.scale;
    final width = size.width - _pad * 2;
    final note = _text(hud.note, geist(15 * s, 400, color: look.soft), width);
    final top = size.height - 22 - note.height;
    note.paint(canvas, Offset(_pad, top));
    final title = _text(hud.title, geist(17 * s, 600, color: look.ink), width);
    title.paint(canvas, Offset(_pad, top - 3 - title.height));
    if (hud.behind) {
      canvas.drawCircle(
        Offset(_pad + title.width + 12, top - 3 - title.height / 2 + 1),
        4,
        Paint()..color = const Color(0xFFF08A1D),
      );
    }
    if ((hud.line, bob) case (final line?, final bob?)) {
      paintSpeech(
        canvas,
        line,
        mouth: bob.position + Offset(0, bobSize * 0.05),
        left: 14,
        right: hud.lineRight,
        top: smallLine(s).$2 + 8,
        bottom: top - title.height - 12,
        scale: s,
        grown: Curves.easeOutBack.transform(
          (hud.lineAge() / 0.32).clamp(0.0, 1.0),
        ),
      );
    }
  }

  @override
  bool shouldRepaint(TankPainter old) => true;
}
