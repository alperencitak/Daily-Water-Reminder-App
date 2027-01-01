import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/goal.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../modules/module.dart';
import '../../modules/module_state.dart';
import '../../state/app_state.dart';
import '../kit.dart';
import '../log_drink.dart';
import '../ruler.dart';
import '../theme.dart';
import 'body_form.dart';

/// The daily goal: set by hand, or worked out from weight and activity.
class GoalPage extends StatefulWidget {
  const GoalPage({super.key});

  @override
  State<GoalPage> createState() => _GoalPageState();
}

class _GoalPageState extends State<GoalPage> {
  late int _goal = context.read<AppState>().settings.goalMl;
  late int _kg = _knownWeight();
  Activity _activity = Activity.moving;

  int _knownWeight() {
    final data = context.read<ModuleState>().data;
    final last = data.weights.lastOrNull;
    return data.has(Module.weight) && last != null ? last.kg.round() : 70;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final volume = volumeOf(context);
    final oz = volume.suffix == 'oz';
    final step = oz ? mlPerOz * 2 : 50.0;
    final suggested = recommendedGoal(_kg, _activity);
    return SubPage(
      title: l10n.dailyGoal,
      bottom: PrimaryButton(
        label: l10n.save,
        onTap: () {
          final state = context.read<AppState>();
          state.updateSettings(state.settings.copyWith(goalMl: _goal));
          Navigator.pop(context);
        },
      ),
      children: [
        SurfaceCard(
          padding: const EdgeInsets.symmetric(vertical: 26),
          child: Column(
            children: [
              Text.rich(
                TextSpan(
                  text: volume.number(_goal),
                  style: geist(64, 600, color: c.ink, height: 1, tabular: true),
                  children: [
                    TextSpan(
                      text: ' ${volume.suffix}',
                      style: geist(22, 500, color: c.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Ruler(
                value: _goal.toDouble(),
                min: oz ? step * 15 : minGoalMl.toDouble(),
                max: oz ? step * 100 : 6100,
                step: step,
                major: oz ? 5 : 10,
                label: oz ? volume.number : volume.litres,
                semanticValue: volume.call,
                onChanged: (v) => setState(() => _goal = v.round()),
              ),
            ],
          ),
        ),
        GroupTitle(l10n.goalCalcTitle),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BodyForm(
                kg: _kg,
                activity: _activity,
                onChanged: (kg, activity) => setState(() {
                  _kg = kg;
                  _activity = activity;
                }),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Stat(
                      value: volume(suggested),
                      label: l10n.suggested,
                    ),
                  ),
                  SoftButton(
                    label: l10n.useThis,
                    onTap: _goal == suggested
                        ? null
                        : () => setState(() => _goal = suggested),
                  ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 14, 6, 0),
          child: Text(
            l10n.goalNote,
            style: geist(13, 400, color: c.muted, height: 1.45),
          ),
        ),
      ],
    );
  }
}
