import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/activities.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../kit.dart';
import '../log_drink.dart';
import 'activity_picker.dart';

/// Raises today's goal for something that isn't in the weekly plan.
Future<void> showOnceSheet(BuildContext context) async {
  final state = context.read<AppState>();
  final l10n = AppLocalizations.of(context);
  final volume = volumeOf(context);
  final extra = await openSheet<GoalExtra>(context, (_) => const _OnceSheet());
  if (extra == null || !context.mounted) return;
  showUndo(
    ScaffoldMessenger.of(context),
    l10n,
    l10n.goalRaised(volume(state.today.goalMl)),
    () => state.removeExtra(extra),
  );
}

class _OnceSheet extends StatefulWidget {
  const _OnceSheet();

  @override
  State<_OnceSheet> createState() => _OnceSheetState();
}

class _OnceSheetState extends State<_OnceSheet> {
  ActivityKind _kind = ActivityKind.walk;
  int _minutes = 60;
  Effort _effort = Effort.medium;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.read<AppState>();
    // The forecast has already taken care of the heat.
    final heatCounted = state.today.extra(ExtraSource.weather) != null;
    return Column(
      children: [
        SheetHeader(l10n.onceTitle, body: l10n.onceBody),
        const SizedBox(height: 18),
        ActivityGrid(
          kinds: [
            if (!heatCounted) ActivityKind.hot,
            ActivityKind.travel,
            ...ActivityKind.weekly,
          ],
          selected: _kind,
          onChanged: (k) => setState(() => _kind = k),
        ),
        EffortFields(
          kind: _kind,
          minutes: _minutes,
          effort: _effort,
          onChanged: (minutes, effort) => setState(() {
            _minutes = minutes;
            _effort = effort;
          }),
        ),
        const SizedBox(height: 22),
        PrimaryButton(
          label: l10n.onceAdd(
            volumeOf(context)(_kind.mlFor(_minutes, _effort)),
          ),
          onTap: () async {
            final navigator = Navigator.of(context);
            navigator.pop(await state.addExtra(_kind, _minutes, _effort));
          },
        ),
      ],
    );
  }
}
