import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../modules/module.dart';
import '../../modules/module_state.dart';
import '../../services/native_bridge.dart';
import '../../state/analysis_state.dart';
import '../../state/app_state.dart';
import '../../state/premium_state.dart';
import '../features/module_tile.dart';
import '../goal/goal_card.dart';
import '../icons.dart';
import '../insight_row.dart';
import '../kit.dart';
import '../log_drink.dart';
import '../plus/adaptive_goal_banner.dart';
import '../tank/tank_card.dart';
import '../theme.dart';
import '../widgets/streak_flame.dart';
import '../widgets/glass_icon.dart';
import 'amount_sheet.dart';
import 'flow_chart.dart';
import 'reminder_card.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.onOpenFeatures,
    required this.onOpenAnalysis,
  });

  final VoidCallback onOpenFeatures;
  final VoidCallback onOpenAnalysis;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    final plus = context.select<PremiumState, bool>((p) => p.isPlus);
    final insight = context.watch<AnalysisState>().insights.firstOrNull;
    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxPageWidth),
          child: ListView(
            key: const PageStorageKey('today'),
            padding: tabPadding(context),
            children: [
              _Header(onStreak: onOpenAnalysis),
              if (!state.notificationsAllowed &&
                  state.settings.remindersEnabled) ...[
                const _NotificationsOff(),
                const SizedBox(height: 12),
              ],
              const TankCard(),
              const SizedBox(height: 14),
              const _QuickAdd(),
              const SizedBox(height: 14),
              const ReminderCard(),
              const SizedBox(height: 12),
              if (!plus) ...[
                // Room for Bob, who holds on to its corner.
                const SizedBox(height: 48),
                const AdaptiveGoalBanner(),
                const SizedBox(height: 12),
              ],
              const GoalCard(),
              const _Modules(),
              GroupTitle(l10n.flowTitle),
              const _Flow(),
              if (insight != null) ...[
                const SizedBox(height: 12),
                SurfaceCard(child: InsightRow(insight)),
              ],
              GroupTitle(l10n.logTitle),
              const _Log(),
              if (context.select<ModuleState, bool>(
                (m) => m.data.enabled.isEmpty,
              )) ...[
                const SizedBox(height: 12),
                _MoreFeatures(onTap: onOpenFeatures),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onStreak});

  final VoidCallback onStreak;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final now = appNow();
    final greeting = switch (now.hour) {
      >= 5 && < 12 => l10n.greetMorning,
      >= 12 && < 18 => l10n.greetAfternoon,
      >= 18 && < 23 => l10n.greetEvening,
      _ => l10n.greetNight,
    };
    final name = state.settings.name.trim();
    final streak = state.stats.currentStreak;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 14, 0, 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat.MMMMEEEEd(l10n.localeName).format(now),
                  style: geist(14, 500, color: c.muted),
                ),
                const SizedBox(height: 3),
                Semantics(
                  header: true,
                  child: Text(
                    name.isEmpty ? greeting : '$greeting, $name',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: geist(27, 600, color: c.ink, height: 1.15),
                  ),
                ),
              ],
            ),
          ),
          if (streak > 0) ...[
            const SizedBox(width: 12),
            Pressable(
              label: l10n.streakDays(streak),
              onTap: onStreak,
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: context.isDark
                        ? const [Color(0xFF3A2620), Color(0xFF45301A)]
                        : const [Color(0xFFFFEFE2), Color(0xFFFFE7B8)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const StreakFlame(size: 23),
                    const SizedBox(width: 6),
                    Text(
                      '$streak',
                      style: geist(17, 600, color: c.ink, tabular: true),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NotificationsOff extends StatelessWidget {
  const _NotificationsOff();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      onTap: () async {
        final state = context.read<AppState>();
        if (!await state.requestNotificationPermission()) {
          await openNotificationSettings();
        }
      },
      child: Row(
        children: [
          Icon(AppIcons.bellOff, size: 20, color: context.colors.warning),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              l10n.notificationsBlocked,
              style: geist(15, 500, color: context.colors.ink, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAdd extends StatelessWidget {
  const _QuickAdd();

  Future<void> _custom(BuildContext context, int ml) async {
    final portion = await showAmountSheet(context, ml: ml);
    if (portion == null || !context.mounted) return;
    await logDrink(context, portion.ml, at: portion.time);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.select<AppState, AppSettings>((s) => s.settings);
    final l10n = AppLocalizations.of(context);
    final volume = volumeOf(context);
    final cup = settings.cupMl;
    final others = volume.presets.where((ml) => ml != cup).take(3).toList();
    return Column(
      children: [
        Pressable(
          label: l10n.addAmount(volume(cup)),
          onTap: () => logDrink(context, cup),
          scale: 0.98,
          child: Container(
            constraints: const BoxConstraints(minHeight: 66),
            decoration: BoxDecoration(
              gradient: Sea.line,
              borderRadius: BorderRadius.circular(22),
              boxShadow: Sea.glow,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GlassIcon(cup, size: 30, color: Sea.ink),
                const SizedBox(width: 12),
                Text(
                  '+${volume(cup)}',
                  style: geist(23, 600, color: Sea.ink, tabular: true),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final ml in others) ...[
              Expanded(
                child: _Chip(
                  ml: ml,
                  text: volume.number(ml),
                  label: l10n.addAmount(volume(ml)),
                  onTap: () => logDrink(context, ml),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: _Chip(
                icon: AppIcons.slidersHorizontal,
                label: l10n.customAmount,
                onTap: () => _custom(context, cup),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    this.ml = 0,
    this.text,
    this.icon,
    required this.label,
    required this.onTap,
  });

  final int ml;
  final String? text;
  final IconData? icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      label: label,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(18),
        ),
        child: icon != null
            ? Icon(icon, size: 20, color: c.ink)
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: [
                    GlassIcon(ml, size: 24, color: c.accent),
                    const SizedBox(width: 6),
                    Text(
                      text!,
                      style: geist(17, 600, color: c.ink, tabular: true),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

/// What the switched-on extras have to show today.
class _Modules extends StatelessWidget {
  const _Modules();

  @override
  Widget build(BuildContext context) {
    final enabled = context.select<ModuleState, List<Module>>(
      (m) => m.data.enabled,
    );
    if (enabled.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupTitle(AppLocalizations.of(context).navFeatures),
        ModuleTiles(enabled),
      ],
    );
  }
}

class _Flow extends StatelessWidget {
  const _Flow();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FlowChart(
            day: state.today,
            settings: state.settings,
            volume: volumeOf(context),
            now: appNow(),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 18,
            runSpacing: 4,
            children: [
              LegendKey(color: c.chart, label: l10n.flowDrunk),
              LegendKey(color: c.muted, label: l10n.flowPace, dashed: true),
            ],
          ),
        ],
      ),
    );
  }
}

class LegendKey extends StatelessWidget {
  const LegendKey({
    super.key,
    required this.color,
    required this.label,
    this.dashed = false,
  });

  final Color color;
  final String label;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    Widget dash(double w) => Container(
      width: w,
      height: 3,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (dashed) ...[
          dash(5),
          const SizedBox(width: 3),
          dash(5),
          const SizedBox(width: 3),
          dash(5),
        ] else
          dash(18),
        const SizedBox(width: 8),
        Text(label, style: geist(13, 400, color: context.colors.muted)),
      ],
    );
  }
}

class _Log extends StatelessWidget {
  const _Log();

  @override
  Widget build(BuildContext context) {
    final day = context.select<AppState, DayLog>((s) => s.today);
    if (day.entries.isEmpty) {
      return SurfaceCard(
        child: Text(
          AppLocalizations.of(context).noEntriesYet,
          style: geist(15, 400, color: context.colors.muted, height: 1.4),
        ),
      );
    }
    return EntryList(day);
  }
}

/// Drinks of one day, latest first. Tap one to change it.
class EntryList extends StatelessWidget {
  const EntryList(this.day, {super.key});

  final DayLog day;

  Future<void> _edit(BuildContext context, DrinkEntry entry) async {
    final state = context.read<AppState>();
    final portion = await showAmountSheet(
      context,
      ml: entry.ml,
      day: day.date,
      entry: entry,
    );
    if (portion == null || !context.mounted) return;
    if (portion.delete) {
      await deleteDrink(context, entry);
    } else if (portion.ml != entry.ml || portion.time != entry.time) {
      await state.removeEntry(entry);
      await state.addDrink(portion.ml, at: portion.time);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final volume = volumeOf(context);
    return RowsCard(
      children: [
        for (final entry in day.entries.reversed)
          ListRow(
            icon: AppIcons.droplet,
            iconColor: c.accent,
            title: volume(entry.ml),
            value: TimeOfDay.fromDateTime(entry.time).format(context),
            onTap: () => _edit(context, entry),
          ),
      ],
    );
  }
}

class _MoreFeatures extends StatelessWidget {
  const _MoreFeatures({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SurfaceCard(
      onTap: onTap,
      child: Row(
        children: [
          const IconTile(AppIcons.layoutGrid),
          const SizedBox(width: 14),
          Expanded(child: CardTitle(l10n.moreTitle, subtitle: l10n.moreBody)),
          Icon(AppIcons.chevronRight, size: 18, color: context.colors.muted),
        ],
      ),
    );
  }
}
