import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../icons.dart';
import '../kit.dart';
import '../tank/live_tank.dart';
import '../theme.dart';

/// Shown once after the update from an earlier version.
Future<void> showNews(BuildContext context) =>
    openSheet<void>(context, (context) {
      final l10n = AppLocalizations.of(context);
      final c = context.colors;
      return Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: const SizedBox(
              height: 210,
              width: double.infinity,
              child: LiveTank(level: 0.86, waves: true),
            ),
          ),
          const SizedBox(height: 22),
          SheetHeader(l10n.newsTitle),
          const SizedBox(height: 14),
          for (final (icon, text) in [
            (AppIcons.smile, l10n.news1),
            (AppIcons.sparkles, l10n.news2),
            (AppIcons.calendarRange, l10n.news3),
            (AppIcons.layoutGrid, l10n.news4),
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, color: c.accent, size: 21),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Text(
                      text,
                      style: geist(16, 400, color: c.ink, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: l10n.newsButton,
            onTap: () => Navigator.pop(context),
          ),
        ],
      );
    });
