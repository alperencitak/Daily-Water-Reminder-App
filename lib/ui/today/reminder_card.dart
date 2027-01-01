import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../icons.dart';
import '../kit.dart';
import '../settings/reminders_page.dart';
import '../theme.dart';

/// When the next reminder comes, and a way to have some peace.
class ReminderCard extends StatelessWidget {
  const ReminderCard({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final settings = state.settings;
    final now = appNow();
    final next = state.nextReminder;
    String at(DateTime t) => TimeOfDay.fromDateTime(t).format(context);

    final paused = settings.isPaused(now);
    final (icon, title, subtitle) = !settings.remindersEnabled
        ? (AppIcons.bellOff, l10n.remindersOff, l10n.remindersOffBody)
        : paused
        ? (
            AppIcons.pause,
            l10n.remindersPaused,
            dateOnly(settings.pausedUntil!) == dateOnly(now)
                ? l10n.pausedUntil(at(settings.pausedUntil!))
                : l10n.pausedUntilTomorrow,
          )
        : next == null || dateOnly(next) != dateOnly(now)
        ? (
            AppIcons.moon,
            l10n.remindersDone,
            next == null ? l10n.remindersDoneBody : l10n.nextTomorrow(at(next)),
          )
        : (
            AppIcons.bell,
            l10n.nextReminder(at(next)),
            settings.followsPlan
                ? l10n.reminderByPlan
                : l10n.reminderEvery(settings.effectiveIntervalMinutes),
          );
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
      onTap: () => openPage<void>(context, const RemindersPage()),
      child: Row(
        children: [
          IconTile(icon, color: paused ? c.warning : null),
          const SizedBox(width: 14),
          Expanded(child: CardTitle(title, subtitle: subtitle)),
          if (settings.remindersEnabled)
            CircleButton(
              icon: paused ? AppIcons.play : AppIcons.pause,
              label: paused ? l10n.resume : l10n.pauseTitle,
              color: Colors.transparent,
              onColor: c.muted,
              onTap: () => paused
                  ? state.updateSettings(
                      settings.copyWith(pausedUntil: () => null),
                    )
                  : showPauseSheet(context),
            ),
        ],
      ),
    );
  }
}

Future<void> showPauseSheet(BuildContext context) =>
    openSheet<void>(context, (context) {
      final l10n = AppLocalizations.of(context);
      final state = context.read<AppState>();
      final now = appNow();
      final settings = state.settings;
      final tomorrow = DateTime(
        now.year,
        now.month,
        now.day + 1,
        0,
        settings.wakeMinutes,
      );
      void until(DateTime t) {
        state.updateSettings(settings.copyWith(pausedUntil: () => t));
        Navigator.pop(context);
      }

      return Column(
        children: [
          SheetHeader(l10n.pauseTitle, body: l10n.pauseBody),
          const SizedBox(height: 18),
          for (final (label, time) in [
            (l10n.pauseHours(1), now.add(const Duration(hours: 1))),
            (l10n.pauseHours(3), now.add(const Duration(hours: 3))),
            (l10n.pauseTomorrow, tomorrow),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SoftButton(
                label: label,
                expand: true,
                onTap: () => until(time),
              ),
            ),
        ],
      );
    });
