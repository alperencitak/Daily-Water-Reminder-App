import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'fish_painter.dart';
import 'swimmer.dart';
import 'tank_painter.dart';
import 'water_sim.dart';

/// A tank to look at, without numbers: the first run and the fish picker.
class LiveTank extends StatefulWidget {
  const LiveTank({
    super.key,
    required this.level,
    this.fish = 'ember',
    this.fishSize = 0.3,
  });

  final double level;
  final String fish;

  /// Body length as a share of the width.
  final double fishSize;

  @override
  State<LiveTank> createState() => _LiveTankState();
}

class _LiveTankState extends State<LiveTank>
    with SingleTickerProviderStateMixin {
  late final _sim = WaterSim(level: widget.level);
  final _fish = Swimmer();
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  Size _size = Size.zero;

  double get _length => _size.width * widget.fishSize;

  Rect get _room {
    final l = _length;
    final bottom = _size.height - l * 0.5;
    return Rect.fromLTRB(
      l * 0.8,
      min(_sim.restY + l * 0.46, bottom),
      max(l * 0.8, _size.width - l * 0.8),
      bottom,
    );
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (_size.isEmpty) return;
    _fish.step(min(dt, 0.05), _room);
    _sim.step(dt);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      if (_ticker.isActive) _ticker.stop();
    } else if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  @override
  void didUpdateWidget(LiveTank old) {
    super.didUpdateWidget(old);
    if (widget.level > old.level && !context.reduceMotion) {
      final x = _size.width * 0.68;
      _sim.pour(x, Colors.white);
      _fish.call(Offset(x - _length * 0.5, _room.top), _room);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _sim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _sim.targetLevel = widget.level;
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) {
          _fish.resize(_size, box.biggest);
          _size = box.biggest;
          _sim.layout(
            _size,
            emptyY: _size.height * 0.86,
            fullY: _size.height * 0.16,
          );
          if (context.reduceMotion) {
            _sim.settle();
            _fish.place(_room.center);
          }
          return GestureDetector(
            onTapDown: (d) {
              if (context.reduceMotion) return;
              _sim
                ..poke(d.localPosition.dx, 220)
                ..addBubbles(d.localPosition.dx, d.localPosition.dy, 4);
              _fish.call(d.localPosition, _room);
            },
            child: RepaintBoundary(
              child: ClipRect(
                child: CustomPaint(
                  size: _size,
                  painter: TankPainter(
                    sim: _sim,
                    fish: _fish,
                    fishPainter: FishPainter(FishStyle.of(widget.fish).palette),
                    length: _length,
                    framed: false,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
