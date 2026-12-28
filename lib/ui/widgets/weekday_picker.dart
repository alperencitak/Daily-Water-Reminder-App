import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../kit.dart';
import '../theme.dart';

/// The days of the week to choose from, Monday first.
class WeekdayPicker extends StatelessWidget {
  const WeekdayPicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.atLeastOne = false,
  });

  /// 1 is Monday.
  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;

  /// Keeps the last day from being taken away.
  final bool atLeastOne;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final lang = context.lang;
    return Row(
      children: [
        for (var d = 1; d <= 7; d++) ...[
          if (d > 1) const SizedBox(width: 6),
          Expanded(
            child: Pressable(
              // 2024 started on a Monday.
              label: DateFormat.EEEE(lang).format(DateTime(2024, 1, d)),
              selected: selected.contains(d),
              onTap: () {
                final next = {...selected};
                if (!next.remove(d)) next.add(d);
                if (atLeastOne && next.isEmpty) return;
                HapticFeedback.selectionClick();
                onChanged(next);
              },
              child: Container(
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.fill,
                  gradient: selected.contains(d) ? NightSky.line : null,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: FittedBox(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      DateFormat.E(lang).format(DateTime(2024, 1, d)),
                      style: geist(
                        13,
                        600,
                        color: selected.contains(d) ? Colors.white : c.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
