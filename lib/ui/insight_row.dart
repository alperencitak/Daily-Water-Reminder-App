import 'package:material_ui/material_ui.dart';

import '../ai/insights.dart';
import 'icons.dart';
import 'kit.dart';
import 'theme.dart';

/// One thing the log shows, worked out on the phone.
class InsightRow extends StatelessWidget {
  const InsightRow(this.insight, {super.key});

  final Insight insight;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconTile(switch (insight.kind) {
          InsightKind.pace => AppIcons.gauge,
          InsightKind.dryPart => AppIcons.sunset,
          InsightKind.trend =>
            insight.good ? AppIcons.trendingUp : AppIcons.trendingDown,
          InsightKind.weekday => AppIcons.calendarDays,
          InsightKind.firstDrink => AppIcons.sunrise,
          InsightKind.goal => AppIcons.target,
          InsightKind.steps => AppIcons.footprints,
        }, color: insight.good ? c.success : c.accent),
        const SizedBox(width: 14),
        Expanded(
          child: CardTitle(
            insight.title.of(context.lang),
            subtitle: insight.body.of(context.lang),
          ),
        ),
      ],
    );
  }
}
