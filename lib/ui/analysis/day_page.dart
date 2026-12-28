import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../content/format.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../modules/module.dart';
import '../../modules/module_state.dart';
import '../../state/app_state.dart';
import '../icons.dart';
import '../kit.dart';
import '../log_drink.dart';
import '../theme.dart';
import '../today/amount_sheet.dart';
import '../today/flow_chart.dart';
import '../today/today_screen.dart' show EntryList;

/// One day in full, open for corrections.
class DayPage extends StatelessWidget {
  const DayPage(this.date, {super.key});

  final DateTime date;

  Future<void> _add(BuildContext context) async {
    final portion = await showAmountSheet(
      context,
      ml: context.read<AppState>().settings.cupMl,
      day: date,
    );
    if (portion == null || !context.mounted) return;
    await logDrink(context, portion.ml, at: portion.time);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final state = context.watch<AppState>();
    final modules = context.watch<ModuleState>();
    final day = state.dayLog(date);
    final volume = volumeOf(context);
    final steps = modules.data.has(Module.steps)
        ? modules.stepsOn(date)?.steps
        : null;
    return SubPage(
      title: DateFormat.MMMMEEEEd(l10n.localeName).format(date),
      bottom: PrimaryButton(
        icon: AppIcons.plus,
        label: l10n.addToDay,
        onTap: () => _add(context),
      ),
      children: [
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Stat(
                      value: volume.number(day.totalMl),
                      unit: volume.suffix,
                      label: l10n.tankGoal(volume(day.goalMl)),
                      size: 38,
                    ),
                  ),
                  Text(
                    percentText(day.progress, l10n.localeName),
                    style: geist(
                      20,
                      600,
                      color: day.goalMet ? c.success : c.ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              FlowChart(
                day: day,
                settings: state.settings,
                volume: volume,
                now: date == dateOnly(appNow()) ? appNow() : null,
              ),
            ],
          ),
        ),
        if (steps != null) ...[
          const SizedBox(height: 12),
          SurfaceCard(
            child: Row(
              children: [
                IconTile(Module.steps.icon, color: Module.steps.color),
                const SizedBox(width: 14),
                Expanded(child: CardTitle(l10n.stepsCount(steps))),
              ],
            ),
          ),
        ],
        GroupTitle(l10n.logTitlePlain),
        if (day.entries.isEmpty)
          SurfaceCard(
            child: Text(
              l10n.noEntriesDay,
              style: geist(15, 400, color: c.muted),
            ),
          )
        else
          EntryList(day),
      ],
    );
  }
}
