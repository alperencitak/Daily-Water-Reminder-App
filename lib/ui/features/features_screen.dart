import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../modules/module.dart';
import '../../modules/module_state.dart';
import '../../state/app_state.dart';
import '../../state/premium_state.dart';
import '../bob/bob_perch.dart';
import '../goal/plan_card.dart';
import '../goal/week_page.dart';
import '../icons.dart';
import '../kit.dart';
import '../log_drink.dart';
import '../theme.dart';
import '../widgets/aurora.dart';
import 'module_tile.dart';

/// Extras around the water. Everything is off until the user wants it.
class FeaturesScreen extends StatelessWidget {
  const FeaturesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget group(String title, List<Module> modules) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupTitle(title),
        for (final (i, m) in modules.indexed) ...[
          if (i > 0) const SizedBox(height: 10),
          _ModuleCard(m),
        ],
      ],
    );
    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxPageWidth),
          child: ListView(
            key: const PageStorageKey('features'),
            padding: tabPadding(context),
            children: [
              PageTitle(l10n.navFeatures, subtitle: l10n.featuresBody),
              // Room for Bob, who sleeps on the card.
              const SizedBox(height: 38),
              if (context.select<PremiumState, bool>((p) => p.isPlus))
                const _WeekCard()
              else
                const PlanCard(),
              group(l10n.featuresTrack, const [
                Module.steps,
                Module.weight,
                Module.vitamins,
                Module.fasting,
              ]),
              group(l10n.featuresBreaks, const [
                Module.move,
                Module.eyes,
                Module.breath,
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

/// The weekly plan at a glance.
class _WeekCard extends StatelessWidget {
  const _WeekCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.select<AppState, AppSettings>((s) => s.settings);
    final active = {for (final a in settings.week) ...a.days}.length;
    return Pressable(
      scale: 0.985,
      onTap: () => openWeekPlan(context),
      child: PerchedBob(
        Perch.lie,
        right: 14,
        child: Aurora(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.weekPlan,
                        style: geist(22, 600, color: onAurora),
                      ),
                    ),
                    const Icon(
                      AppIcons.chevronRight,
                      size: 20,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 5),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  active == 0
                      ? l10n.weekEmptyBody
                      : l10n.weekActiveDays(active),
                  style: geist(15, 400, color: onAuroraSoft, height: 1.4),
                ),
              ),
              const SizedBox(height: 20),
              WeekGoals(
                settings: settings,
                volume: volumeOf(context),
                height: 60,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModuleCard extends StatefulWidget {
  const _ModuleCard(this.module);

  final Module module;

  @override
  State<_ModuleCard> createState() => _ModuleCardState();
}

class _ModuleCardState extends State<_ModuleCard> {
  bool _busy = false;

  Module get module => widget.module;

  Future<void> _toggle(bool on) async {
    if (_busy) return;
    setState(() => _busy = true);
    final ok = await switchModule(context, module, on);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok && on) await openModule(context, module);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final on = context.select<ModuleState, bool>((s) => s.data.has(module));
    final lang = context.lang;
    final summary = on ? moduleSummary(context, module) : null;
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 15, 12, 15),
      onTap: () => on ? openModule(context, module) : _toggle(true),
      child: Row(
        children: [
          IconTile(module.icon, color: module.color, size: 46),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  module.title.of(lang),
                  style: geist(17, 600, color: c.ink),
                ),
                const SizedBox(height: 3),
                Text(
                  summary == null
                      ? module.tagline.of(lang)
                      : '${summary.value}  ·  ${summary.note}',
                  style: geist(
                    14,
                    summary == null ? 400 : 500,
                    color: summary == null
                        ? c.muted
                        : onTint(context, module.color),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            label: module.title.of(lang),
            child: Switch(value: on, onChanged: _toggle),
          ),
        ],
      ),
    );
  }
}
