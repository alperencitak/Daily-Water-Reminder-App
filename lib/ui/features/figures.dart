import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../content/bilingual.dart';

/// Draws a moving picture into a square of [size], [t] seconds after the start.
typedef FigurePaint = void Function(
  Canvas canvas,
  double size,
  double t,
  Color color,
);

/// One part of a guided break.
class GuideStep {
  const GuideStep(this.title, this.hint, this.seconds, this.paint);

  final Bi title;
  final Bi hint;
  final int seconds;
  final FigurePaint paint;
}

/// Two minutes that need no equipment, no floor and no change of clothes.
final stretchSteps = [
  GuideStep(
    const Bi('Neck, side to side', 'Boynunu yanlara eğ'),
    const Bi(
      'Slowly, ear towards the shoulder.',
      'Yavaşça, kulağını omzuna yaklaştır.',
    ),
    20,
    (c, s, t, color) => _Body.neck(t).paint(c, s, color),
  ),
  GuideStep(
    const Bi('Roll your shoulders', 'Omuzlarını çevir'),
    const Bi('Large circles, backwards.', 'Geriye doğru geniş daireler çiz.'),
    20,
    (c, s, t, color) => _Body.shoulders(t).paint(c, s, color),
  ),
  GuideStep(
    const Bi('Reach for the ceiling', 'Tavana uzan'),
    const Bi(
      'One arm at a time, long sides.',
      'Bir sağ, bir sol kolunla uzan.',
    ),
    20,
    (c, s, t, color) => _Body.reach(t).paint(c, s, color),
  ),
  GuideStep(
    const Bi('Bend to the side', 'Yana eğil'),
    const Bi(
      'Keep breathing, both feet down.',
      'Nefesini tutma, ayakların yerde kalsın.',
    ),
    20,
    (c, s, t, color) => _Body.bend(t).paint(c, s, color),
  ),
  GuideStep(
    const Bi('Up on your toes', 'Parmak ucuna yüksel'),
    const Bi('Up quickly, down slowly.', 'Hızlı yüksel, yavaş in.'),
    20,
    (c, s, t, color) => _Body.toes(t).paint(c, s, color),
  ),
  GuideStep(
    const Bi('A few squats', 'Birkaç kez çömel'),
    const Bi(
      'Only as deep as it feels good.',
      'Sadece rahat ettiğin kadar in.',
    ),
    20,
    (c, s, t, color) => _Body.squat(t).paint(c, s, color),
  ),
];

final eyeSteps = [
  const GuideStep(
    Bi('Look into the distance', 'Uzağa bak'),
    Bi('Something about 6 metres away.', 'Yaklaşık 6 metre ötedeki bir şeye.'),
    20,
    _eyeFar,
  ),
  const GuideStep(
    Bi('Blink slowly', 'Yavaşça göz kırp'),
    Bi('It spreads the tears evenly.', 'Gözyaşını gözüne eşit dağıtır.'),
    10,
    _eyeBlink,
  ),
];

/// Joints of a standing person seen from the front. The hip is the origin, the
/// body about one unit tall, y points down.
class _Body {
  _Body({
    this.hip = Offset.zero,
    this.lean = 0,
    this.headTilt = 0,
    this.lift = 0,
    List<Offset>? shoulders,
    List<Offset>? elbows,
    List<Offset>? hands,
    List<Offset>? knees,
    List<Offset>? feet,
  }) : shoulders = shoulders ?? _pair(0.105, -0.285),
       elbows = elbows ?? _pair(0.155, -0.14),
       hands = hands ?? _pair(0.165, 0.01),
       knees = knees ?? _pair(0.062, 0.235),
       feet = feet ?? _pair(0.066, 0.46);

  static List<Offset> _pair(double x, double y) => [
    Offset(-x, y),
    Offset(x, y),
  ];

  final Offset hip;

  /// Rotation of everything above the hip.
  final double lean;
  final double headTilt;

  /// Heels off the ground.
  final double lift;
  final List<Offset> shoulders;
  final List<Offset> elbows;
  final List<Offset> hands;
  final List<Offset> knees;
  final List<Offset> feet;

  /// A wave that rests a little at both ends.
  static double _hold(double t, double period) {
    final s = sin(t * 2 * pi / period);
    return s.sign * pow(s.abs(), 0.55);
  }

  /// 0 to 1 and back, resting at both ends.
  static double _rise(double t, double period) =>
      Curves.easeInOutCubic.transform((1 - cos(t * 2 * pi / period)) / 2);

  factory _Body.neck(double t) => _Body(headTilt: 0.5 * _hold(t, 5));

  factory _Body.shoulders(double t) {
    final a = t * 2 * pi / 2.6;
    final dy = 0.028 * sin(a);
    final dx = 0.016 * cos(a);
    return _Body(
      shoulders: [
        Offset(-0.105 - dx, -0.285 - dy),
        Offset(0.105 + dx, -0.285 - dy),
      ],
      elbows: [Offset(-0.158 - dx, -0.14 - dy), Offset(0.158 + dx, -0.14 - dy)],
      hands: [Offset(-0.165, 0.01 - dy * 0.8), Offset(0.165, 0.01 - dy * 0.8)],
    );
  }

  factory _Body.reach(double t) {
    final s = _hold(t, 4);
    double up(int side) => (side * s + 1) / 2;
    Offset arm(int side, double x, double low, double high) =>
        Offset(side * x, low + (high - low) * up(side));
    return _Body(
      lean: 0.05 * s,
      shoulders: [arm(-1, 0.1, -0.285, -0.315), arm(1, 0.1, -0.285, -0.315)],
      elbows: [arm(-1, 0.125, -0.41, -0.475), arm(1, 0.125, -0.41, -0.475)],
      hands: [arm(-1, 0.085, -0.53, -0.655), arm(1, 0.085, -0.53, -0.655)],
    );
  }

  factory _Body.bend(double t) {
    final s = _hold(t, 6);
    // The arm on the outside goes over the head, the other one rests on the
    // hip.
    Offset mix(Offset a, Offset b, double k) => Offset.lerp(a, b, k)!;
    double over(int side) => ((-side * s + 1) / 2).clamp(0.0, 1.0);
    List<Offset> arm(int side) {
      final k = Curves.easeInOut.transform(over(side));
      return [
        mix(Offset(side * 0.2, -0.13), Offset(side * 0.14, -0.44), k),
        mix(Offset(side * 0.085, -0.02), Offset(-side * 0.02, -0.55), k),
      ];
    }

    final left = arm(-1);
    final right = arm(1);
    return _Body(
      lean: 0.36 * s,
      elbows: [left[0], right[0]],
      hands: [left[1], right[1]],
      feet: _pair(0.1, 0.46),
      knees: _pair(0.08, 0.235),
    );
  }

  factory _Body.toes(double t) {
    final k = _rise(t, 2.6);
    return _Body(hip: Offset(0, -0.05 * k), lift: 0.05 * k);
  }

  factory _Body.squat(double t) {
    final k = _rise(t, 4);
    return _Body(
      hip: Offset(0, 0.17 * k),
      knees: [
        Offset(-0.09 - 0.085 * k, 0.235 + 0.045 * k),
        Offset(0.09 + 0.085 * k, 0.235 + 0.045 * k),
      ],
      feet: _pair(0.115, 0.46),
      elbows: [
        Offset(-0.155, -0.14 - 0.03 * k),
        Offset(0.155, -0.14 - 0.03 * k),
      ],
      hands: [
        Offset(-0.165 + 0.145 * k, 0.01 - 0.21 * k),
        Offset(0.165 - 0.145 * k, 0.01 - 0.21 * k),
      ],
    );
  }

  /// A limb that gets thinner towards its end: circles at the joints and the
  /// space between them.
  static void _limb(
    Canvas canvas,
    List<Offset> joints,
    List<double> radii,
    Paint paint,
  ) {
    for (final (i, p) in joints.indexed) {
      canvas.drawCircle(p, radii[i], paint);
      if (i == 0) continue;
      final from = joints[i - 1];
      final along = p - from;
      if (along.distance < 0.001) continue;
      final n = Offset(-along.dy, along.dx) / along.distance;
      final a = n * radii[i - 1];
      final b = n * radii[i];
      canvas.drawPath(
        Path()..addPolygon([from + a, p + b, p - b, from - a], true),
        paint,
      );
    }
  }

  /// A flat figure in shades of one colour: shirt, dark trousers, light skin.
  void paint(Canvas canvas, double size, Color tint) {
    final dark = tint.computeLuminance() > 0.35;
    // On a dark page the tint is light; as a shirt it would look like skin.
    final hsl = HSLColor.fromColor(tint);
    final color = dark
        ? hsl.withSaturation(hsl.saturation * 0.85).withLightness(0.5).toColor()
        : tint;
    final night = dark ? const Color(0xFF39445B) : const Color(0xFF10182A);
    final shirt = Paint()..color = color;
    final sleeve = Paint()..color = Color.lerp(color, Colors.white, 0.16)!;
    final skin = Paint()
      ..color = Color.lerp(
        Color.lerp(color, const Color(0xFFFFD9C2), 0.72),
        Colors.white,
        0.1,
      )!;
    final neckSkin = Paint()..color = Color.lerp(skin.color, color, 0.3)!;
    final trousers = Paint()..color = Color.lerp(color, night, 0.82)!;
    final hair = Paint()..color = Color.lerp(color, night, 0.7)!;
    final shoes = Paint()..color = Color.lerp(color, night, 0.42)!;

    canvas
      ..save()
      ..translate(size / 2, size * 0.56)
      ..scale(size * 0.82);
    Offset turned(Offset p) =>
        Offset(
          p.dx * cos(lean) - p.dy * sin(lean),
          p.dx * sin(lean) + p.dy * cos(lean),
        ) +
        hip;

    // Ground.
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(0, 0.497),
        width: 0.44,
        height: 0.03,
      ),
      Paint()
        ..color = color.withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.012),
    );

    for (var i = 0; i < 2; i++) {
      final side = i == 0 ? -1.0 : 1.0;
      final ankle = feet[i] - Offset(0, lift + 0.012);
      final knee = knees[i] + Offset(0, hip.dy * 0.4);
      _limb(
        canvas,
        [ankle - const Offset(0, 0.03), ankle],
        const [0.018, 0.018],
        skin,
      );
      _limb(
        canvas,
        [
          ankle + const Offset(0, 0.012),
          Offset(feet[i].dx + side * 0.034, 0.478),
        ],
        const [0.022, 0.019],
        shoes,
      );
      _limb(
        canvas,
        [
          turned(Offset(side * 0.043, -0.004)),
          knee,
          Offset.lerp(knee, ankle, 0.84)!,
        ],
        const [0.05, 0.038, 0.027],
        trousers,
      );
    }

    // Neck and head.
    final left = shoulders[0];
    final right = shoulders[1];
    final tilt = lean + headTilt;
    final collar = turned(Offset(0, (left.dy + right.dy) / 2 - 0.026));
    final up = Offset(sin(tilt), -cos(tilt));
    _limb(canvas, [collar, collar + up * 0.06], const [0.032, 0.026], neckSkin);

    // Shirt: shoulders, a waist, a straight hem.
    Offset at(double x, double y) => turned(Offset(x, y));
    final path = Path();
    void curve(Offset c, Offset p) =>
        path.quadraticBezierTo(c.dx, c.dy, p.dx, p.dy);
    final start = at(-0.034, (left.dy + right.dy) / 2 - 0.05);
    path.moveTo(start.dx, start.dy);
    curve(
      at(0, (left.dy + right.dy) / 2 - 0.022),
      at(0.034, (left.dy + right.dy) / 2 - 0.05),
    );
    curve(
      turned(right + const Offset(-0.02, -0.04)),
      turned(right + const Offset(0.016, -0.034)),
    );
    curve(
      turned(right + const Offset(0.044, -0.02)),
      turned(right + const Offset(0.034, 0.03)),
    );
    curve(at(0.08, -0.14), at(0.092, 0.008));
    curve(at(0.092, 0.022), at(0.076, 0.024));
    curve(at(0, 0.034), at(-0.076, 0.024));
    curve(at(-0.092, 0.022), at(-0.092, 0.008));
    curve(at(-0.08, -0.14), turned(left + const Offset(-0.034, 0.03)));
    curve(
      turned(left + const Offset(-0.044, -0.02)),
      turned(left + const Offset(-0.016, -0.034)),
    );
    curve(turned(left + const Offset(0.02, -0.04)), start);
    canvas.drawPath(path..close(), shirt);

    canvas
      ..save()
      ..translate(collar.dx + up.dx * 0.118, collar.dy + up.dy * 0.118)
      ..rotate(tilt);
    final face = Rect.fromCenter(
      center: Offset.zero,
      width: 0.112,
      height: 0.142,
    );
    canvas
      ..drawOval(face, skin)
      ..save()
      ..clipPath(
        Path()
          ..moveTo(-0.1, -0.1)
          ..lineTo(0.1, -0.1)
          ..lineTo(0.1, 0.004)
          ..lineTo(0.05, 0.004)
          ..quadraticBezierTo(0.046, -0.034, 0.012, -0.036)
          ..quadraticBezierTo(-0.034, -0.036, -0.046, -0.012)
          ..lineTo(-0.05, 0.004)
          ..lineTo(-0.1, 0.004)
          ..close(),
      )
      ..drawOval(face.inflate(0.007).shift(const Offset(0, -0.004)), hair)
      ..restore()
      ..restore();

    for (var i = 0; i < 2; i++) {
      final shoulder = turned(shoulders[i]);
      final elbow = turned(elbows[i]);
      final hand = turned(hands[i]);
      _limb(canvas, [shoulder, elbow, hand], const [0.03, 0.025, 0.018], skin);
      canvas.drawCircle(hand + (hand - elbow) * 0.08, 0.023, skin);
      _limb(
        canvas,
        [shoulder, Offset.lerp(shoulder, elbow, 0.66)!],
        const [0.037, 0.034],
        sleeve,
      );
    }
    canvas.restore();
  }
}

void _eye(Canvas canvas, double size, Color color, double open, double pupil) {
  final w = size * 0.36;
  final c = Offset(size / 2, size / 2);
  final up = size * 0.21 * open;
  final down = size * 0.17 * open;
  final shape = Path()
    ..moveTo(c.dx - w, c.dy)
    ..cubicTo(
      c.dx - w * 0.5,
      c.dy - up * 1.3,
      c.dx + w * 0.5,
      c.dy - up * 1.3,
      c.dx + w,
      c.dy,
    )
    ..cubicTo(
      c.dx + w * 0.5,
      c.dy + down * 1.3,
      c.dx - w * 0.5,
      c.dy + down * 1.3,
      c.dx - w,
      c.dy,
    )
    ..close();
  canvas
    ..drawPath(shape, Paint()..color = color.withValues(alpha: 0.14))
    ..save()
    ..clipPath(shape);
  final r = size * 0.135;
  canvas
    ..drawCircle(c, r, Paint()..color = color)
    ..drawCircle(
      c,
      r * pupil,
      Paint()..color = Color.lerp(color, Colors.black, 0.72)!,
    )
    ..drawCircle(
      c + Offset(-r * 0.32, -r * 0.36),
      r * 0.2,
      Paint()..color = Colors.white,
    )
    ..restore()
    ..drawPath(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size * 0.022
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
}

void _eyeFar(Canvas canvas, double size, double t, Color color) {
  // Rings running away into the distance.
  final c = Offset(size / 2, size / 2);
  for (var i = 0; i < 3; i++) {
    final k = ((t / 4 + i / 3) % 1);
    canvas.drawCircle(
      c,
      size * (0.48 - 0.26 * k),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size * 0.008
        ..color = color.withValues(alpha: 0.28 * sin(k * pi)),
    );
  }
  _eye(canvas, size, color, 1, 0.42 + 0.14 * min(1, t / 6));
}

void _eyeBlink(Canvas canvas, double size, double t, Color color) {
  final phase = t % 2.6;
  final open = phase < 1.4 ? 1.0 : (cos((phase - 1.4) / 1.2 * 2 * pi) + 1) / 2;
  _eye(canvas, size, color, max(0.02, open), 0.5);
}
