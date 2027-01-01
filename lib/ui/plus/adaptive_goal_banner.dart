import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../bob/bob_perch.dart';
import '../goal/week_art.dart';
import '../icons.dart';
import '../kit.dart';
import '../theme.dart';
import '../widgets/aurora.dart';
import '../widgets/shine.dart';
import 'paywall_screen.dart';

/// What the weekly plan, the weather and steps do for the goal. Leads to Plus.
class AdaptiveGoalBanner extends StatelessWidget {
  const AdaptiveGoalBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Pressable(
      scale: 0.985,
      onTap: () => openPaywall(context, PlusTopic.adaptiveGoal),
      child: PerchedBob(
        Perch.hug,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: Sea.glow,
          ),
          child: Aurora(
            padding: EdgeInsets.zero,
            child: Stack(
              children: [
                const Positioned.fill(child: Glint(strength: 0.2)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const PlusTag(),
                      const SizedBox(height: 11),
                      Text(
                        l10n.adaptiveTitle,
                        style: geist(25, 650, color: onAurora, height: 1.12),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        l10n.adaptiveBody,
                        style: geist(15, 450, color: onAuroraSoft, height: 1.4),
                      ),
                      const SizedBox(height: 14),
                      const WeekArt(
                        height: 100,
                        usual: Color(0x3DFFFFFF),
                        extra: Colors.white,
                        onExtra: Sea.ink,
                        text: onAuroraSoft,
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _Part(AppIcons.calendarRange, l10n.weekPlan),
                          _Part(AppIcons.thermometerSun, l10n.adaptiveWeather),
                          _Part(AppIcons.footprints, l10n.adaptiveSteps),
                        ],
                      ),
                      const SizedBox(height: 18),
                      InvitingButton(l10n.adaptiveButton),
                    ],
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

class _Part extends StatelessWidget {
  const _Part(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(9, 6, 10, 6),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(11),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: Colors.white),
        const SizedBox(width: 6),
        Flexible(
          child: Text(text, style: geist(12.5, 600, color: Colors.white)),
        ),
      ],
    ),
  );
}
