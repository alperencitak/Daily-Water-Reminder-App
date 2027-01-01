import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../bob/bob.dart';
import '../bob/bob_clips.dart';
import '../theme.dart';
import 'tank_painter.dart';
import 'water_sim.dart';

/// A tank to look at, without numbers: the first run and the news.
class LiveTank extends StatefulWidget {
  const LiveTank({
    super.key,
    required this.level,
    this.showsBob = true,
    this.waves = false,
  });

  final double level;

  final bool showsBob;

  /// Bob says hello first.
  final bool waves;

  @override
  State<LiveTank> createState() => _LiveTankState();
}

class _LiveTankState extends State<LiveTank>
    with SingleTickerProviderStateMixin {
  late final _sim = WaterSim(level: widget.level);
  final _bob = Bob();
  final _scenery = TankScenery();
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  Size _size = Size.zero;

  double get _bobSize => min(_size.width * 0.62, _size.height * 0.66);

  BobRoom get _room {
    final s = _bobSize;
    final bottom = _size.height - s * 0.40;
    final (high, low, deep) = BobRoom.depth(s, _sim.restY, bottom);
    final top = min(max(high, s * 0.42), low);
    final side = min(s * 0.44, _size.width / 2);
    return BobRoom(
      Rect.fromLTRB(side, top, _size.width - side, low),
      deep: deep,
    );
  }

  @override
  void initState() {
    super.initState();
    if (widget.waves) _bob.perform(const [BobClip.wave]);
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (_size.isEmpty) return;
    _bob.step(min(dt, 0.05), _room);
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
      _bob.perform(const [BobClip.giggle]);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _bob.dispose();
    _scenery.dispose();
    _sim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _sim.targetLevel = widget.level;
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) {
          _bob.resize(_size, box.biggest);
          _size = box.biggest;
          _sim.layout(
            _size,
            emptyY: _size.height * 0.86,
            fullY: _size.height * 0.16,
          );
          if (context.reduceMotion) {
            _sim.settle();
            _bob.place(_room.area.center);
          }
          return GestureDetector(
            onTapDown: (d) {
              if (context.reduceMotion) return;
              _sim
                ..poke(d.localPosition.dx, 220)
                ..addBubbles(d.localPosition.dx, d.localPosition.dy, 4);
              _bob
                ..goTo(d.localPosition, _room)
                ..perform(const [BobClip.giggle]);
            },
            child: RepaintBoundary(
              child: ClipRect(
                child: CustomPaint(
                  size: _size,
                  painter: TankPainter(
                    sim: _sim,
                    scenery: _scenery,
                    bob: widget.showsBob ? _bob : null,
                    bobSize: _bobSize,
                    look: TankLook.of(context),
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
