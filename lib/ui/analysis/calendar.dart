import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../content/format.dart';
import '../../data/models.dart';
import '../kit.dart';
import '../theme.dart';

/// A month of small glasses, each as full as its day.
class MonthCalendar extends StatelessWidget {
  const MonthCalendar({
    super.key,
    required this.month,
    required this.days,
    required this.volume,
    required this.onOpen,
  });

  /// Its first day.
  final DateTime month;
  final Map<DateTime, DayLog> days;
  final Volume volume;
  final ValueChanged<DateTime> onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final lang = context.lang;
    final count = DateTime(month.year, month.month + 1, 0).day;
    final lead = month.weekday - 1;
    final today = dateOnly(appNow());
    return Column(
      children: [
        Row(
          children: [
            for (var d = 1; d <= 7; d++)
              Expanded(
                child: Text(
                  DateFormat.E(lang).format(DateTime(2024, 1, d)),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: geist(12, 500, color: c.muted),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        for (var week = 0; week * 7 < lead + count; week++)
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: switch (week * 7 + i - lead + 1) {
                    final n when n < 1 || n > count => const SizedBox.shrink(),
                    final n => _Cell(
                      date: DateTime(month.year, month.month, n),
                      log: days[DateTime(month.year, month.month, n)],
                      today: today,
                      volume: volume,
                      onOpen: onOpen,
                    ),
                  },
                ),
            ],
          ),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.date,
    required this.log,
    required this.today,
    required this.volume,
    required this.onOpen,
  });

  final DateTime date;
  final DayLog? log;
  final DateTime today;
  final Volume volume;
  final ValueChanged<DateTime> onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final future = date.isAfter(today);
    final share = (log?.progress ?? 0).clamp(0.0, 1.0);
    final met = log?.goalMet ?? false;
    return Padding(
      padding: const EdgeInsets.all(2.5),
      child: AspectRatio(
        aspectRatio: 1,
        child: Pressable(
          label:
              '${DateFormat.MMMMd(context.lang).format(date)}, ${volume(log?.totalMl ?? 0)}',
          onTap: future ? null : () => onOpen(date),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: future ? Colors.transparent : c.fill),
                if (share > 0)
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: FractionallySizedBox(
                      heightFactor: share,
                      widthFactor: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: c.chartSoft,
                          gradient: met ? NightSky.rise : null,
                        ),
                      ),
                    ),
                  ),
                if (date == today)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: c.ink, width: 2),
                    ),
                  ),
                Center(
                  child: Text(
                    '${date.day}',
                    textScaler: MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.2),
                    style: geist(
                      14,
                      600,
                      tabular: true,
                      color: met ? Colors.white : c.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
