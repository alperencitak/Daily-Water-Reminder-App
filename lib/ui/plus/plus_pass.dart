import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../theme.dart';
import '../widgets/glass_icon.dart';
import '../widgets/loop.dart';
import '../widgets/shine.dart';
import '../widgets/streak_flame.dart';

/// A card made out to the user, with their name and streak. Turns slowly in the
/// light.
class PlusPass extends StatelessWidget {
  const PlusPass({super.key, this.width = 296});

  final double width;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = context.select<AppState, String>(
      (s) => s.settings.name.trim(),
    );
    final streak = context.select<AppState, int>((s) => s.stats.currentStreak);
    Text text(
      String s,
      double size,
      int weight, [
      Color color = Colors.white,
    ]) => Text(
      s,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: geist(size, weight, color: color, height: 1.15),
    );
    return SizedBox(
      width: width,
      child: FittedBox(
        child: Loop(
          duration: const Duration(seconds: 7),
          still: 0.1,
          builder: (_, t, child) {
            final a = t * 2 * pi;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0011)
                ..rotateX(sin(a) * 0.09)
                ..rotateY(cos(a) * 0.16)
                ..rotateZ(-0.035),
              child: CustomPaint(painter: _GlowPainter(t), child: child),
            );
          },
          child: Container(
            width: 296,
            height: 178,
            clipBehavior: Clip.antiAlias,
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0x73FFFFFF), width: 1.2),
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF9FE6FF),
                  Color(0xFF38A9F0),
                  Color(0xFF0C67B4),
                  Color(0xFF0A3F75),
                ],
                stops: [0, 0.34, 0.72, 1],
              ),
            ),
            child: Stack(
              children: [
                const Positioned.fill(child: CustomPaint(painter: _Waves())),
                const Positioned.fill(
                  child: Glint(
                    every: Duration(milliseconds: 4200),
                    strength: 0.6,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                  child: MediaQuery.withNoTextScaling(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: text(l10n.plusName, 20, 700, Sea.ink),
                            ),
                            const GlassIcon(400, size: 34, color: Colors.white),
                          ],
                        ),
                        const Spacer(),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (name.isNotEmpty) ...[
                                    text(
                                      l10n.passYou,
                                      13,
                                      500,
                                      const Color(0xE6FFFFFF),
                                    ),
                                    const SizedBox(height: 2),
                                  ],
                                  text(
                                    name.isEmpty ? l10n.passYou : name,
                                    25,
                                    650,
                                  ),
                                ],
                              ),
                            ),
                            if (streak > 0) ...[
                              const SizedBox(width: 12),
                              const StreakFlame(size: 26),
                              const SizedBox(width: 5),
                              text('$streak', 23, 650),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlowPainter extends CustomPainter {
  _GlowPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final breath = 0.5 + 0.5 * sin(t * 4 * pi);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        (Offset.zero & size).translate(0, 12).deflate(6),
        const Radius.circular(24),
      ),
      Paint()
        ..color = Color.fromRGBO(69, 185, 247, 0.42 + 0.2 * breath)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26),
    );
  }

  @override
  bool shouldRepaint(_GlowPainter old) => old.t != t;
}

/// Fine lines like on a bank card.
class _Waves extends CustomPainter {
  const _Waves();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0x29FFFFFF);
    for (var i = 0; i < 9; i++) {
      final path = Path();
      for (var x = 0.0; x <= size.width; x += 6) {
        final u = x / size.width;
        final y =
            size.height * (0.42 + i * 0.075) +
            sin(u * 2 * pi + i * 0.22) * (22 - i * 1.4) -
            u * 34;
        x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_Waves old) => false;
}
