import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../modules/module.dart';
import '../../modules/module_state.dart';
import '../../modules/steps.dart';
import '../../services/native_bridge.dart';
import '../charts.dart';
import '../icons.dart';
import '../kit.dart';
import '../number_sheet.dart';
import '../theme.dart';
import 'break_page.dart';
import 'module_tile.dart' show decimal;

class StepsPage extends StatelessWidget {
  const StepsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = l10n.localeName;
    final c = context.colors;
    final state = context.watch<ModuleState>();
    final goal = state.data.stepGoal;
    final today = state.stepsToday;
    final whole = NumberFormat.decimalPattern(lang);
    const module = Module.steps;
    final active = today.hours.where((s) => s >= 250).length;
    return SubPage(
      title: module.title.of(lang),
      children: [
        if (state.stepAccess != StepAccess.ok) ...[
          SurfaceCard(
            onTap: () async {
              // Android stops showing its question after two refusals.
              if (!await state.allowSteps()) await openAppSettings();
            },
            child: Text(
              state.stepAccess == StepAccess.denied
                  ? l10n.stepsDenied
                  : l10n.stepsUnsupported,
              style: geist(15, 500, color: c.warning, height: 1.4),
            ),
          ),
          const SizedBox(height: 12),
        ] else if (state.steps.every((d) => d.steps == 0)) ...[
          SurfaceCard(
            child: Text(
              l10n.stepsStarted,
              style: geist(15, 500, color: c.ink, height: 1.4),
            ),
          ),
          const SizedBox(height: 12),
        ],
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 22),
          child: Column(
            children: [
              MergeSemantics(
                child: Ring(
                  value: today.steps / goal,
                  size: 216,
                  stroke: 14,
                  color: module.color,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        whole.format(today.steps),
                        style: geist(
                          44,
                          600,
                          color: c.ink,
                          height: 1.1,
                          tabular: true,
                        ),
                      ),
                      Text(
                        l10n.ofSteps(whole.format(goal)),
                        style: geist(15, 400, color: c.muted),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 26),
              Row(
                children: [
                  Expanded(
                    child: Stat(
                      value: decimal(today.meters / 1000, lang),
                      unit: 'km',
                      label: l10n.distance,
                    ),
                  ),
                  Expanded(
                    child: Stat(
                      value: whole.format(today.kcal),
                      unit: 'kcal',
                      label: l10n.energy,
                    ),
                  ),
                  Expanded(
                    child: Stat(
                      value: '$active',
                      unit: l10n.hourUnit,
                      label: l10n.activeHours,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CardTitle(l10n.stepsByHour),
              const SizedBox(height: 4),
              Bars(
                height: 140,
                values: [for (final s in today.hours) s.toDouble()],
                labels: [
                  for (var h = 0; h < 24; h++)
                    h % 6 == 0 ? h.toString().padLeft(2, '0') : null,
                ],
                tip: (i) =>
                    '${i.toString().padLeft(2, '0')}:00   ${whole.format(today.hours[i])}',
                color: module.color,
                semantics: l10n.stepsByHour,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        WeekCard(
          title: l10n.lastDays,
          color: module.color,
          values: [
            for (final d in lastDays(7))
              (state.stepsOn(d)?.steps ?? 0).toDouble(),
          ],
          format: (v) => l10n.stepsCount(v.round()),
          goal: goal.toDouble(),
          goalLabel: whole.format(goal),
        ),
        const SizedBox(height: 12),
        RowsCard(
          children: [
            ListRow(
              icon: AppIcons.target,
              title: l10n.stepGoal,
              value: whole.format(goal),
              onTap: () async {
                final next = await showNumberSheet(
                  context,
                  title: l10n.stepGoal,
                  value: goal.toDouble(),
                  min: 2000,
                  max: 25000,
                  step: 500,
                  major: 4,
                  format: (v) => whole.format(v.round()),
                );
                if (next != null) await state.setStepGoal(next.round());
              },
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 14, 6, 0),
          child: Text(
            l10n.stepsNote,
            style: geist(14, 400, color: c.muted, height: 1.45),
          ),
        ),
      ],
    );
  }
}
