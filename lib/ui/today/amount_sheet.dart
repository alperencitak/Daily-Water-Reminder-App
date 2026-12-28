import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../icons.dart';
import '../kit.dart';
import '../log_drink.dart';
import '../ruler.dart';
import '../theme.dart';

/// An amount and when it was drunk.
typedef Portion = ({int ml, DateTime time, bool delete});

/// Asks for any amount, on [day] or right now. With [entry] it edits one.
Future<Portion?> showAmountSheet(
  BuildContext context, {
  required int ml,
  DateTime? day,
  DrinkEntry? entry,
}) => openSheet<Portion>(
  context,
  (_) => _AmountSheet(ml: entry?.ml ?? ml, day: day, entry: entry),
);

class _AmountSheet extends StatefulWidget {
  const _AmountSheet({required this.ml, this.day, this.entry});

  final int ml;
  final DateTime? day;
  final DrinkEntry? entry;

  @override
  State<_AmountSheet> createState() => _AmountSheetState();
}

class _AmountSheetState extends State<_AmountSheet> {
  late int _ml = widget.ml.clamp(minCupMl, maxCupMl);
  late DateTime? _time = widget.entry?.time;

  DateTime get _shownTime {
    final now = appNow();
    final day = widget.day;
    if (_time case final time?) return time;
    return day == null
        ? now
        : DateTime(day.year, day.month, day.day, now.hour, now.minute);
  }

  Future<void> _pickTime() async {
    final at = _shownTime;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(at),
    );
    if (picked == null) return;
    final time = DateTime(
      at.year,
      at.month,
      at.day,
      picked.hour,
      picked.minute,
    );
    // Drinks can't be logged ahead of time.
    setState(() => _time = time.isAfter(appNow()) ? appNow() : time);
  }

  void _close({bool delete = false}) =>
      Navigator.pop(context, (ml: _ml, time: _shownTime, delete: delete));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final volume = volumeOf(context);
    final oz = volume.suffix == 'oz';
    // The ruler runs in the user's unit, storage stays in millilitres.
    final step = oz ? mlPerOz / 2 : 10.0;
    return Column(
      children: [
        SheetHeader(widget.entry == null ? l10n.amountTitle : l10n.editEntry),
        const SizedBox(height: 18),
        Text.rich(
          TextSpan(
            text: volume.number(_ml),
            style: geist(68, 600, color: c.ink, height: 1, tabular: true),
            children: [
              TextSpan(
                text: ' ${volume.suffix}',
                style: geist(24, 500, color: c.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Ruler(
          value: _ml.toDouble(),
          min: oz ? step * 4 : minCupMl.toDouble(),
          max: oz ? step * 100 : maxCupMl.toDouble(),
          step: step,
          major: 5,
          label: volume.number,
          semanticValue: volume.call,
          onChanged: (v) => setState(() => _ml = v.round()),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (final ml in volume.presets)
              SoftButton(
                label: volume.number(ml),
                color: ml == _ml ? c.ink : null,
                onColor: ml == _ml ? c.card : null,
                onTap: () => setState(() => _ml = ml),
              ),
          ],
        ),
        const SizedBox(height: 14),
        ListRow(
          icon: AppIcons.clock,
          title: l10n.timeLabel,
          value: _time == null && widget.day == null
              ? l10n.nowLabel
              : TimeOfDay.fromDateTime(_shownTime).format(context),
          onTap: _pickTime,
        ),
        const SizedBox(height: 8),
        PrimaryButton(
          label: widget.entry == null ? l10n.addAmount(volume(_ml)) : l10n.save,
          onTap: _close,
        ),
        if (widget.entry != null) ...[
          const SizedBox(height: 4),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: c.danger),
            onPressed: () => _close(delete: true),
            child: Text(l10n.deleteLabel),
          ),
        ],
      ],
    );
  }
}
