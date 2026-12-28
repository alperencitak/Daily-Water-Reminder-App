import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../content/format.dart';
import '../../data/models.dart';
import '../../data/pace.dart';
import '../theme.dart';

/// Water over the day as steps, against the even pace that reaches the goal.
/// Touch it to read any moment.
class FlowChart extends StatefulWidget {
  const FlowChart({
    super.key,
    required this.day,
    required this.settings,
    required this.volume,
    this.now,
    this.height = 150,
  });

  final DayLog day;
  final AppSettings settings;
  final Volume volume;

  /// Ends the line here; null for a finished day.
  final DateTime? now;
  final double height;

  @override
  State<FlowChart> createState() => _FlowChartState();
}

class _FlowChartState extends State<FlowChart> {
  double? _touch;

  void _set(double? x) => setState(() => _touch = x);

  @override
  Widget build(BuildContext context) {
    final day = widget.day;
    return Semantics(
      image: true,
      label: '${widget.volume(day.totalMl)} / ${widget.volume(day.goalMl)}',
      child: LayoutBuilder(
        builder: (context, box) => GestureDetector(
          onTapDown: (d) {
            HapticFeedback.selectionClick();
            _set(d.localPosition.dx);
          },
          onTapUp: (_) => _set(null),
          onTapCancel: () => _set(null),
          onHorizontalDragStart: (d) => _set(d.localPosition.dx),
          onHorizontalDragUpdate: (d) => _set(d.localPosition.dx),
          onHorizontalDragEnd: (_) => _set(null),
          onHorizontalDragCancel: () => _set(null),
          child: CustomPaint(
            size: Size(box.maxWidth, widget.height),
            painter: _FlowPainter(
              day: day,
              settings: widget.settings,
              volume: widget.volume,
              now: widget.now,
              touch: _touch,
              colors: context.colors,
              dark: context.isDark,
            ),
          ),
        ),
      ),
    );
  }
}

class _FlowPainter extends CustomPainter {
  _FlowPainter({
    required this.day,
    required this.settings,
    required this.volume,
    required this.now,
    required this.touch,
    required this.colors,
    required this.dark,
  });

  final DayLog day;
  final AppSettings settings;
  final Volume volume;
  final DateTime? now;
  final double? touch;
  final AppColors colors;
  final bool dark;

  static double _minutes(DateTime t) => t.hour * 60.0 + t.minute;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    // Waking hours, stretched when something was logged outside of them.
    var from = settings.wakeMinutes.toDouble();
    var to = min(24 * 60.0, from + settings.activeMinutes);
    for (final e in day.entries) {
      from = min(from, _minutes(e.time));
      to = max(to, _minutes(e.time));
    }
    from = (from / 60).floor() * 60;
    to = (to / 60).ceil() * 60;
    if (to - from < 120) to = from + 120;

    const bottom = 24.0;
    const top = 8.0;
    final h = size.height - bottom - top;
    final peak = max(day.goalMl, day.totalMl) * 1.06;
    double x(double m) => (m - from) / (to - from) * size.width;
    double y(num ml) => top + h * (1 - ml / peak);

    TextPainter label(String s, {Color? color, int weight = 500}) =>
        TextPainter(
          text: TextSpan(
            text: s,
            style: geist(12, weight, color: color ?? c.muted),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

    // Base line and hours.
    canvas.drawLine(
      Offset(0, y(0)),
      Offset(size.width, y(0)),
      Paint()
        ..color = c.line
        ..strokeWidth = 1,
    );
    final hours = (to - from) / 60;
    final every = hours <= 8 ? 2 : (hours <= 16 ? 4 : 6);
    for (var hour = (from / 60).ceil(); hour * 60 <= to; hour++) {
      if ((hour - (from / 60).ceil()) % every != 0) continue;
      final t = label('${(hour % 24).toString().padLeft(2, '0')}:00');
      final left = (x(hour * 60.0) - t.width / 2).clamp(
        0.0,
        size.width - t.width,
      );
      t.paint(canvas, Offset(left, size.height - t.height));
    }

    // Even pace, dashed.
    final dash = Paint()
      ..color = c.muted.withValues(alpha: 0.55)
      ..strokeWidth = 1.5;
    final midnight = day.date;
    double paceAt(double m) =>
        day.goalMl *
        paceShare(settings, midnight.add(Duration(minutes: m.round())));
    for (var px = 0.0; px < size.width; px += 7) {
      double m(double at) => from + at / size.width * (to - from);
      canvas.drawLine(
        Offset(px, y(paceAt(m(px)))),
        Offset(px + 3.5, y(paceAt(m(px + 3.5)))),
        dash,
      );
    }

    // What was drunk.
    final end = now == null ? to : _minutes(now!).clamp(from, to);
    final line = Path()..moveTo(x(from), y(0));
    var sum = 0;
    for (final e in day.entries) {
      final at = x(_minutes(e.time));
      line.lineTo(at, y(sum));
      sum += e.ml;
      line.lineTo(at, y(sum));
    }
    line.lineTo(x(end), y(sum));
    final area = Path.from(line)
      ..lineTo(x(end), y(0))
      ..close();
    canvas
      ..drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              c.chart.withValues(alpha: dark ? 0.42 : 0.26),
              c.chart.withValues(alpha: 0.02),
            ],
          ).createShader(Rect.fromLTWH(0, y(sum), size.width, h)),
      )
      ..drawPath(
        line,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeJoin = StrokeJoin.round
          ..shader = NightSky.line.createShader(
            Rect.fromLTRB(0, 0, max(1, x(end)), size.height),
          ),
      );
    if (now != null) {
      canvas
        ..drawCircle(Offset(x(end), y(sum)), 7, Paint()..color = c.card)
        ..drawCircle(
          Offset(x(end), y(sum)),
          4.5,
          Paint()..color = NightSky.line.colors.last,
        );
    }

    final at = touch;
    if (at == null) return;
    final m = (from + (at / size.width).clamp(0.0, 1.0) * (to - from)).clamp(
      from,
      end,
    );
    final had = day.entries
        .where((e) => _minutes(e.time) <= m)
        .fold(0, (s, e) => s + e.ml);
    final px = x(m);
    canvas
      ..drawLine(
        Offset(px, top),
        Offset(px, y(0)),
        Paint()
          ..color = c.ink.withValues(alpha: 0.35)
          ..strokeWidth = 1,
      )
      ..drawCircle(Offset(px, y(had)), 7, Paint()..color = c.card)
      ..drawCircle(Offset(px, y(had)), 4.5, Paint()..color = c.ink);
    final clock =
        '${(m ~/ 60 % 24).toString().padLeft(2, '0')}:${(m % 60).floor().toString().padLeft(2, '0')}';
    final tip = label('$clock   ${volume(had)}', color: c.card, weight: 600);
    final box = Rect.fromLTWH(
      (px - tip.width / 2 - 10).clamp(0.0, size.width - tip.width - 20),
      0,
      tip.width + 20,
      tip.height + 12,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(9)),
      Paint()..color = c.ink,
    );
    tip.paint(canvas, box.topLeft + const Offset(10, 6));
  }

  @override
  bool shouldRepaint(_FlowPainter old) => true;
}
