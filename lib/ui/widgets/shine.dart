import 'dart:math';

import 'package:flutter/widgets.dart';

import '../icons.dart';
import '../theme.dart';
import 'loop.dart';

/// Light blue in either theme, with a glint that passes over it now and then.
class Shine extends StatelessWidget {
  const Shine({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(28),
      boxShadow: Sea.glow,
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFA9E6FF), Color(0xFF66CBFB), Color(0xFF3FB4F5)],
          ),
        ),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topRight,
              radius: 1.1,
              colors: [Color(0x8CFFFFFF), Color(0x00FFFFFF)],
            ),
          ),
          child: Stack(
            children: [
              const Positioned.fill(child: Glint()),
              child,
            ],
          ),
        ),
      ),
    ),
  );
}

/// A band of light that crosses whatever is below it, then rests.
class Glint extends StatelessWidget {
  const Glint({
    super.key,
    this.every = const Duration(seconds: 6),
    this.strength = 0.45,
  });

  final Duration every;
  final double strength;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Loop(
      duration: every,
      still: 1,
      builder: (_, t, _) =>
          CustomPaint(size: Size.infinite, painter: _GlintPainter(t, strength)),
    ),
  );
}

class _GlintPainter extends CustomPainter {
  _GlintPainter(this.t, this.strength);

  final double t;
  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    // It takes the first quarter of every round.
    if (t >= 0.25) return;
    final width = size.width * 0.32;
    final x =
        -width * 2 +
        (size.width + width * 4) * Curves.easeInOut.transform(t * 4);
    const clear = Color(0x00FFFFFF);
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(x, size.height / 2)
      ..rotate(pi / 9)
      ..drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: width,
          height: size.height * 2.4,
        ),
        Paint()
          ..shader = LinearGradient(
            colors: [
              clear,
              clear.withValues(alpha: strength),
              clear,
            ],
          ).createShader(Rect.fromLTWH(-width / 2, 0, width, 1)),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_GlintPainter old) => (old.t < 0.25 || t < 0.25);
}

/// Looks like a button that wants to be pressed: a ring runs off its edge and the
/// arrow nudges forward. The card around it takes the tap.
class InvitingButton extends StatelessWidget {
  const InvitingButton(this.label, {super.key, this.dark = false});

  final String label;

  /// Stands out more on a light card.
  final bool dark;

  static const _beat = Duration(milliseconds: 1900);

  @override
  Widget build(BuildContext context) => Loop(
    duration: _beat,
    still: 1,
    builder: (_, t, child) =>
        CustomPaint(painter: _RingPainter(t), child: child),
    child: Container(
      constraints: const BoxConstraints(minHeight: 56),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
      decoration: BoxDecoration(
        color: dark ? Sea.ink : const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33063A63),
            blurRadius: 18,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: geist(
                17,
                650,
                color: dark ? const Color(0xFFFFFFFF) : Sea.ink,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: Sea.line,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Loop(
              duration: _beat,
              still: 0,
              builder: (_, t, child) => Transform.translate(
                offset: Offset(4 * sin(pi * min(1, t * 2.4)), 0),
                child: child,
              ),
              child: const Icon(AppIcons.arrowRight, size: 20, color: Sea.ink),
            ),
          ),
        ],
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    for (final start in const [0.0, 0.22]) {
      final p = (t - start) / 0.6;
      if (p <= 0 || p >= 1) continue;
      final grow = 13 * Curves.easeOut.transform(p);
      canvas.drawRRect(
        RRect.fromRectAndRadius(box.inflate(grow), Radius.circular(20 + grow)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3 * (1 - p) + 0.5
          ..color = Color.fromRGBO(255, 255, 255, 0.85 * (1 - p)),
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.t != t;
}
