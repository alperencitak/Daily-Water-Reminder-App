import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../bob/bob_perch.dart';
import '../kit.dart';
import '../theme.dart';
import '../widgets/shine.dart';
import 'week_art.dart';
import 'week_page.dart';

/// Invites people without Plus to plan their week. The page behind it lets them
/// try everything first.
class PlanCard extends StatelessWidget {
  const PlanCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final planned = context.select<AppState, bool>(
      (s) => s.settings.week.isNotEmpty,
    );
    return Pressable(
      scale: 0.975,
      onTap: () => openWeekPlan(context),
      child: PerchedBob(
        Perch.lie,
        right: 14,
        child: Shine(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const WeekArt(height: 112),
                const SizedBox(height: 16),
                Text(
                  planned ? l10n.planCardReady : l10n.planCardTitle,
                  style: geist(25, 650, color: Sea.ink, height: 1.12),
                ),
                const SizedBox(height: 7),
                Text(
                  l10n.planCardBody,
                  style: geist(15.5, 500, color: Sea.ink, height: 1.38),
                ),
                const SizedBox(height: 18),
                InvitingButton(
                  planned ? l10n.planCardOpen : l10n.planCardButton,
                  dark: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
