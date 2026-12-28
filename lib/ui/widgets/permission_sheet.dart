import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../icons.dart';
import '../kit.dart';
import '../theme.dart';

/// Explains why, once, before the system asks. Returns true if the user wants
/// notifications.
Future<bool> showPermissionSheet(BuildContext context) async =>
    await openSheet<bool>(context, (_) => const _PermissionSheet()) ?? false;

class _PermissionSheet extends StatelessWidget {
  const _PermissionSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    return Column(
      children: [
        const IconTile(AppIcons.bellRing, size: 60),
        const SizedBox(height: 18),
        SheetHeader(l10n.permissionTitle),
        const SizedBox(height: 16),
        for (final (icon, text) in [
          (AppIcons.clock, l10n.permBullet1),
          (AppIcons.bellMinus, l10n.permBullet2),
          (AppIcons.circleCheck, l10n.permBullet3),
        ])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Icon(icon, color: c.muted, size: 21),
                const SizedBox(width: 15),
                Expanded(
                  child: Text(
                    text,
                    style: geist(16, 400, color: c.ink, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 18),
        PrimaryButton(
          label: l10n.permissionAllow,
          onTap: () => Navigator.pop(context, true),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.notNow),
        ),
      ],
    );
  }
}
