import 'dart:math';
import 'dart:ui';

import 'fish_painter.dart';

/// Moves the fish around: unhurried stretches, pauses, a look at whatever
/// touches the glass. Positions are in logical pixels of the tank.
class Swimmer {
  Swimmer([Random? random]) : _random = random ?? Random();

  final Random _random;

  Offset position = Offset.zero;
  Offset _speed = Offset.zero;
  Offset _target = Offset.zero;
  double _rest = 0;
  double _hurry = 0;

  /// 1 looking right, -1 looking left; in between while turning.
  double facing = -1;
  double _wantsFacing = -1;
  double pitch = 0;
  double time = 0;

  /// 1 in plenty of water, 0 when there is hardly any.
  double energy = 1;
  bool _placed = false;

  void _choose(Rect room) => _target = Offset(
    room.left + _random.nextDouble() * room.width,
    room.top + _random.nextDouble() * room.height,
  );

  void place(Offset at) {
    position = at;
    _target = at;
    _rest = 1.2;
    _placed = true;
  }

  /// Keeps its place when the tank changes size.
  void resize(Size from, Size to) {
    if (!_placed || from.isEmpty || from == to) return;
    Offset scaled(Offset p) =>
        Offset(p.dx * to.width / from.width, p.dy * to.height / from.height);
    position = scaled(position);
    _target = scaled(_target);
  }

  /// Comes over for a moment.
  void call(Offset to, Rect room) {
    _target = Offset(
      to.dx.clamp(room.left, room.right),
      to.dy.clamp(room.top, room.bottom),
    );
    _hurry = 1;
    _rest = 0;
  }

  void step(double dt, Rect room) {
    if (!_placed) place(room.center);
    time += dt * (0.55 + 0.45 * energy + 0.5 * _hurry);
    _hurry = max(0, _hurry - dt * 0.55);
    // The room shrinks with the water.
    _target = Offset(
      _target.dx.clamp(room.left, room.right),
      _target.dy.clamp(room.top, room.bottom),
    );

    final to = _target - position;
    if (to.distance < 14) {
      _rest -= dt;
      if (_rest <= 0) {
        _choose(room);
        _rest = 1.2 + _random.nextDouble() * 3.4;
      }
    }
    final top = 26 + 34 * energy + 150 * _hurry;
    final wanted = to.distance < 1
        ? Offset.zero
        : to / to.distance * min(top, to.distance * 0.9);
    final grip = min(1.0, dt * (1.5 + 3 * _hurry));
    _speed += (wanted - _speed) * grip;
    position += _speed * dt;
    // Water that drops faster than it swims takes the fish along.
    if (position.dy > room.bottom) {
      position = Offset(
        position.dx,
        position.dy - (position.dy - room.bottom) * min(1, dt * 7),
      );
    }
    if (position.dy < room.top) {
      position = Offset(
        position.dx,
        position.dy + (room.top - position.dy) * min(1, dt * 7),
      );
    }

    // A tired fish drifts instead of turning around all the time.
    if (_speed.dx.abs() > 18 - 11 * energy) _wantsFacing = _speed.dx.sign;
    facing += (_wantsFacing - facing) * min(1, dt * 4.2);
    final climb = atan2(_speed.dy, _speed.dx.abs() + 26) * 0.55;
    pitch += (climb.clamp(-0.4, 0.4) - pitch) * min(1, dt * 3);
  }

  /// How wide the fish looks for its [facing]. Seen from the front a round
  /// fish is still about a third as wide as it is long, never a thin line.
  static double turnedWidth(double facing) {
    const front = 0.34;
    final width = front + (1 - front) * facing.abs();
    return facing < 0 ? -width : width;
  }

  void paint(Canvas canvas, FishPainter painter, double length) {
    canvas
      ..save()
      ..translate(position.dx, position.dy + sin(time * 1.3) * 2.4)
      ..scale(length * turnedWidth(facing), length)
      ..rotate(pitch);
    painter.paint(
      canvas,
      FishPose(
        time: time,
        speed: (_speed.distance / 90).clamp(0.0, 1.0),
        climb: (_speed.dy / 90).clamp(-1.0, 1.0),
        energy: energy,
      ),
    );
    canvas.restore();
  }
}
