import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../content/bilingual.dart';

/// Colours of one fish. Fins run from [finRoot] at the body to [finTip].
class FishPalette {
  const FishPalette({
    required this.back,
    required this.flank,
    required this.belly,
    required this.rim,
    required this.cheek,
    required this.finRoot,
    required this.finMid,
    required this.finTip,
  });

  final Color back;
  final Color flank;
  final Color belly;

  /// Light of the water, caught by the underside and the edges.
  final Color rim;
  final Color cheek;
  final Color finRoot;
  final Color finMid;
  final Color finTip;
}

/// How the fish is held right now. Everything is in units of its body length,
/// with the nose pointing to +x and y pointing down.
class FishPose {
  const FishPose({
    required this.time,
    this.speed = 0,
    this.climb = 0,
    this.energy = 1,
  });

  final double time;

  /// Forward speed, 0 (hovering) to about 1.
  final double speed;

  /// Vertical speed, negative going up.
  final double climb;

  /// 1 on a good day, towards 0 when it has been waiting for water: fins sink
  /// and slow down, the eyes get sleepy.
  final double energy;
}

/// Bob: a small round fish with veil fins. The body is a shaded mesh that bends
/// with the swimming; each fin is a sheet that trails behind the movement.
class FishPainter {
  FishPainter(this.palette);

  final FishPalette palette;

  static const _columns = 46;
  static const _rows = 18;

  void paint(Canvas canvas, FishPose pose) {
    _glow(canvas);
    _tail(canvas, pose);
    _dorsal(canvas, pose);
    _anal(canvas, pose);
    _pelvic(canvas, pose, far: true);
    _body(canvas, pose);
    _pelvic(canvas, pose, far: false);
    _pectoral(canvas, pose);
    _face(canvas, pose);
  }

  /// A breath of light around it, so it stands out in deep water.
  void _glow(Canvas canvas) => canvas.drawCircle(
    Offset.zero,
    0.95,
    Paint()
      ..shader = ui.Gradient.radial(
        Offset.zero,
        0.95,
        [
          palette.finMid.withValues(alpha: 0.26),
          palette.finMid.withValues(alpha: 0.07),
          palette.finMid.withValues(alpha: 0),
        ],
        const [0, 0.55, 1],
      ),
  );

  // The body runs from the nose (s = 0, x = +0.5) to the tail root (s = 1).

  double _sway(double s, FishPose p) =>
      sin(p.time * (2.4 + p.speed * 5) - s * 3.0) *
      (0.010 + 0.022 * p.speed) *
      s *
      s;

  Offset _spine(double s, FishPose p) => Offset(0.5 - s, _sway(s, p));

  static double _upper(double s) => _profile(s, const [
    0.0,
    0.186,
    0.246,
    0.277,
    0.286,
    0.275,
    0.245,
    0.201,
    0.150,
    0.103,
    0.070, //
  ]);
  static double _lower(double s) => _profile(s, const [
    0.0,
    0.172,
    0.240,
    0.279,
    0.294,
    0.286,
    0.254,
    0.206,
    0.150,
    0.100,
    0.068, //
  ]);

  static double _profile(double s, List<double> k) {
    // The nose is round, so the first stretch follows a square root.
    if (s < 0.1) return k[1] * sqrt(s / 0.1);
    final p = s.clamp(0.0, 1.0) * (k.length - 1);
    final i = min(p.floor(), k.length - 2);
    final f = p - i;
    double at(int j) => k[j.clamp(0, k.length - 1)];
    // Catmull-Rom keeps the outline smooth.
    final a = at(i - 1), b = at(i), c = at(i + 1), d = at(i + 2);
    return b +
        0.5 *
            f *
            (c -
                a +
                f * (2 * a - 5 * b + 4 * c - d + f * (3 * (b - c) + d - a)));
  }

  static double _smooth(double a, double b, double v) {
    final t = ((v - a) / (b - a)).clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  void _body(Canvas canvas, FishPose p) {
    final points = Float32List((_columns + 1) * (_rows + 1) * 2);
    final colors = Int32List((_columns + 1) * (_rows + 1));
    var n = 0;
    for (var i = 0; i <= _columns; i++) {
      // Closer together at the nose, where the outline turns quickly.
      final s = pow(i / _columns, 1.35).toDouble();
      final c = _spine(s, p);
      for (var j = 0; j <= _rows; j++) {
        final q = j / _rows * 2 - 1; // -1 back, 1 belly
        points[n * 2] = c.dx;
        points[n * 2 + 1] = c.dy + (q < 0 ? q * _upper(s) : q * _lower(s));

        // Back, flank and belly melt into each other.
        var color = q < -0.1
            ? Color.lerp(palette.back, palette.flank, _smooth(-1.0, -0.1, q))!
            : Color.lerp(palette.flank, palette.belly, _smooth(-0.1, 0.8, q))!;
        // The face is a little lighter.
        color = Color.lerp(
          color,
          palette.belly,
          0.34 * (1 - _smooth(0.02, 0.42, s)) * _smooth(-0.9, 0.3, q),
        )!;
        // Soft light from above.
        final lit =
            exp(-pow((q + 0.56) / 0.24, 2)) *
            _smooth(0.02, 0.16, s) *
            (1 - _smooth(0.35, 0.85, s));
        color = Color.lerp(color, Colors.white, 0.42 * lit.toDouble())!;
        // The water shines back from below.
        color = Color.lerp(
          color,
          palette.rim,
          0.55 * _smooth(0.72, 1.0, q) + 0.22 * _smooth(0.86, 1.0, -q),
        )!;
        // Towards the tail the body takes the colour of the fins and
        // dissolves into them, so there is no seam.
        color = Color.lerp(color, palette.finRoot, 0.85 * _smooth(0.55, 1, s))!;
        final solid = 1 - _smooth(0.86, 1, s);
        colors[n++] = color.withValues(alpha: solid).toARGB32();
      }
    }
    canvas.drawVertices(
      _grid(points, colors, _columns, _rows),
      BlendMode.dst,
      Paint()..isAntiAlias = true,
    );
    _outline(canvas, p);
    _shimmer(canvas, p);
  }

  /// Meshes have hard edges; a thin line of the same colour smooths them. It
  /// fades out where the body turns into the tail.
  void _outline(Canvas canvas, FishPose p) {
    const steps = 40;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.008
      ..strokeCap = StrokeCap.round;
    void side(double Function(double) half, double sign, Color color) {
      Offset at(int i) {
        final s = pow(i / steps, 1.6).toDouble() * 0.84;
        final c = _spine(s, p);
        return Offset(c.dx, c.dy + sign * half(s));
      }

      for (var i = 0; i < steps; i++) {
        final v = i / steps;
        final tail = _smooth(0.55, 0.85, v);
        canvas.drawLine(
          at(i),
          at(i + 1),
          line
            ..color = Color.lerp(
              color,
              palette.finRoot,
              tail,
            )!.withValues(alpha: 1 - _smooth(0.8, 1, v)),
        );
      }
    }

    side(_upper, -1, Color.lerp(palette.back, palette.rim, 0.22)!);
    side(_lower, 1, Color.lerp(palette.belly, palette.rim, 0.55)!);
  }

  /// A few scales that catch the light in turn.
  void _shimmer(Canvas canvas, FishPose p) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.007
      ..strokeCap = StrokeCap.round;
    for (var row = 0; row < 4; row++) {
      for (var i = 0; i < 5; i++) {
        final s = 0.50 + (i + (row.isOdd ? 0.5 : 0)) * 0.066;
        final q = -0.42 + row * 0.26;
        final c = _spine(s, p);
        final h = q < 0 ? _upper(s) : _lower(s);
        final glint = 0.5 + 0.5 * sin(p.time * 0.8 + s * 8 + row * 1.1);
        paint.color = Colors.white.withValues(
          alpha: (0.10 + 0.26 * glint) * (1 - _smooth(0.6, 0.86, s)),
        );
        canvas.drawArc(
          Rect.fromCircle(center: Offset(c.dx, c.dy + q * h), radius: 0.026),
          pi * 0.64,
          pi * 0.72,
          false,
          paint,
        );
      }
    }
  }

  void _face(Canvas canvas, FishPose p) {
    // Cheek.
    final k = _spine(0.285, p).translate(0, 0.108);
    canvas.drawCircle(
      k,
      0.066,
      Paint()
        ..shader = ui.Gradient.radial(k, 0.066, [
          palette.cheek.withValues(alpha: 0.62),
          palette.cheek.withValues(alpha: 0),
        ]),
    );

    // Mouth.
    final m = _spine(0.0, p);
    canvas.drawPath(
      Path()
        ..moveTo(m.dx - 0.026, m.dy + 0.060)
        ..quadraticBezierTo(
          m.dx - 0.056,
          m.dy + 0.100,
          m.dx - 0.100,
          m.dy + 0.074,
        ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.0125
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xB33A1238),
    );

    // Eye. It blinks now and then, and gets heavy when there is little energy.
    final e = _spine(0.215, p).translate(0, -0.026);
    const r = 0.082;
    final cycle = (p.time + 1.3) % 4.6;
    final blink = cycle < 0.18 ? sin(cycle / 0.18 * pi) : 0.0;
    final open = (1 - blink) * (0.72 + 0.28 * _smooth(0.15, 0.6, p.energy));
    canvas
      ..save()
      ..translate(e.dx, e.dy)
      ..scale(1, max(0.08, open));
    canvas
      ..drawCircle(
        Offset.zero,
        r + 0.012,
        Paint()..color = Color.lerp(palette.belly, Colors.white, 0.5)!,
      )
      ..drawCircle(
        Offset.zero,
        r,
        Paint()
          ..shader = ui.Gradient.radial(
            const Offset(0.006, 0.040),
            r * 1.5,
            const [Color(0xFF6D55D8), Color(0xFF231A55), Color(0xFF0C0922)],
            const [0, 0.55, 1],
          ),
      )
      ..drawCircle(
        const Offset(0.026, -0.029),
        0.0255,
        Paint()..color = Colors.white,
      )
      ..drawCircle(
        const Offset(-0.025, 0.031),
        0.0120,
        Paint()..color = const Color(0xD9FFFFFF),
      )
      ..restore();
  }

  // Fins -------------------------------------------------------------------

  void _tail(Canvas canvas, FishPose p) {
    final root = _spine(1, p);
    _fan(
      canvas,
      p,
      rays: 44,
      base: (u) => Offset(
        root.dx + 0.07 + 0.08 * sin(u * pi),
        root.dy + ui.lerpDouble(-0.060, 0.060, u)!,
      ),
      angle: (u) => pi + ui.lerpDouble(1.06, -1.10, u)!,
      // Two round lobes, like a butterfly.
      length: (u) {
        final w = (2 * u - 1).abs();
        return 0.34 + 0.42 * sin(pi * pow(w, 0.95) * 0.93);
      },
      sag: 0.26,
      phase: 0,
    );
  }

  void _dorsal(Canvas canvas, FishPose p) => _fan(
    canvas,
    p,
    rays: 18,
    base: (u) {
      final s = 0.36 + 0.40 * u;
      final c = _spine(s, p);
      return Offset(c.dx, c.dy - _upper(s) * 0.90);
    },
    angle: (u) => pi + ui.lerpDouble(1.22, 0.62, u)!,
    length: (u) => 0.09 + 0.20 * sin(pi * (0.14 + 0.80 * u)),
    sag: 0.05,
    phase: 1.7,
    flutter: 0.75,
  );

  void _anal(Canvas canvas, FishPose p) => _fan(
    canvas,
    p,
    rays: 14,
    base: (u) {
      final s = 0.58 + 0.28 * u;
      final c = _spine(s, p);
      return Offset(c.dx, c.dy + _lower(s) * 0.88);
    },
    angle: (u) => pi - ui.lerpDouble(1.10, 0.66, u)!,
    length: (u) => 0.07 + 0.17 * sin(pi * (0.16 + 0.76 * u)),
    sag: 0.04,
    phase: 3.1,
    flutter: 0.75,
  );

  void _pelvic(Canvas canvas, FishPose p, {required bool far}) => _fan(
    canvas,
    p,
    rays: 8,
    base: (u) {
      final s = 0.40 + 0.06 * u + (far ? 0.035 : 0);
      final c = _spine(s, p);
      return Offset(c.dx, c.dy + _lower(s) * 0.93);
    },
    angle: (u) => pi - 1.12 + (far ? 0.14 : 0) + 0.42 * u,
    length: (u) => 0.10 + 0.10 * sin(pi * (0.25 + 0.6 * u)),
    sag: 0.05,
    phase: far ? 0.6 : 4.4,
    opacity: far ? 0.5 : 0.95,
    flutter: 0.7,
    onBody: !far,
  );

  void _pectoral(Canvas canvas, FishPose p) {
    final c = _spine(0.44, p);
    // It hovers by rowing with these.
    final beat = sin(p.time * (4.6 + 4 * p.speed)) * 0.42;
    _fan(
      canvas,
      p,
      rays: 12,
      base: (u) => Offset(c.dx, c.dy + 0.062 + 0.050 * u),
      angle: (u) => pi + 0.22 - 0.95 * u + beat * (0.5 + 0.3 * u),
      length: (u) => 0.13 + 0.10 * sin(pi * (0.1 + 0.8 * u)),
      sag: 0,
      phase: 2,
      opacity: 0.95,
      flutter: 0.25,
      onBody: true,
    );
  }

  /// A sheet of rays from [base] in direction [angle].
  void _fan(
    Canvas canvas,
    FishPose p, {
    required int rays,
    required Offset Function(double u) base,
    required double Function(double u) angle,
    required double Function(double u) length,
    required double sag,
    required double phase,
    double opacity = 1,
    double flutter = 1,
    bool onBody = false,
  }) {
    const steps = 12;
    final points = Float32List((rays + 1) * (steps + 1) * 2);
    final colors = Int32List((rays + 1) * (steps + 1));
    final pace = 0.75 + 0.9 * p.speed;
    final lively = 0.5 + 0.5 * p.energy;
    var n = 0;
    for (var i = 0; i <= rays; i++) {
      final u = i / rays;
      final len = length(u) * (0.92 + 0.08 * p.energy);
      final direction = angle(u);
      var at = base(u);
      // Sheets thin out towards both sides.
      final side = _smooth(0, 0.16, min(u, 1 - u));
      for (var k = 0; k <= steps; k++) {
        final v = k / steps;
        // Two slow waves travel out along the fin.
        final wave =
            sin(p.time * 1.9 * pace - v * 2.6 + u * 2.2 + phase) * 0.22 +
            sin(p.time * 1.2 * pace - v * 3.6 + u * 5.2 + phase * 2) * 0.10;
        // Water resistance: fins stream back when swimming, sink when tired.
        var a = direction + wave * v * flutter * lively;
        a = _towards(a, pi, 0.40 * p.speed * v);
        a = _towards(
          a,
          pi / 2,
          sag * v * v + (1 - p.energy) * 0.5 * v * flutter - p.climb * 0.3 * v,
        );
        if (k > 0) at += Offset(cos(a), sin(a)) * (len / steps);
        points[n * 2] = at.dx;
        points[n * 2 + 1] = at.dy;

        var color = v < 0.45
            ? Color.lerp(palette.finRoot, palette.finMid, _smooth(0, 0.45, v))!
            : Color.lerp(palette.finMid, palette.finTip, _smooth(0.45, 1, v))!;
        // Broad, soft folds.
        final fold = sin(u * 15 + p.time * 0.7 * pace - v * 2.2 + phase);
        color = fold > 0
            ? Color.lerp(color, Colors.white, 0.20 * fold * v)!
            : Color.lerp(color, palette.finRoot, -0.34 * fold * v)!;
        final alpha = (0.96 - 0.52 * pow(v, 1.6)) * (0.66 + 0.34 * side);
        // Fins that grow out of the flank have no visible beginning.
        final begin = onBody ? _smooth(0, 0.35, v) : 1;
        colors[n++] = color
            .withValues(alpha: alpha * opacity * begin)
            .toARGB32();
      }
    }
    canvas.drawVertices(
      _grid(points, colors, rays, steps),
      BlendMode.dst,
      Paint()..isAntiAlias = true,
    );

    Offset at(int i, int k) {
      final m = (i * (steps + 1) + k) * 2;
      return Offset(points[m], points[m + 1]);
    }

    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // Fine rays, only hinted at.
    for (var i = 2; i < rays; i += 3) {
      final path = Path()..moveTo(at(i, 1).dx, at(i, 1).dy);
      for (var k = 2; k < steps; k++) {
        path.lineTo(at(i, k).dx, at(i, k).dy);
      }
      canvas.drawPath(
        path,
        line
          ..strokeWidth = 0.0042
          ..color = palette.finTip.withValues(alpha: 0.26 * opacity),
      );
    }
    // A bright hem.
    final hem = Path()..moveTo(at(0, steps - 3).dx, at(0, steps - 3).dy);
    for (var k = steps - 2; k <= steps; k++) {
      hem.lineTo(at(0, k).dx, at(0, k).dy);
    }
    for (var i = 1; i <= rays; i++) {
      hem.lineTo(at(i, steps).dx, at(i, steps).dy);
    }
    for (var k = steps - 1; k >= steps - 3; k--) {
      hem.lineTo(at(rays, k).dx, at(rays, k).dy);
    }
    canvas.drawPath(
      hem,
      line
        ..strokeWidth = 0.0075
        ..color = Color.lerp(
          palette.finTip,
          Colors.white,
          0.35,
        )!.withValues(alpha: 0.55 * opacity),
    );
  }

  static double _towards(double a, double b, double t) {
    var d = (b - a) % (2 * pi);
    if (d > pi) d -= 2 * pi;
    return a + d * t.clamp(-1.0, 1.0);
  }

  static ui.Vertices _grid(
    Float32List points,
    Int32List colors,
    int columns,
    int rows,
  ) {
    final indices = Uint16List(columns * rows * 6);
    var n = 0;
    for (var i = 0; i < columns; i++) {
      for (var j = 0; j < rows; j++) {
        final a = i * (rows + 1) + j;
        final b = a + rows + 1;
        indices[n++] = a;
        indices[n++] = b;
        indices[n++] = a + 1;
        indices[n++] = b;
        indices[n++] = b + 1;
        indices[n++] = a + 1;
      }
    }
    return ui.Vertices.raw(
      ui.VertexMode.triangles,
      points,
      colors: colors,
      indices: indices,
    );
  }
}

/// One look of the fish. The id is written to the settings.
class FishStyle {
  const FishStyle(this.id, this.name, this.palette, {this.plus = false});

  final String id;
  final Bi name;
  final FishPalette palette;

  /// Part of the subscription.
  final bool plus;

  static FishStyle of(String id) =>
      fishStyles.firstWhere((s) => s.id == id, orElse: () => fishStyles.first);
}

const coralFish = FishPalette(
  back: Color(0xFFEE4F7F),
  flank: Color(0xFFFF8A72),
  belly: Color(0xFFFFE6D2),
  rim: Color(0xFFD9A8FF),
  cheek: Color(0xFFFF5C7C),
  finRoot: Color(0xFFF2608C),
  finMid: Color(0xFFC57BFF),
  finTip: Color(0xFFE9D3FF),
);

const fishStyles = [
  FishStyle('ember', Bi('Coral', 'Mercan'), coralFish),
  FishStyle(
    'aurora',
    Bi('Aurora', 'Aurora'),
    FishPalette(
      back: Color(0xFF3B45E8),
      flank: Color(0xFF7C6BFF),
      belly: Color(0xFFD7F4FF),
      rim: Color(0xFF7CF0E6),
      cheek: Color(0xFFFF8FC6),
      finRoot: Color(0xFF5A54F0),
      finMid: Color(0xFF3CC4F2),
      finTip: Color(0xFFC9FFEE),
    ),
    plus: true,
  ),
  FishStyle(
    'pearl',
    Bi('Pearl', 'İnci'),
    FishPalette(
      back: Color(0xFFB9BEE6),
      flank: Color(0xFFECE9FA),
      belly: Color(0xFFFFFFFF),
      rim: Color(0xFFFFD6E8),
      cheek: Color(0xFFFF9DB8),
      finRoot: Color(0xFFD3D2F2),
      finMid: Color(0xFFF7DDF0),
      finTip: Color(0xFFFFFFFF),
    ),
    plus: true,
  ),
  FishStyle(
    'gold',
    Bi('Honey', 'Bal'),
    FishPalette(
      back: Color(0xFFF08A24),
      flank: Color(0xFFFFBE4D),
      belly: Color(0xFFFFF4D2),
      rim: Color(0xFFFFE08A),
      cheek: Color(0xFFFF7E5C),
      finRoot: Color(0xFFF79A35),
      finMid: Color(0xFFFFD271),
      finTip: Color(0xFFFFF6DA),
    ),
    plus: true,
  ),
  FishStyle(
    'orchid',
    Bi('Orchid', 'Orkide'),
    FishPalette(
      back: Color(0xFF9A3BE0),
      flank: Color(0xFFCB7DF7),
      belly: Color(0xFFFBE3FF),
      rim: Color(0xFFFFB5E0),
      cheek: Color(0xFFFF6FB5),
      finRoot: Color(0xFFA94EE8),
      finMid: Color(0xFFFF8FD0),
      finTip: Color(0xFFFFE0F2),
    ),
    plus: true,
  ),
  FishStyle(
    'jade',
    Bi('Mint', 'Nane'),
    FishPalette(
      back: Color(0xFF12A594),
      flank: Color(0xFF5FE0B8),
      belly: Color(0xFFEFFFE9),
      rim: Color(0xFFB8FFF0),
      cheek: Color(0xFFFF9C8F),
      finRoot: Color(0xFF26B79E),
      finMid: Color(0xFF7DEBCB),
      finTip: Color(0xFFE6FFF1),
    ),
    plus: true,
  ),
];
