import 'dart:math';

import 'package:flutter/painting.dart';

import 'bob_clips.dart';

/// How Bob feels when nothing else is going on.
enum BobPosture { up, sad, asleep }

/// Where the middle of Bob may be.
class BobRoom {
  const BobRoom(
    this.area, {
    this.corner = Offset.zero,
    this.deep = true,
    this.stay,
  });

  final Rect area;

  /// Left of it he stays above it, clear of the writing.
  final Offset corner;

  /// Enough water to swim.
  final bool deep;

  /// Where he is wanted right now, from left to right.
  final double? stay;

  /// Where the middle of a Bob [size] wide goes up and down between the
  /// surface and [bottom]. The line of the water never runs through his eyes:
  /// it is either above them, or below his chin while he sits up in it.
  static (double top, double bottom, bool deep) depth(
    double size,
    double surface,
    double bottom,
  ) {
    final top = surface + size * 0.2;
    if (top + size * 0.08 < bottom) return (top, bottom, true);
    final chin = min(surface - size * 0.14, bottom);
    return (chin, chin, false);
  }

  Offset fit(Offset p) {
    // No height left above the writing: then he stays beside it.
    final left = corner.dy < area.top
        ? min(max(area.left, corner.dx), area.right)
        : area.left;
    final x = p.dx.clamp(left, area.right);
    final bottom = x < corner.dx ? max(area.top, corner.dy) : area.bottom;
    return Offset(x, p.dy.clamp(area.top, bottom));
  }
}

/// The octopus: decides what he does next, swims there and draws himself.
/// Positions are in logical pixels of the tank.
class Bob {
  Bob([Random? random]) : _random = random ?? Random();

  final Random _random;
  late final _player = BobPlayer(_choose);

  /// Middle of the body.
  Offset position = Offset.zero;
  Offset _target = Offset.zero;
  Offset _speed = Offset.zero;
  double _angle = 0;
  double _time = 0;
  double _sinceTrick = 0;
  bool _placed = false;
  bool _deep = true;
  BobClip? _last;

  BobPosture posture = BobPosture.up;

  /// The posture he is in, which takes a clip to change.
  BobPosture _now = BobPosture.up;
  final _wishes = <BobClip>[];

  /// He pushes himself off the water in this moment.
  bool get isPushing =>
      _player.clip == BobClip.swim &&
      _player.progress > 0.36 &&
      _player.progress < 0.56;

  /// [clip] is running or will before long.
  bool isDue(BobClip clip) =>
      _player.image != null &&
      (_wishes.contains(clip) || _last == clip || _player.clip == clip);

  bool get isAsleep => _player.clip == BobClip.sleep;

  BobClip get clip => _player.clip;

  void place(Offset at) {
    position = at;
    _target = at;
    _speed = Offset.zero;
    _placed = true;
  }

  /// Keeps his place when the tank changes size.
  void resize(Size from, Size to) {
    if (!_placed || from.isEmpty || from == to) return;
    Offset scaled(Offset p) =>
        Offset(p.dx * to.width / from.width, p.dy * to.height / from.height);
    position = scaled(position);
    _target = scaled(_target);
  }

  /// Does [clips] as soon as he can.
  void perform(List<BobClip> clips) {
    if (_wishes.length > 3) return;
    _wishes.addAll(clips);
  }

  /// Leaves out whatever was still to come.
  void drop() => _wishes.clear();

  void goTo(Offset place, BobRoom room) => _target = room.fit(
    room.stay == null ? place : Offset(room.stay!, place.dy),
  );

  /// Has arrived where he is wanted.
  bool isAt(double x) => !_deep || (position.dx - x).abs() < 22;

  BobClip _choose() => _last = _nextClip();

  BobClip _nextClip() {
    // Up for a trick, then back to how he feels.
    final wanted = _wishes.isEmpty ? posture : BobPosture.up;
    if (_now != wanted) {
      final from = _now;
      if (from != BobPosture.up) {
        _now = BobPosture.up;
        return from == BobPosture.sad ? BobClip.sadOut : BobClip.wake;
      }
      _now = wanted;
      return wanted == BobPosture.sad ? BobClip.sadIn : BobClip.sleepIn;
    }
    if (_wanted && _now == BobPosture.up) return BobClip.swim;
    if (_wishes.isNotEmpty) return _wishes.removeAt(0);
    switch (_now) {
      case BobPosture.sad:
        return BobClip.sad;
      case BobPosture.asleep:
        return BobClip.sleep;
      case BobPosture.up:
    }
    if (_deep && (_target - position).distance > 30) return BobClip.swim;
    final dice = _random.nextDouble();
    if (_sinceTrick > 14 && dice < 0.42) {
      _sinceTrick = 0;
      return dice < 0.17
          ? BobClip.wave
          : dice < 0.32
          ? BobClip.drink
          : BobClip.giggle;
    }
    if (_deep && dice > 0.66) {
      _wander = true;
      return BobClip.swim;
    }
    if (dice > 0.52 && _last != BobClip.look) return BobClip.look;
    return _last == BobClip.blink ? BobClip.float : BobClip.blink;
  }

  /// Has to get somewhere before he does anything else.
  bool _wanted = false;

  /// Needs a new place to go, which only [step] can tell.
  bool _wander = false;

  void step(double dt, BobRoom room) {
    if (!_placed) place(room.fit(room.area.center));
    _time += dt;
    _sinceTrick += dt;
    _deep = room.deep;
    if (_wander) {
      _wander = false;
      final a = room.area;
      for (var i = 0; i < 6; i++) {
        goTo(
          Offset(
            a.left + _random.nextDouble() * a.width,
            a.top + _random.nextDouble() * a.height,
          ),
          room,
        );
        if ((_target - position).distance > a.width * 0.3) break;
      }
    }
    // Someone waits for him: he gets there sooner.
    _player.step(
      dt,
      rate:
          _player.clip.isIdle &&
              (_wishes.isNotEmpty || _wanted || posture != _now)
          ? 2.2
          : 1,
    );

    // The room shrinks with the water.
    goTo(_target, room);
    _wanted = room.stay != null && !isAt(room.stay!);
    final to = _target - position;
    if (isPushing && to.distance > 4) {
      final wanted = to / to.distance * min(170, to.distance * 1.7);
      _speed += (wanted - _speed) * min(1, dt * 11);
    }
    _speed *= exp(-dt * 1.5);
    position += _speed * dt;
    final held = room.fit(position);
    position += (held - position) * min(1, dt * 3.4);

    // Leans the way he goes, head first.
    final lean = (_speed.dx / 230).clamp(-0.42, 0.42);
    _angle += (lean - _angle) * min(1, dt * 3.2);
  }

  void dispose() => _player.dispose();

  /// The middle of the body in a frame of 1 by 1.
  static const _middle = Offset(0.492, 0.44);

  BobStill get _still => switch (posture) {
    BobPosture.up => BobStill.calm,
    BobPosture.sad => BobStill.sad,
    BobPosture.asleep => BobStill.sleep,
  };

  /// Draws him in a frame [size] wide. What is inside [water], which begins at
  /// about [surface], gets its [tint].
  void paint(
    Canvas canvas,
    double size, {
    required Path water,
    required double surface,
    required Color tint,
    required Color ink,
  }) {
    final film = _player.image;
    final image = film ?? _still.image;
    if (image == null) return;
    final sway = sin(_time * 1.25) * size * 0.018;
    final frame = Rect.fromLTWH(
      -_middle.dx * size,
      -_middle.dy * size,
      size,
      size,
    );
    void draw([ColorFilter? filter]) => canvas
      ..save()
      ..translate(position.dx, position.dy + sway)
      ..rotate(_angle)
      ..drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        frame,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..colorFilter = filter,
      )
      ..restore();

    // Under water he takes on a little of its colour.
    final wet = ColorFilter.mode(
      tint.withValues(alpha: 0.13),
      BlendMode.srcATop,
    );
    final reach = size * 0.56;
    if (surface < position.dy - reach) {
      draw(wet);
    } else {
      draw();
      canvas
        ..save()
        ..clipPath(water);
      draw(wet);
      canvas.restore();
    }
    if (film == null ? _still == BobStill.sleep : isAsleep) {
      _snore(canvas, size, ink);
    }
  }

  void _snore(Canvas canvas, double size, Color ink) {
    for (var i = 0; i < 3; i++) {
      final t = (_time / 3.6 + i / 3) % 1;
      final side = size * (0.034 + 0.026 * t);
      final at =
          position +
          Offset(
            size * (0.21 + 0.13 * t + 0.02 * sin(t * 9)),
            -size * (0.18 + 0.24 * t),
          );
      canvas.drawPath(
        Path()
          ..moveTo(at.dx, at.dy)
          ..relativeLineTo(side, 0)
          ..relativeLineTo(-side, side)
          ..relativeLineTo(side, 0),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = side * 0.2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = ink.withValues(alpha: 0.75 * sin(pi * t)),
      );
    }
  }
}
