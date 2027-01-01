import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../modules/module.dart';
import '../../modules/module_data.dart';
import '../../modules/module_state.dart';
import '../charts.dart';
import '../icons.dart';
import '../kit.dart';
import '../settings/hours_row.dart';
import '../theme.dart';
import '../widgets/weekday_picker.dart';
import 'figures.dart';
import 'guide_page.dart';

/// Movement and eye breaks: do one now, and choose when to be reminded.
class BreakPage extends StatelessWidget {
  const BreakPage(this.module, {super.key});

  final Module module;

  bool get _isMove => module == Module.move;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<ModuleState>();
    final data = state.data;
    final plan = _isMove ? data.move : data.eyes;
    final log = _isMove ? data.moveLog : data.eyesLog;
    final steps = _isMove ? stretchSteps : eyeSteps;
    final lang = context.lang;
    void set(BreakPlan next) => state.setBreakPlan(module, next);

    return SubPage(
      title: module.title.of(lang),
      children: [
        _Hero(
          module: module,
          picture: _isMove ? steps[2] : steps[0],
          title: _isMove ? l10n.moveHero : l10n.eyesHero,
          body: _isMove ? l10n.moveHeroBody : l10n.eyesHeroBody,
          button: l10n.startNow,
          onTap: () =>
              openPage<void>(context, GuidePage(module: module, steps: steps)),
        ),
        const SizedBox(height: 12),
        WeekCard(
          title: l10n.lastDays,
          color: module.color,
          values: [
            for (final d in lastDays(7)) (log[dayKey(d)] ?? 0).toDouble(),
          ],
          format: (v) => l10n.breaksCount(v.round()),
        ),
        GroupTitle(l10n.sectionReminders),
        RowsCard(
          children: [
            ToggleRow(
              title: l10n.remindMe,
              subtitle: plan.remind ? l10n.perDay(plan.perDay) : null,
              value: plan.remind,
              onChanged: (v) => set(plan.copyWith(remind: v)),
            ),
            if (plan.remind) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.howOften,
                      style: geist(16, 500, color: context.colors.ink),
                    ),
                    const SizedBox(height: 10),
                    Segments<int>(
                      values: _isMove
                          ? const [30, 45, 60, 90]
                          : const [20, 40, 60, 90],
                      selected: plan.every,
                      label: l10n.durationMinutes,
                      onChanged: (v) => set(plan.copyWith(every: v)),
                    ),
                  ],
                ),
              ),
              HoursRow(
                title: l10n.betweenHours,
                from: plan.from,
                to: plan.to,
                onChanged: (from, to) {
                  if (to - from >= plan.every) {
                    set(plan.copyWith(from: from, to: to));
                  }
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: WeekdayPicker(
                  atLeastOne: true,
                  selected: plan.weekdays,
                  onChanged: (days) => set(plan.copyWith(weekdays: days)),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// The last [count] days up to today, oldest first.
List<DateTime> lastDays(int count) {
  final now = appNow();
  return [
    for (var i = count - 1; i >= 0; i--)
      DateTime(now.year, now.month, now.day - i),
  ];
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.module,
    required this.picture,
    required this.title,
    required this.body,
    required this.button,
    required this.onTap,
  });

  final Module module;
  final GuideStep picture;
  final String title;
  final String body;
  final String button;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = onTint(context, module.color);
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 12, 20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: geist(22, 600, color: c.ink, height: 1.2)),
                const SizedBox(height: 6),
                Text(body, style: geist(15, 400, color: c.muted, height: 1.4)),
                const SizedBox(height: 16),
                SoftButton(
                  icon: AppIcons.play,
                  label: button,
                  color: c.ink,
                  onColor: c.card,
                  onTap: onTap,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ExcludeSemantics(
            child: StepPicture(picture, color: color, size: 128, at: 1),
          ),
        ],
      ),
    );
  }
}

/// Seven small bars with the weekdays below.
class WeekCard extends StatelessWidget {
  const WeekCard({
    super.key,
    required this.title,
    required this.values,
    required this.format,
    required this.color,
    this.goal,
    this.goalLabel,
  });

  final String title;
  final List<double> values;
  final String Function(double) format;
  final Color color;
  final double? goal;
  final String? goalLabel;

  @override
  Widget build(BuildContext context) {
    final days = lastDays(values.length);
    final total = values.fold(0.0, (a, b) => a + b);
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardTitle(title),
          const SizedBox(height: 4),
          Bars(
            height: 140,
            values: values,
            labels: [
              for (final d in days) DateFormat.E(context.lang).format(d),
            ],
            tip: (i) => format(values[i]),
            goal: goal,
            goalLabel: goalLabel,
            reached: goal == null ? null : (i) => values[i] >= goal!,
            color: context.isDark
                ? Color.lerp(color, Colors.white, 0.12)
                : color,
            softColor: color.withValues(alpha: 0.42),
            semantics: '$title: ${format(total)}',
          ),
        ],
      ),
    );
  }
}
