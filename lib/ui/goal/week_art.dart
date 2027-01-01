import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../data/activities.dart';
import '../../data/models.dart' show appNow;
import '../theme.dart';
import '../widgets/loop.dart';
import 'week_page.dart' show weekOf;

/// A week in which activities raise the goal one after the other.
class WeekArt extends StatelessWidget {
  const WeekArt({
    super.key,
    this.height = 92,
    this.usual = const Color(0x80FFFFFF),
    this.extra = Sea.ink,
    this.onExtra = const Color(0xFFFFFFFF),
    this.text = Sea.ink,
  });

  /// Of the tallest bar.
  final double height;
  final Color usual;
  final Color extra;
  final Color onExtra;
  final Color text;

  static const _days = [
    (0.36, ActivityKind.gym),
    (0.0, null),
    (0.27, ActivityKind.walk),
    (0.42, ActivityKind.run),
    (0.0, null),
    (0.36, ActivityKind.swim),
    (0.0, null),
  ];

  @override
  Widget build(BuildContext context) {
    final names = DateFormat('EEEEE', context.lang);
    final days = weekOf(appNow());
    return ExcludeSemantics(
      child: Loop(
        duration: const Duration(milliseconds: 5600),
        still: 0.7,
        builder: (context, t, _) => Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final (i, (share, kind)) in _days.indexed)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(
                    children: [
                      if (kind != null)
                        _Extra(
                          height: height * share,
                          grown: _grown(t, i),
                          kind: kind,
                          color: extra,
                          onColor: onExtra,
                        ),
                      Container(
                        height: height * 0.5,
                        decoration: BoxDecoration(
                          color: usual,
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        names.format(days[i]),
                        textScaler: TextScaler.noScaling,
                        style: geist(12, 600, color: text),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static double _grown(double t, int day) {
    final up = ((t - 0.04 - day * 0.05) / 0.13).clamp(0.0, 1.0);
    final down = ((t - 0.93) / 0.07).clamp(0.0, 1.0);
    return Curves.easeOutBack.transform(up) *
        (1 - Curves.easeIn.transform(down));
  }
}

class _Extra extends StatelessWidget {
  const _Extra({
    required this.height,
    required this.grown,
    required this.kind,
    required this.color,
    required this.onColor,
  });

  final double height;
  final double grown;
  final ActivityKind kind;
  final Color color;
  final Color onColor;

  @override
  Widget build(BuildContext context) => SizedBox(
    // Leaves room for the little it overshoots.
    height: height * 1.12 + 3,
    child: Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: height * grown,
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 3),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(9),
        ),
        child: OverflowBox(
          minHeight: height,
          maxHeight: height,
          child: Opacity(
            opacity: grown.clamp(0.0, 1.0),
            child: Icon(kind.icon, size: 17, color: onColor),
          ),
        ),
      ),
    ),
  );
}
