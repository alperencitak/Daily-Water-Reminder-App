import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../content/format.dart';
import '../data/models.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import 'icons.dart';
import 'kit.dart';

/// Amounts in the user's unit and language. Doesn't listen: the pages that show
/// amounts already follow [AppState].
Volume volumeOf(BuildContext context) => Volume(
  context.read<AppState>().settings.unit,
  Localizations.localeOf(context).languageCode,
);

/// Logs a drink from anywhere in the app: haptics, undo, and a word of caution
/// when it is getting too much at once.
Future<void> logDrink(BuildContext context, int ml, {DateTime? at}) async {
  final state = context.read<AppState>();
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final volume = volumeOf(context);
  final before = state.today.mlInLastHour(appNow());
  HapticFeedback.mediumImpact();
  final entry = await state.addDrink(ml, at: at);
  showUndo(
    messenger,
    l10n,
    l10n.added(volume(ml)),
    () => state.removeEntry(entry),
  );
  final after = state.today.mlInLastHour(appNow());
  if (before <= maxHourlyMl && after > maxHourlyMl && context.mounted) {
    messenger.hideCurrentSnackBar();
    await _slowDown(context);
  }
}

Future<void> deleteDrink(BuildContext context, DrinkEntry entry) async {
  final state = context.read<AppState>();
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  await state.removeEntry(entry);
  showUndo(messenger, l10n, l10n.entryDeleted, () => state.restoreEntry(entry));
}

void showUndo(
  ScaffoldMessengerState messenger,
  AppLocalizations l10n,
  String text,
  VoidCallback undo,
) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(
      content: Text(text),
      duration: const Duration(seconds: 4),
      persist: false,
      action: SnackBarAction(label: l10n.undo, onPressed: undo),
    ),
  );

void showNote(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), duration: const Duration(seconds: 4)),
      );

Future<void> _slowDown(BuildContext context) =>
    openSheet<void>(context, (context) {
      final l10n = AppLocalizations.of(context);
      return Column(
        children: [
          const IconTile(AppIcons.gauge, size: 56),
          const SizedBox(height: 16),
          SheetHeader(l10n.slowDownTitle, body: l10n.slowDownBody),
          const SizedBox(height: 24),
          PrimaryButton(label: l10n.ok, onTap: () => Navigator.pop(context)),
        ],
      );
    });
