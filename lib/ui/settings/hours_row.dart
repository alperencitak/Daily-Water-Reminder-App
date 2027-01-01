import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../kit.dart';
import '../theme.dart';

/// From when to when, each time opening the system's clock.
class HoursRow extends StatelessWidget {
  const HoursRow({
    super.key,
    required this.title,
    required this.from,
    required this.to,
    required this.onChanged,
    this.fromLabel,
    this.toLabel,
  });

  final String title;

  /// Minutes after midnight.
  final int from;
  final int to;
  final void Function(int from, int to) onChanged;

  /// Read by screen readers.
  final String? fromLabel;
  final String? toLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    Widget time(int minutes, String label, ValueChanged<int> set) {
      final t = TimeOfDay(hour: minutes ~/ 60 % 24, minute: minutes % 60);
      return Pressable(
        label: '$label, ${t.format(context)}',
        onTap: () async {
          final picked = await showTimePicker(context: context, initialTime: t);
          if (picked != null) set(picked.hour * 60 + picked.minute);
        },
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: c.fill,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Text(
            t.format(context),
            style: geist(16, 600, color: c.ink, tabular: true),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: geist(16, 500, color: c.ink)),
          ),
          const SizedBox(width: 10),
          IntrinsicWidth(
            child: time(
              from,
              fromLabel ?? l10n.fromTime,
              (v) => onChanged(v, to),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text('–', style: geist(16, 400, color: c.muted)),
          ),
          IntrinsicWidth(
            child: time(to, toLabel ?? l10n.toTime, (v) => onChanged(from, v)),
          ),
        ],
      ),
    );
  }
}
