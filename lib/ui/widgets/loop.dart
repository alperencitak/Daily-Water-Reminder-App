import 'package:flutter/widgets.dart';

import '../theme.dart';

/// Rebuilds [builder] with a value that runs from 0 to 1 again and again. Stands
/// at [still] for people who asked their phone for less motion.
class Loop extends StatefulWidget {
  const Loop({
    super.key,
    required this.duration,
    required this.builder,
    this.still = 0.5,
    this.child,
  });

  final Duration duration;
  final ValueWidgetBuilder<double> builder;
  final double still;

  /// The part that doesn't change.
  final Widget? child;

  @override
  State<Loop> createState() => _LoopState();
}

class _LoopState extends State<Loop> with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _clock.value = widget.still;
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(
      animation: _clock,
      builder: (context, child) => widget.builder(context, _clock.value, child),
      child: widget.child,
    ),
  );
}
