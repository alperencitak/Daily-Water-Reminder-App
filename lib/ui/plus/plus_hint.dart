import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../kit.dart';
import '../theme.dart';
import 'paywall_screen.dart';

/// Says what the free version leaves out here, and leads to Plus.
class PlusHint extends StatelessWidget {
  const PlusHint(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(20, 16, 14, 16),
      onTap: () => openPaywall(context),
      child: Row(
        children: [
          Expanded(
            child: Text(text, style: geist(15, 400, color: c.ink, height: 1.4)),
          ),
          const SizedBox(width: 14),
          SoftButton(
            label: AppLocalizations.of(context).unlockPlus,
            color: c.accent.withValues(alpha: 0.13),
            onColor: c.accent,
            onTap: () => openPaywall(context),
          ),
        ],
      ),
    );
  }
}
