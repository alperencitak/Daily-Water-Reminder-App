import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Picks a number by sliding a ruler under a fixed needle.
///
/// Screen readers get increase and decrease actions instead.
class Ruler extends StatefulWidget {
  const Ruler({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.onChanged,
    required this.label,
    required this.semanticValue,
    this.major = 5,
  });

  final double value;
  final double min;
  final double max;
  final double step;
  final ValueChanged<double> onChanged;

  /// Written under every [major]th tick.
  final String Function(double) label;
  final String Function(double) semanticValue;
  final int major;

  @override
  State<Ruler> createState() => _RulerState();
}

class _RulerState extends State<Ruler> {
  static const _gap = 11.0;

  late final _scroll = ScrollController(
    initialScrollOffset: _index(widget.value) * _gap,
  );
  late int _last = _index(widget.value);

  /// Set while the ruler moves by itself.
  bool _driven = false;

  int get _count => ((widget.max - widget.min) / widget.step).round();
  int _index(double v) =>
      ((v - widget.min) / widget.step).round().clamp(0, _count);
  double _value(int i) => widget.min + i * widget.step;

  @override
  void didUpdateWidget(Ruler old) {
    super.didUpdateWidget(old);
    final i = _index(widget.value);
    // Set from outside, e.g. by one of the preset buttons.
    if (i != _last && _scroll.hasClients) {
      _last = i;
      _moveTo(i * _gap, 280);
    }
  }

  Future<void> _moveTo(double offset, int ms) async {
    _driven = true;
    await _scroll.animateTo(
      offset,
      duration: Duration(milliseconds: ms),
      curve: Curves.easeOutCubic,
    );
    _driven = false;
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification n) {
    if (n is ScrollUpdateNotification && !_driven) {
      final i = (_scroll.offset / _gap).round().clamp(0, _count);
      if (i != _last) {
        _last = i;
        HapticFeedback.selectionClick();
        widget.onChanged(_value(i));
      }
    } else if (n is ScrollEndNotification && !_driven) {
      final target = _last * _gap;
      if ((_scroll.offset - target).abs() > 0.5) {
        // Not from inside the notification of the scroll that just ended.
        Future.microtask(() {
          if (mounted) _moveTo(target, 160);
        });
      }
    }
    return true;
  }

  void _nudge(int by) {
    final i = (_last + by).clamp(0, _count);
    widget.onChanged(_value(i));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      slider: true,
      value: widget.semanticValue(widget.value),
      increasedValue: widget.semanticValue(
        _value((_last + 1).clamp(0, _count)),
      ),
      decreasedValue: widget.semanticValue(
        _value((_last - 1).clamp(0, _count)),
      ),
      onIncrease: () => _nudge(1),
      onDecrease: () => _nudge(-1),
      excludeSemantics: true,
      child: SizedBox(
        height: 78,
        child: LayoutBuilder(
          builder: (context, box) {
            final side = box.maxWidth / 2;
            return ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (rect) => const LinearGradient(
                colors: [
                  Colors.transparent,
                  Colors.black,
                  Colors.black,
                  Colors.transparent,
                ],
                stops: [0, 0.22, 0.78, 1],
              ).createShader(rect),
              child: Stack(
                children: [
                  NotificationListener<ScrollNotification>(
                    onNotification: _onScroll,
                    child: SingleChildScrollView(
                      controller: _scroll,
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: SizedBox(
                        width: _count * _gap + side * 2,
                        height: 78,
                        child: AnimatedBuilder(
                          animation: _scroll,
                          builder: (context, _) => CustomPaint(
                            painter: _Ticks(
                              from: _scroll.hasClients ? _scroll.offset : 0,
                              side: side,
                              count: _count,
                              gap: _gap,
                              major: widget.major,
                              label: (i) => widget.label(_value(i)),
                              ink: c.ink,
                              muted: c.muted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: IgnorePointer(
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Container(
                          width: 3,
                          height: 44,
                          decoration: BoxDecoration(
                            color: c.accent,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Ticks extends CustomPainter {
  _Ticks({
    required this.from,
    required this.side,
    required this.count,
    required this.gap,
    required this.major,
    required this.label,
    required this.ink,
    required this.muted,
  });

  final double from;
  final double side;
  final int count;
  final double gap;
  final int major;
  final String Function(int) label;
  final Color ink;
  final Color muted;

  @override
  void paint(Canvas canvas, Size size) {
    // Only what is on screen: long rulers have hundreds of ticks.
    final first = ((from - side) / gap).floor().clamp(0, count);
    final last = ((from + side * 3) / gap).ceil().clamp(0, count);
    final paint = Paint()..strokeCap = StrokeCap.round;
    for (var i = first; i <= last; i++) {
      final x = side + i * gap;
      final big = i % major == 0;
      canvas.drawLine(
        Offset(x, big ? 10 : 17),
        Offset(x, 36),
        paint
          ..strokeWidth = big ? 2 : 1.4
          ..color = big
              ? ink.withValues(alpha: 0.7)
              : muted.withValues(alpha: 0.4),
      );
      if (!big) continue;
      final text = TextPainter(
        text: TextSpan(
          text: label(i),
          style: geist(13, 500, color: muted),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, Offset(x - text.width / 2, 50));
      text.dispose();
    }
  }

  @override
  bool shouldRepaint(_Ticks old) => true;
}
