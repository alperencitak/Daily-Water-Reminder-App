import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A drop of spray, in logical pixels.
class Droplet {
  Droplet(this.x, this.y, this.vx, this.vy, this.r, this.color);

  double x;
  double y;
  double vx;
  double vy;
  final double r;
  final Color color;
}

class Bubble {
  Bubble(this.x, this.y, this.r, this.speed, this.phase);

  double x;
  double y;
  final double r;
  final double speed;
  final double phase;
}

/// A stream being poured in from the top.
class Pour {
  Pour(this.x, this.color);

  final double x;
  final Color color;
  double age = 0;

  static const seconds = 0.95;

  /// 0..1: how far the tip and the end of the stream have fallen.
  double get tip => (age / 0.22).clamp(0.0, 1.0);
  double get end => ((age - 0.7) / 0.25).clamp(0.0, 1.0);
}

/// The water on the home screen: a row of springs for the surface, a spring for
/// the level and one for the tilt, plus spray and bubbles.
///
/// Positions are in logical pixels of the scene, y pointing down.
class WaterSim extends ChangeNotifier {
  WaterSim({double level = 0, double amount = 0})
    : _level = level,
      targetLevel = level,
      shownAmount = amount,
      targetAmount = amount;

  static const columns = 60;
  static const _gravity = 1500.0;

  final _random = Random();
  final _height = Float64List(columns);
  final _speed = Float64List(columns);

  Size size = Size.zero;

  /// Surface height for a level of 0 and of 1.
  double emptyY = 0;
  double fullY = 0;

  double _level;
  double _levelSpeed = 0;
  double targetLevel;

  double _tilt = 0;
  double _tiltSpeed = 0;
  double targetTilt = 0;

  double time = 0;

  /// The counted-up number next to Bob.
  double shownAmount;
  double targetAmount;

  /// Colour of the last drink, fading back into the sea.
  Color tint = Colors.transparent;
  double tintStrength = 0;

  final droplets = <Droplet>[];
  final bubbles = <Bubble>[];
  final pours = <Pour>[];

  double get level => _level;

  void layout(Size next, {required double emptyY, required double fullY}) {
    size = next;
    this.emptyY = emptyY;
    this.fullY = fullY;
    if (bubbles.isEmpty && next.height > 0) {
      for (var i = 0; i < 12; i++) {
        bubbles.add(_newBubble(anywhere: true));
      }
    }
  }

  Bubble _newBubble({bool anywhere = false}) => Bubble(
    _random.nextDouble() * size.width,
    anywhere
        ? surface(0) + _random.nextDouble() * (size.height - surface(0))
        : size.height + 10,
    1.5 + _random.nextDouble() * 3.5,
    16 + _random.nextDouble() * 26,
    _random.nextDouble() * 6,
  );

  /// Height of the calm surface, without waves.
  double get restY => emptyY + (fullY - emptyY) * _level.clamp(0.0, 1.07);

  /// Height of the surface at [x].
  double surface(double x) {
    if (size.width == 0) return restY;
    final p = (x / size.width).clamp(0.0, 1.0) * (columns - 1);
    final i = min(p.floor(), columns - 2);
    final h = _height[i] + (_height[i + 1] - _height[i]) * (p - i);
    return restY +
        h +
        sin(x * 0.014 + time * 1.5) * 3.6 +
        sin(x * 0.027 - time * 1.1) * 2.2 +
        tan(_tilt) * (x - size.width / 2);
  }

  /// Slope of the surface at [x], as an angle.
  double slope(double x) =>
      atan2(surface(x + 26) - surface(x - 26), 52).clamp(-0.45, 0.45);

  /// Pushes the surface at [x]; positive is down.
  void poke(double x, double strength, {double radius = 26}) {
    if (size.width == 0) return;
    for (var i = 0; i < columns; i++) {
      final d = (i / (columns - 1)) * size.width - x;
      _speed[i] += strength * exp(-d * d / (radius * radius));
    }
  }

  void splash(double x, Color color, {int count = 10, double power = 1}) {
    final y = surface(x);
    for (var i = 0; i < count; i++) {
      final a = -pi / 2 + (_random.nextDouble() - 0.5) * 1.5;
      final v = (220 + _random.nextDouble() * 300) * power;
      droplets.add(
        Droplet(
          x + (_random.nextDouble() - 0.5) * 16,
          y - 2,
          cos(a) * v,
          sin(a) * v,
          1.6 + _random.nextDouble() * 3.4,
          color,
        ),
      );
    }
  }

  void addBubbles(double x, double y, int count) {
    for (var i = 0; i < count; i++) {
      bubbles.add(
        Bubble(
          x + (_random.nextDouble() - 0.5) * 30,
          y + (_random.nextDouble() - 0.5) * 20,
          2 + _random.nextDouble() * 4.5,
          50 + _random.nextDouble() * 60,
          _random.nextDouble() * 6,
        ),
      );
    }
  }

  void pour(double x, Color color) {
    pours.add(Pour(x, color));
    tint = color;
    tintStrength = 0.55;
  }

  /// Puts everything where it is going, for users who prefer no motion.
  void settle() {
    _level = targetLevel;
    _levelSpeed = 0;
    shownAmount = targetAmount;
    _tilt = 0;
    _height.fillRange(0, columns, 0);
    _speed.fillRange(0, columns, 0);
    droplets.clear();
    pours.clear();
    tintStrength = 0;
    notifyListeners();
  }

  void step(double seconds) {
    // A long pause (app in the background) must not blow up the springs.
    var left = min(seconds, 0.05);
    while (left > 0) {
      final dt = min(left, 1 / 90);
      _advance(dt);
      left -= dt;
    }
    notifyListeners();
  }

  void _advance(double dt) {
    time += dt;

    // Level: slightly underdamped, so the water sloshes past and back.
    _levelSpeed += ((targetLevel - _level) * 26 - _levelSpeed * 6.4) * dt;
    _level += _levelSpeed * dt;
    _tiltSpeed += ((targetTilt - _tilt) * 34 - _tiltSpeed * 3.6) * dt;
    _tilt += _tiltSpeed * dt;
    shownAmount += (targetAmount - shownAmount) * min(1, dt * 5.5);
    if ((targetAmount - shownAmount).abs() < 0.5) shownAmount = targetAmount;
    tintStrength = max(0, tintStrength - dt * 0.2);

    // Surface: each column pulls on its neighbours.
    for (var i = 0; i < columns; i++) {
      final left = _height[i == 0 ? 0 : i - 1];
      final right = _height[i == columns - 1 ? i : i + 1];
      final pull = (left + right - 2 * _height[i]) * 950;
      _speed[i] += (pull - _height[i] * 30 - _speed[i] * 1.9) * dt;
    }
    for (var i = 0; i < columns; i++) {
      _height[i] = (_height[i] + _speed[i] * dt).clamp(-70.0, 70.0);
    }

    for (final p in pours) {
      p.age += dt;
      if (p.tip >= 1 && p.end < 1) {
        poke(p.x, 900 * dt, radius: 20);
        if (_random.nextDouble() < dt * 34) {
          splash(p.x, p.color, count: 2, power: 0.8);
        }
        if (_random.nextDouble() < dt * 22) {
          addBubbles(p.x, surface(p.x) + 30, 1);
        }
      }
    }
    pours.removeWhere((p) => p.age > Pour.seconds);

    for (final d in droplets) {
      d.vy += _gravity * dt;
      d.x += d.vx * dt;
      d.y += d.vy * dt;
    }
    droplets.removeWhere((d) {
      if (d.vy > 0 && d.y >= surface(d.x)) {
        poke(d.x, d.r * 5, radius: 10);
        return true;
      }
      return d.x < -20 || d.x > size.width + 20;
    });

    for (final b in bubbles) {
      b.y -= b.speed * dt;
      b.x += sin(time * 2 + b.phase) * 9 * dt;
    }
    final before = bubbles.length;
    bubbles.removeWhere((b) => b.y - b.r <= surface(b.x));
    for (var i = bubbles.length; i < min(before, 12); i++) {
      bubbles.add(_newBubble());
    }
  }
}
