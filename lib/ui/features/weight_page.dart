import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/goal.dart';
import '../../l10n/app_localizations.dart';
import '../../modules/module.dart';
import '../../modules/module_data.dart';
import '../../modules/module_state.dart';
import '../../state/app_state.dart';
import '../../state/premium_state.dart';
import '../charts.dart';
import '../icons.dart';
import '../kit.dart';
import '../log_drink.dart';
import '../number_sheet.dart';
import '../plus/plus_hint.dart';
import '../theme.dart';
import 'module_tile.dart' show decimal;

class WeightPage extends StatelessWidget {
  const WeightPage({super.key});

  Future<double?> _ask(BuildContext context, String title, double value) {
    final lang = context.lang;
    return showNumberSheet(
      context,
      title: title,
      value: value,
      min: 30,
      max: 220,
      step: 0.1,
      major: 10,
      unit: 'kg',
      format: (v) => decimal(v, lang),
      tick: (v) => '${v.round()}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final lang = l10n.localeName;
    final state = context.watch<ModuleState>();
    final data = state.data;
    final weights = data.weights;
    final last = weights.lastOrNull;
    final plus = context.select<PremiumState, bool>((p) => p.isPlus);
    String kg(double v) => '${decimal(v, lang)} kg';
    String signed(double v) =>
        v.abs() < 0.05 ? '0' : '${v > 0 ? '+' : '−'}${decimal(v.abs(), lang)}';

    double? since(int days) {
      if (last == null) return null;
      final from = last.date.subtract(Duration(days: days));
      final base = weights.where((w) => !w.date.isBefore(from)).firstOrNull;
      return base == null || base.date == last.date ? null : last.kg - base.kg;
    }

    Future<void> add() async {
      final value = await _ask(context, l10n.weightToday, last?.kg ?? 70);
      if (value != null) {
        await state.addWeight((value * 10).round() / 10);
      }
    }

    return SubPage(
      title: Module.weight.title.of(lang),
      bottom: PrimaryButton(
        icon: AppIcons.plus,
        label: l10n.weightAdd,
        onTap: add,
      ),
      children: [
        SurfaceCard(
          child: last == null
              ? CardTitle(l10n.weightNone, subtitle: l10n.weightNoneBody)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kg(last.kg),
                      style: geist(46, 600, color: c.ink, height: 1.1),
                    ),
                    Text(
                      DateFormat.MMMMEEEEd(lang).format(last.date),
                      style: geist(14, 400, color: c.muted),
                    ),
                    const SizedBox(height: 20),
                    if (plus) ...[
                      TrendLine(
                        points: [
                          for (final w in weights.skip(
                            weights.length > 90 ? weights.length - 90 : 0,
                          ))
                            (w.date, w.kg),
                        ],
                        label: (v) => decimal(v, lang),
                        target: data.targetKg,
                        color: Module.weight.color,
                        semantics:
                            '${Module.weight.title.of(lang)}: ${kg(last.kg)}',
                      ),
                      const SizedBox(height: 22),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: Stat(
                            value: switch (since(7)) {
                              null => '–',
                              final v => signed(v),
                            },
                            unit: 'kg',
                            label: l10n.last7Days,
                            size: 22,
                          ),
                        ),
                        if (plus)
                          Expanded(
                            child: Stat(
                              value: switch (since(30)) {
                                null => '–',
                                final v => signed(v),
                              },
                              unit: 'kg',
                              label: l10n.last30Days,
                              size: 22,
                            ),
                          ),
                        if (plus)
                          Expanded(
                            child: Stat(
                              value: switch (data.targetKg) {
                                null => '–',
                                final t => signed(t - last.kg),
                              },
                              unit: 'kg',
                              label: l10n.toTarget,
                              size: 22,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
        ),
        if (last != null) ...[const SizedBox(height: 12), _GoalHint(last.kg)],
        const SizedBox(height: 12),
        if (!plus)
          PlusHint(l10n.weightMore)
        else
          RowsCard(
            children: [
              ListRow(
                icon: AppIcons.target,
                title: l10n.weightTarget,
                value: data.targetKg == null ? l10n.notSet : kg(data.targetKg!),
                onTap: () async {
                  final value = await _ask(
                    context,
                    l10n.weightTarget,
                    data.targetKg ?? last?.kg ?? 70,
                  );
                  if (value != null) {
                    await state.setTargetKg((value * 10).round() / 10);
                  }
                },
              ),
            ],
          ),
        if (weights.length > 1) ...[
          GroupTitle(l10n.logTitlePlain),
          RowsCard(
            children: [
              for (final WeightEntry w in weights.reversed.take(plus ? 12 : 3))
                ListRow(
                  title: kg(w.kg),
                  value: DateFormat.MMMd(lang).format(w.date),
                  trailing: Pressable(
                    label: l10n.deleteLabel,
                    onTap: () => state.removeWeight(w),
                    child: SizedBox.square(
                      dimension: 40,
                      child: Icon(AppIcons.trash2, size: 18, color: c.muted),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Offers a new water goal when the weight has moved away from it.
class _GoalHint extends StatelessWidget {
  const _GoalHint(this.kg);

  final double kg;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AppState>();
    final settings = state.settings;
    final low = recommendedGoal(kg, Activity.calm);
    final high = recommendedGoal(kg, Activity.hard);
    final volume = volumeOf(context);
    final fits = settings.goalMl >= low - 100 && settings.goalMl <= high + 100;
    final suggested = recommendedGoal(kg, Activity.moving);
    return SurfaceCard(
      child: Row(
        children: [
          IconTile(
            fits ? AppIcons.check : AppIcons.droplet,
            color: fits ? context.colors.success : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: CardTitle(
              fits ? l10n.goalFits : l10n.goalOff,
              subtitle: l10n.goalRange(volume.litres(low), volume.litres(high)),
            ),
          ),
          if (!fits) ...[
            const SizedBox(width: 10),
            SoftButton(
              label: volume.litres(suggested),
              onTap: () =>
                  state.updateSettings(settings.copyWith(goalMl: suggested)),
            ),
          ],
        ],
      ),
    );
  }
}
