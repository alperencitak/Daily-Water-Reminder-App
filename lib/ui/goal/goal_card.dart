import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/activities.dart';
import '../../l10n/app_localizations.dart';
import '../../modules/module_state.dart';
import '../../state/app_state.dart';
import '../../state/premium_state.dart';
import '../../state/weather_state.dart';
import '../icons.dart';
import '../kit.dart';
import '../log_drink.dart';
import '../theme.dart';
import 'once_sheet.dart';
import 'week_page.dart';

/// What today's goal is made of, and a way to raise it.
class GoalCard extends StatelessWidget {
  const GoalCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final lang = l10n.localeName;
    final state = context.watch<AppState>();
    final volume = volumeOf(context);
    final plus = context.select<PremiumState, bool>((p) => p.isPlus);
    final today = state.today;
    final skipped = [
      for (final a in state.settings.activitiesOn(today.date))
        if (today.skipped.contains(a.id)) a,
    ];
    final plain = today.extras.isEmpty && skipped.isEmpty;
    final wanted = today.extras.fold(0, (sum, e) => sum + e.ml);

    String details(GoalExtra e) => switch (e.source) {
      ExtraSource.steps => l10n.stepsCount(
        context.watch<ModuleState>().stepsToday.steps,
      ),
      ExtraSource.weather => switch (context.watch<WeatherState>().forecast) {
        null => '',
        final f => l10n.heatToday('${f.maxCelsius.round()}'),
      },
      final source => [
        source == ExtraSource.planned ? l10n.extraPlanned : l10n.extraOnce,
        if (e.minutes > 0) l10n.durationMinutes(e.minutes),
      ].join(', '),
    };

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardTitle(
            l10n.goalToday,
            subtitle: plain ? l10n.goalHint : null,
            trailing: Text(
              volume(today.goalMl),
              style: geist(17, 600, color: c.ink, tabular: true),
            ),
          ),
          if (!plain) ...[
            const SizedBox(height: 8),
            _Part(
              icon: AppIcons.droplet,
              title: l10n.goalUsual,
              amount: volume(today.baseGoalMl),
            ),
            for (final e in today.extras)
              _Part(
                icon: switch (e.source) {
                  ExtraSource.steps => AppIcons.footprints,
                  ExtraSource.weather => AppIcons.thermometerSun,
                  _ => e.kind?.icon ?? AppIcons.activity,
                },
                title: switch (e.source) {
                  ExtraSource.steps => l10n.extraSteps,
                  ExtraSource.weather => l10n.extraHeat,
                  _ => e.kind?.title.of(lang) ?? '',
                },
                details: details(e),
                amount: '+${volume(e.ml)}',
                onRemove:
                    e.source == ExtraSource.planned ||
                        e.source == ExtraSource.once
                    ? () => state.removeExtra(e)
                    : null,
              ),
            for (final a in skipped)
              _Part(
                icon: a.kind.icon,
                title: a.kind.title.of(lang),
                details: l10n.extraSkipped,
                faded: true,
                onRestore: () => state.unskip(a.id),
              ),
            if (wanted > today.extraMl)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  l10n.goalCapped(volume(today.extraMl)),
                  style: geist(14, 400, color: c.muted, height: 1.4),
                ),
              ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SoftButton(
                  icon: AppIcons.plus,
                  label: l10n.goalAdd,
                  expand: true,
                  onTap: () => showOnceSheet(context),
                ),
              ),
              // Everyone else has the banner above this card.
              if (plus) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: SoftButton(
                    icon: AppIcons.calendarRange,
                    label: l10n.weekPlan,
                    expand: true,
                    onTap: () => openWeekPlan(context),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _Part extends StatelessWidget {
  const _Part({
    required this.icon,
    required this.title,
    this.details,
    this.amount,
    this.faded = false,
    this.onRemove,
    this.onRestore,
  });

  final IconData icon;
  final String title;
  final String? details;
  final String? amount;
  final bool faded;
  final VoidCallback? onRemove;
  final VoidCallback? onRestore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        children: [
          Icon(icon, size: 20, color: faded ? c.muted : c.accent),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: geist(15, 500, color: faded ? c.muted : c.ink),
                ),
                if (details case final text? when text.isNotEmpty)
                  Text(text, style: geist(13, 400, color: c.muted)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (amount != null)
            Text(amount!, style: geist(15, 600, color: c.ink, tabular: true)),
          if (onRemove != null)
            Pressable(
              label: '${l10n.removeLabel}, $title',
              onTap: onRemove,
              child: SizedBox(
                width: 36,
                height: 44,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Icon(AppIcons.close, size: 17, color: c.muted),
                ),
              ),
            ),
          if (onRestore != null)
            TextButton(onPressed: onRestore, child: Text(l10n.undo)),
        ],
      ),
    );
  }
}
