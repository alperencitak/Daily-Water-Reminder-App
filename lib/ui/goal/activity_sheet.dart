import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/activities.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../icons.dart';
import '../kit.dart';
import '../log_drink.dart';
import '../theme.dart';
import '../widgets/weekday_picker.dart';
import 'activity_picker.dart';

/// Adds something to every week, or changes [old].
Future<void> showActivitySheet(BuildContext context, [WeeklyActivity? old]) =>
    openSheet<void>(context, (_) => _ActivitySheet(old));

class _ActivitySheet extends StatefulWidget {
  const _ActivitySheet(this.old);

  final WeeklyActivity? old;

  @override
  State<_ActivitySheet> createState() => _ActivitySheetState();
}

class _ActivitySheetState extends State<_ActivitySheet> {
  late ActivityKind _kind = widget.old?.kind ?? ActivityKind.gym;
  late Set<int> _days = {...?widget.old?.days};
  late int _minutes = widget.old?.minutes ?? 60;
  late Effort _effort = widget.old?.effort ?? Effort.medium;
  late int? _at = widget.old?.at;

  Future<void> _pickTime() async {
    final at = _at ?? 18 * 60;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: at ~/ 60, minute: at % 60),
    );
    if (picked != null && mounted) {
      setState(() => _at = picked.hour * 60 + picked.minute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final state = context.read<AppState>();
    final old = widget.old;
    final at = _at;
    return Column(
      children: [
        SheetHeader(old == null ? l10n.activityAdd : l10n.activityEdit),
        const SizedBox(height: 18),
        ActivityGrid(
          kinds: ActivityKind.weekly,
          selected: _kind,
          onChanged: (k) => setState(() => _kind = k),
        ),
        FieldTitle(l10n.activityDays),
        WeekdayPicker(
          selected: _days,
          onChanged: (days) => setState(() => _days = days),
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
        const SizedBox(height: 10),
        ListRow(
          title: l10n.activityTime,
          subtitle: l10n.activityTimeBody,
          value: at == null
              ? l10n.activityTimeVaries
              : TimeOfDay(hour: at ~/ 60, minute: at % 60).format(context),
          trailing: at == null
              ? null
              : Pressable(
                  label: '${l10n.removeLabel}, ${l10n.activityTime}',
                  onTap: () => setState(() => _at = null),
                  child: SizedBox.square(
                    dimension: 32,
                    child: Icon(AppIcons.close, size: 17, color: c.muted),
                  ),
                ),
          onTap: _pickTime,
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.fromLTRB(18, 13, 18, 13),
          decoration: BoxDecoration(
            color: c.fill,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.activityExtra,
                  style: geist(15, 400, color: c.muted, height: 1.3),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '+${volumeOf(context)(_kind.mlFor(_minutes, _effort))}',
                style: geist(22, 600, color: c.accent, tabular: true),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        PrimaryButton(
          label: l10n.save,
          onTap: _days.isEmpty
              ? null
              : () {
                  state.saveActivity(
                    WeeklyActivity(
                      id: old?.id ?? state.nextActivityId,
                      kind: _kind,
                      days: _days,
                      minutes: _minutes,
                      effort: _effort,
                      at: _at,
                    ),
                  );
                  Navigator.pop(context);
                },
        ),
        if (old != null)
          TextButton(
            style: TextButton.styleFrom(foregroundColor: c.danger),
            onPressed: () {
              state.removeActivity(old);
              Navigator.pop(context);
            },
            child: Text(l10n.deleteLabel),
          ),
      ],
    );
  }
}
