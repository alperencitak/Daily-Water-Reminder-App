import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../icons.dart';
import '../kit.dart';
import '../theme.dart';

/// Every language names itself; null is the language of the phone.
String languageName(AppLocalizations l10n, String? code) => switch (code) {
  'tr' => 'Türkçe',
  'en' => 'English',
  _ => l10n.languageSystem,
};

Future<void> showLanguageSheet(BuildContext context) =>
    openSheet<void>(context, (context) {
      final l10n = AppLocalizations.of(context);
      final c = context.colors;
      final state = context.watch<AppState>();
      final chosen = state.settings.language;
      return Column(
        children: [
          SheetHeader(l10n.languageTitle),
          const SizedBox(height: 10),
          for (final code in const [null, 'tr', 'en']) ...[
            if (code != null) Divider(height: 1, color: c.line),
            ListRow(
              title: languageName(l10n, code),
              trailing: SizedBox.square(
                dimension: 22,
                child: code == chosen
                    ? Icon(AppIcons.check, size: 20, color: c.accent)
                    : null,
              ),
              onTap: () {
                state.updateSettings(
                  state.settings.copyWith(language: () => code),
                );
                Navigator.pop(context);
              },
            ),
          ],
        ],
      );
    });
