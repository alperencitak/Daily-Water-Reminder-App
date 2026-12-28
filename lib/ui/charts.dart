import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Thin bars from a shared base line, with an optional goal line. Touch one to
/// read it; [onSelect] also learns which.
class Bars extends StatefulWidget {
  const Bars({
    super.key,
    required this.values,
    required this.labels,
    required this.tip,
    this.goal,
    this.goalLabel,
    this.reached,
    this.color,
    this.softColor,
    this.height = 170,
    this.selected,
    this.onSelect,
    this.semantics,
  });

  final List<double> values;

  /// One for each bar; null leaves the place empty.
  final List<String?> labels;

  /// Text shown for a touched bar.
  final String Function(int) tip;
  final double? goal;
  final String? goalLabel;

  /// Bars for which this is false are drawn in the soft colour.
  final bool Function(int)? reached;
  final Color? color;
  final Color? softColor;
  final double height;
  final int? selected;
  final ValueChanged<int?>? onSelect;
  final String? semantics;

  @override
  State<Bars> createState() => _BarsState();
}

class _BarsState extends State<Bars> with SingleTickerProviderStateMixin {
  late final _grow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  int? _touched;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _grow.value = 1;
    } else if (_grow.isDismissed) {
      _grow.forward();
    }
  }

  @override
  void dispose() {
    _grow.dispose();
    super.dispose();
  }

  void _touch(double x, double width) {
    final i = (x / width * widget.values.length).floor().clamp(
      0,
      widget.values.length - 1,
    );
    if (i == _touched) return;
    HapticFeedback.selectionClick();
    setState(() => _touched = i);
    widget.onSelect?.call(i);
  }

  void _release() {
    // A page that keeps the selection shows the details itself.
    if (widget.onSelect == null) setState(() => _touched = null);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      image: true,
      label: widget.semantics,
      child: LayoutBuilder(
        builder: (context, box) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => _touch(d.localPosition.dx, box.maxWidth),
          onTapUp: (_) => _release(),
          onTapCancel: _release,
          onHorizontalDragUpdate: (d) =>
              _touch(d.localPosition.dx, box.maxWidth),
          onHorizontalDragEnd: (_) => _release(),
          onHorizontalDragCancel: _release,
          child: AnimatedBuilder(
            animation: _grow,
            builder: (context, _) => CustomPaint(
              size: Size(box.maxWidth, widget.height),
              painter: _BarsPainter(
                chart: widget,
                grow: Curves.easeOutCubic.transform(_grow.value),
                touched: widget.onSelect == null ? _touched : widget.selected,
                tip: widget.onSelect == null,
                colors: c,
                color: widget.color ?? c.chart,
                rise: widget.color == null,
                soft: widget.softColor ?? c.chartSoft,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter({
    required this.chart,
    required this.grow,
    required this.touched,
    required this.tip,
    required this.colors,
    required this.color,
    required this.rise,
    required this.soft,
  });

  final Bars chart;
  final double grow;
  final int? touched;
  final bool tip;
  final AppColors colors;
  final Color color;

  /// Runs from blue to violet instead of one [color].
  final bool rise;
  final Color soft;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    TextPainter text(String s, Color color, [int weight = 500]) => TextPainter(
      text: TextSpan(
        text: s,
        style: geist(12, weight, color: color),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    const bottom = 24.0;
    const top = 26.0;
    final h = size.height - bottom - top;
    final base = size.height - bottom;
    final values = chart.values;
    final goal = chart.goal;
    final peak = max(values.fold(1.0, max), (goal ?? 0) * 1.0) * 1.02;
    final slot = size.width / values.length;
    final width = min(28.0, slot * (values.length > 12 ? 0.62 : 0.56));

    for (final (i, v) in values.indexed) {
      final x = slot * (i + 0.5);
      final reached = chart.reached?.call(i) ?? true;
      final dim = touched != null && touched != i;
      if (v > 0) {
        final barHeight = max(3.0, h * v / peak * grow);
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(x - width / 2, base - barHeight, width, barHeight),
            topLeft: Radius.circular(min(5, width / 2)),
            topRight: Radius.circular(min(5, width / 2)),
          ),
          Paint()
            ..color = (reached ? color : soft).withValues(alpha: dim ? 0.4 : 1)
            ..shader = reached && rise
                ? NightSky.rise
                      .withOpacity(dim ? 0.4 : 1)
                      .createShader(Rect.fromLTWH(0, top, size.width, h))
                : null,
        );
      } else {
        canvas.drawCircle(Offset(x, base - 2), 1.5, Paint()..color = c.line);
      }
      final label = chart.labels[i];
      if (label != null) {
        final t = text(
          label,
          touched == i ? c.ink : c.muted,
          touched == i ? 700 : 500,
        );
        t.paint(
          canvas,
          Offset(
            (x - t.width / 2).clamp(0.0, size.width - t.width),
            size.height - t.height,
          ),
        );
      }
    }
    canvas.drawLine(
      Offset(0, base),
      Offset(size.width, base),
      Paint()
        ..color = c.line
        ..strokeWidth = 1,
    );

    if (goal != null) {
      final y = base - h * goal / peak;
      final dash = Paint()
        ..color = c.muted.withValues(alpha: 0.6)
        ..strokeWidth = 1.4;
      for (var x = 0.0; x < size.width; x += 7) {
        canvas.drawLine(Offset(x, y), Offset(x + 3.5, y), dash);
      }
      if (chart.goalLabel case final label?) {
        final t = text(label, c.muted);
        // On a patch of the card, so a tall bar can't run through it.
        final at = Offset(size.width - t.width, y - t.height - 4);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            (at & t.size).inflate(3),
            const Radius.circular(4),
          ),
          Paint()..color = c.card,
        );
        t.paint(canvas, at);
      }
    }

    final i = touched;
    if (i == null || !tip) return;
    final t = text(chart.tip(i), c.card, 600);
    final box = Rect.fromLTWH(
      (slot * (i + 0.5) - t.width / 2 - 10).clamp(
        0.0,
        max(0.0, size.width - t.width - 20),
      ),
      0,
      t.width + 20,
      t.height + 12,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(9)),
      Paint()..color = c.ink,
    );
    t.paint(canvas, box.topLeft + const Offset(10, 6));
  }

  @override
  bool shouldRepaint(_BarsPainter old) => true;
}

/// Share of a whole as an open ring, with room for text inside.
class Ring extends StatelessWidget {
  const Ring({
    super.key,
    required this.value,
    required this.size,
    this.stroke = 10,
    this.color,
    this.track,
    this.child,
  });

  final double value;
  final double size;
  final double stroke;
  final Color? color;
  final Color? track;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value.clamp(0.0, 1.0)),
      duration: context.reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, v, child) => CustomPaint(
        size: Size.square(size),
        painter: _RingPainter(v, stroke, color ?? c.accent, track ?? c.fill),
        child: SizedBox.square(
          dimension: size,
          child: Center(child: child),
        ),
      ),
      child: child,
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.stroke, this.color, this.track);

  final double value;
  final double stroke;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * pi, false, paint..color = track);
    if (value > 0) {
      if (size.width > 100) {
        // Large rings drift towards the violet of the night sky. The seam
        // lies just before the round cap at the start.
        final cap = stroke / size.width * 1.4;
        paint.shader = SweepGradient(
          endAngle: min(2 * pi, 2 * pi * value + cap * 2),
          colors: [color, Color.lerp(color, const Color(0xFF9A6BFF), 0.6)!],
          transform: GradientRotation(-pi / 2 - cap),
        ).createShader(rect);
      }
      canvas.drawArc(
        rect,
        -pi / 2,
        2 * pi * value,
        false,
        paint..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color || old.track != track;
}

/// Values over time as a line with its last point marked.
class TrendLine extends StatelessWidget {
  const TrendLine({
    super.key,
    required this.points,
    required this.label,
    this.target,
    this.color,
    this.height = 160,
    this.semantics,
  });

  /// Date and value, oldest first; at least one.
  final List<(DateTime, double)> points;
  final String Function(double) label;
  final double? target;
  final Color? color;
  final double height;
  final String? semantics;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: semantics,
    child: CustomPaint(
      size: Size(double.infinity, height),
      painter: _TrendPainter(this, context.colors),
    ),
  );
}

class _TrendPainter extends CustomPainter {
  _TrendPainter(this.chart, this.colors);

  final TrendLine chart;
  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final color = chart.color ?? c.chart;
    final points = chart.points;
    final values = [for (final p in points) p.$2, ?chart.target];
    var low = values.reduce(min);
    var high = values.reduce(max);
    // A few hundred grams must not look like a cliff.
    final room = max(1.0, (high - low) * 0.25);
    low -= room;
    high += room;
    const right = 44.0;
    final width = size.width - right;
    final first = points.first.$1;
    final span = max(1, points.last.$1.difference(first).inMinutes);
    Offset at((DateTime, double) p) => Offset(
      points.length == 1
          ? width
          : p.$1.difference(first).inMinutes / span * width,
      size.height * (1 - (p.$2 - low) / (high - low)),
    );
    void sideText(double value, Color color, int weight) {
      final t = TextPainter(
        text: TextSpan(
          text: chart.label(value),
          style: geist(12, weight, color: color),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final y = size.height * (1 - (value - low) / (high - low));
      t.paint(canvas, Offset(size.width - t.width, y - t.height / 2));
    }

    if (chart.target case final target?) {
      final y = size.height * (1 - (target - low) / (high - low));
      final dash = Paint()
        ..color = c.muted.withValues(alpha: 0.6)
        ..strokeWidth = 1.4;
      for (var x = 0.0; x < width; x += 7) {
        canvas.drawLine(Offset(x, y), Offset(x + 3.5, y), dash);
      }
      if ((at(points.last).dy - y).abs() > 16) sideText(target, c.muted, 500);
    }
    final line = Path()..moveTo(at(points.first).dx, at(points.first).dy);
    for (final p in points.skip(1)) {
      line.lineTo(at(p).dx, at(p).dy);
    }
    final end = at(points.last);
    if (points.length > 1) {
      canvas
        ..drawPath(
          Path.from(line)
            ..lineTo(end.dx, size.height)
            ..lineTo(at(points.first).dx, size.height)
            ..close(),
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                color.withValues(alpha: 0.24),
                color.withValues(alpha: 0),
              ],
            ).createShader(Offset.zero & size),
        )
        ..drawPath(
          line,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..strokeJoin = StrokeJoin.round
            ..color = color,
        );
    }
    canvas
      ..drawCircle(end, 7.5, Paint()..color = c.card)
      ..drawCircle(end, 5, Paint()..color = color);
    sideText(points.last.$2, c.ink, 600);
  }

  @override
  bool shouldRepaint(_TrendPainter old) => true;
}
