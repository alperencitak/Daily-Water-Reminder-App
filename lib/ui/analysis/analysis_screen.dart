import 'dart:async';
import 'dart:math';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../ai/ai_client.dart';
import '../../ai/analysis.dart';
import '../../ai/period.dart';
import '../../content/format.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/analysis_state.dart';
import '../../state/app_state.dart';
import '../bob/bob_perch.dart';
import '../charts.dart';
import '../icons.dart';
import '../insight_row.dart';
import '../kit.dart';
import '../log_drink.dart';
import '../plus/paywall_screen.dart';
import '../theme.dart';
import '../widgets/aurora.dart';
import 'ai_access.dart';
import 'calendar.dart';
import 'day_page.dart';
import 'measure_sheet.dart';
import 'plan_page.dart';
import 'report_page.dart';

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key, this.jump});

  /// Set by a notification to show the week or month that has just ended.
  final ValueNotifier<Span?>? jump;

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  Span _span = Span.week;
  int? _chosenBack;
  int? _day;

  @override
  void initState() {
    super.initState();
    widget.jump?.addListener(_onJump);
    _onJump();
  }

  @override
  void dispose() {
    widget.jump?.removeListener(_onJump);
    super.dispose();
  }

  void _onJump() {
    final span = widget.jump?.value;
    if (span == null) return;
    // Not while building.
    scheduleMicrotask(() {
      if (!mounted) return;
      widget.jump!.value = null;
      setState(() {
        _span = span;
        _chosenBack = 1;
        _day = null;
      });
    });
  }

  /// Early in a week the last one is more interesting.
  int _back(AnalysisState state) {
    if (_chosenBack case final chosen?) return chosen;
    final now = appNow();
    if (state.facts(Period.around(_span, now)).canAnalyse) return 0;
    return state.facts(Period.around(_span, now, back: 1)).canAnalyse ? 1 : 0;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final water = context.watch<AppState>();
    final state = context.watch<AnalysisState>();
    final now = appNow();
    final back = _back(state);
    final period = Period.around(_span, now, back: back);
    final facts = state.facts(period);
    final before = state.facts(period.previous);
    final volume = volumeOf(context);
    final first = water.history
        .where((d) => d.entries.isNotEmpty)
        .firstOrNull
        ?.date;
    final insights = back == 0 ? state.insights : const <Never>[];

    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxPageWidth),
          child: ListView(
            key: const PageStorageKey('analysis'),
            padding: tabPadding(context),
            children: [
              PageTitle(l10n.navAnalysis),
              Segments<Span>(
                values: Span.values,
                selected: _span,
                label: (s) => s == Span.week ? l10n.week : l10n.month,
                onChanged: (s) => setState(() {
                  _span = s;
                  _chosenBack = null;
                  _day = null;
                }),
              ),
              _Pager(
                title: periodTitle(l10n, period, back),
                onBack: first == null || !first.isBefore(period.start)
                    ? null
                    : () => setState(() {
                        _chosenBack = back + 1;
                        _day = null;
                      }),
                onNext: back == 0
                    ? null
                    : () => setState(() {
                        _chosenBack = back - 1;
                        _day = null;
                      }),
              ),
              // Room for Bob, who sits on the card.
              const SizedBox(height: 50),
              _AiCard(period: period, facts: facts),
              const SizedBox(height: 12),
              _DaysCard(
                facts: facts,
                volume: volume,
                selected: _day,
                onSelect: (i) => setState(() => _day = i),
              ),
              const SizedBox(height: 12),
              _Numbers(facts: facts, before: before, volume: volume),
              if (facts.score case final score?) ...[
                const SizedBox(height: 12),
                _ScoreCard(score),
              ],
              const SizedBox(height: 12),
              _HoursCard(facts: facts, volume: volume),
              if (insights.isNotEmpty) ...[
                GroupTitle(l10n.insightsTitle),
                for (final (i, insight) in insights.indexed) ...[
                  if (i > 0) const SizedBox(height: 10),
                  SurfaceCard(child: InsightRow(insight)),
                ],
              ],
              GroupTitle(l10n.toolsTitle),
              const _Tools(),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Bu hafta", "Geçen hafta", then dates.
String periodTitle(AppLocalizations l10n, Period p, int back) {
  final lang = l10n.localeName;
  if (p.span == Span.month) {
    return DateFormat.yMMMM(lang).format(p.start);
  }
  if (back == 0) return l10n.thisWeek;
  if (back == 1) return l10n.lastWeek;
  return periodDates(p, lang);
}

String periodDates(Period p, String lang) {
  if (p.span == Span.month) return DateFormat.yMMMM(lang).format(p.start);
  final f = DateFormat.MMMd(lang);
  return '${f.format(p.start)} – ${f.format(p.end)}';
}

class _Pager extends StatelessWidget {
  const _Pager({
    required this.title,
    required this.onBack,
    required this.onNext,
  });

  final String title;
  final VoidCallback? onBack;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CircleButton(
            icon: AppIcons.chevronLeft,
            label: l10n.earlier,
            color: Colors.transparent,
            onTap: onBack,
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: geist(17, 600, color: context.colors.ink),
            ),
          ),
          CircleButton(
            icon: AppIcons.chevronRight,
            label: l10n.later,
            color: Colors.transparent,
            onTap: onNext,
          ),
        ],
      ),
    );
  }
}

/// What the AI has to say about the period, or the offer to look at it.
class _AiCard extends StatelessWidget {
  const _AiCard({required this.period, required this.facts});

  final Period period;
  final PeriodFacts facts;

  Future<void> _analyse(BuildContext context) async {
    final state = context.read<AnalysisState>();
    final lang = context.lang;
    final plusOnly = period.span == Span.month;
    if (!await mayAskAi(context, AiFeature.analysis, plusOnly: plusOnly)) {
      return;
    }
    await state.analyse(period, lang);
    if (!context.mounted) return;
    if (state.of(period) != null) {
      await openPage<void>(context, ReportPage(period: period));
    } else if (needsPlus(context, AiFeature.analysis, plusOnly: plusOnly)) {
      await openPaywall(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AnalysisState>();
    final analysis = state.of(period);
    final busy = state.busy == period.key;
    final week = period.span == Span.week;
    final free = week ? freeUseText(context, AiFeature.analysis) : null;

    if (analysis != null && !busy) {
      return Pressable(
        scale: 0.985,
        onTap: () => openPage<void>(context, ReportPage(period: period)),
        child: PerchedBob(
          Perch.sit,
          right: facts.score == null ? 16 : 84,
          child: Aurora(
            child: _Summary(analysis: analysis, score: facts.score),
          ),
        ),
      );
    }
    return PerchedBob(
      Perch.sit,
      right: 16,
      child: Aurora(
        working: busy,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AiTag(onPhone: !state.aiConfigured),
            const SizedBox(height: 40),
            if (busy)
              const _Working()
            else ...[
              Text(
                week ? l10n.aiWeekTitle : l10n.aiMonthTitle,
                style: geist(27, 600, color: onAurora, height: 1.12),
              ),
              const SizedBox(height: 8),
              Text(
                facts.canAnalyse
                    ? l10n.aiBody(facts.drinks)
                    : l10n.aiTooEarly(PeriodFacts.minScoredDays),
                style: geist(15, 400, color: onAuroraSoft, height: 1.45),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: week ? l10n.analyseWeek : l10n.analyseMonth,
                icon: needsPlus(context, AiFeature.analysis, plusOnly: !week)
                    ? AppIcons.lock
                    : AppIcons.sparkles,
                color: Colors.white,
                onColor: Sea.deep,
                onTap: facts.canAnalyse && state.busy == null
                    ? () => _analyse(context)
                    : null,
              ),
              if (free != null && facts.canAnalyse)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Center(
                    child: Text(
                      free,
                      textAlign: TextAlign.center,
                      style: geist(14, 400, color: onAuroraSoft),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.analysis, required this.score});

  final Analysis analysis;
  final Score? score;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: AiTag(onPhone: !analysis.byAi),
              ),
            ),
            if (score != null)
              Ring(
                value: score!.total / 100,
                size: 58,
                stroke: 5,
                color: Colors.white,
                track: Colors.white24,
                child: Text(
                  '${score!.total}',
                  style: geist(20, 600, color: Colors.white, tabular: true),
                ),
              ),
          ],
        ),
        const SizedBox(height: 22),
        Text(
          analysis.headline,
          style: geist(26, 600, color: onAurora, height: 1.14),
        ),
        const SizedBox(height: 8),
        Text(
          analysis.summary,
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          style: geist(15, 400, color: onAuroraSoft, height: 1.45),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Text(l10n.readAll, style: geist(15, 600, color: onAurora)),
            const SizedBox(width: 6),
            const Icon(AppIcons.arrowRight, size: 17, color: onAurora),
          ],
        ),
      ],
    );
  }
}

/// Says what is happening while the answer is on its way.
class _Working extends StatefulWidget {
  const _Working();

  @override
  State<_Working> createState() => _WorkingState();
}

class _WorkingState extends State<_Working> {
  int _stage = 0;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 2600), (_) {
      setState(() => _stage = min(_stage + 1, 2));
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            child: Align(
              key: ValueKey(_stage),
              alignment: Alignment.centerLeft,
              child: Text(
                [l10n.working1, l10n.working2, l10n.working3][_stage],
                style: geist(24, 600, color: onAurora, height: 1.15),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const ClipRRect(
            borderRadius: BorderRadius.all(Radius.circular(4)),
            child: LinearProgressIndicator(
              minHeight: 4,
              color: Colors.white,
              backgroundColor: Colors.white24,
            ),
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }
}

class _DaysCard extends StatelessWidget {
  const _DaysCard({
    required this.facts,
    required this.volume,
    required this.selected,
    required this.onSelect,
  });

  final PeriodFacts facts;
  final Volume volume;
  final int? selected;
  final ValueChanged<int?> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = l10n.localeName;
    final c = context.colors;
    final period = facts.period;
    final byDate = {for (final d in facts.days) d.date: d};
    if (period.span == Span.month) {
      return SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CardTitle(l10n.daysTitle, subtitle: l10n.calendarBody),
            const SizedBox(height: 16),
            MonthCalendar(
              month: period.start,
              days: byDate,
              volume: volume,
              onOpen: (d) => openPage<void>(context, DayPage(d)),
            ),
          ],
        ),
      );
    }
    final days = period.days;
    final goal = facts.days.lastOrNull?.goalMl ?? defaultGoalMl;
    final chosen = selected == null ? null : byDate[days[selected!]];
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardTitle(l10n.daysTitle),
          Bars(
            values: [
              for (final d in days) (byDate[d]?.totalMl ?? 0).toDouble(),
            ],
            labels: [for (final d in days) DateFormat.E(lang).format(d)],
            tip: (i) => volume(byDate[days[i]]?.totalMl ?? 0),
            goal: goal.toDouble(),
            goalLabel: volume.litres(goal),
            reached: (i) => byDate[days[i]]?.goalMet ?? false,
            selected: selected,
            onSelect: (i) => onSelect(i),
            semantics:
                '${l10n.daysTitle}. ${l10n.goalDaysOf(facts.goalDays, facts.trackedDays)}',
          ),
          const SizedBox(height: 6),
          Divider(height: 18, color: c.line),
          if (chosen == null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(l10n.tapADay, style: geist(14, 400, color: c.muted)),
            )
          else
            Pressable(
              onTap: () => openPage<void>(context, DayPage(chosen.date)),
              scale: 0.985,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      DateFormat.MMMMEEEEd(lang).format(chosen.date),
                      style: geist(15, 500, color: c.ink),
                    ),
                  ),
                  Text(
                    '${volume(chosen.totalMl)}  ·  ${percentText(chosen.progress, lang)}',
                    style: geist(15, 600, color: c.ink, tabular: true),
                  ),
                  const SizedBox(width: 6),
                  Icon(AppIcons.chevronRight, size: 18, color: c.muted),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Numbers extends StatelessWidget {
  const _Numbers({
    required this.facts,
    required this.before,
    required this.volume,
  });

  final PeriodFacts facts;
  final PeriodFacts before;
  final Volume volume;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final stats = context.select<AppState, (int, int)>(
      (s) => (s.stats.currentStreak, s.stats.bestStreak),
    );
    final change = before.averageMl == 0 || facts.averageMl == 0
        ? null
        : (facts.averageMl - before.averageMl) / before.averageMl;
    final total = facts.logged.fold(0, (s, d) => s + d.totalMl);
    Widget cell(Widget child) => Expanded(
      child: Padding(padding: const EdgeInsets.only(right: 10), child: child),
    );
    return SurfaceCard(
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              cell(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stat(
                      value: facts.averageMl == 0
                          ? '–'
                          : volume.number(facts.averageMl),
                      unit: facts.averageMl == 0 ? null : volume.suffix,
                      label: l10n.statAverage,
                    ),
                    if (change != null && change.abs() >= 0.01)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              change > 0
                                  ? AppIcons.trendingUp
                                  : AppIcons.trendingDown,
                              size: 15,
                              color: change > 0 ? c.success : c.warning,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                l10n.versusBefore(
                                  '${change > 0 ? '+' : '−'}'
                                  '${percentText(change.abs(), l10n.localeName)}',
                                ),
                                style: geist(
                                  13,
                                  500,
                                  color: change > 0 ? c.success : c.warning,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              cell(
                Stat(
                  value: '${facts.goalDays}',
                  unit: '/ ${facts.trackedDays}',
                  label: l10n.statGoalDays,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1, color: c.line),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              cell(
                Stat(
                  value: l10n.daysCount(stats.$1),
                  label: l10n.statStreak(stats.$2),
                ),
              ),
              cell(Stat(value: volume.litres(total), label: l10n.statTotal)),
            ],
          ),
        ],
      ),
    );
  }
}

/// How the score comes about. No black box.
class _ScoreCard extends StatelessWidget {
  const _ScoreCard(this.score);

  final Score score;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardTitle(
            l10n.scoreTitle,
            subtitle: l10n.scoreBody,
            trailing: Text(
              '${score.total}',
              style: geist(36, 600, color: c.ink, height: 1.05, tabular: true),
            ),
          ),
          const SizedBox(height: 18),
          for (final (i, (title, body, value)) in [
            (l10n.scoreGoal, l10n.scoreGoalBody, score.goal),
            (l10n.scoreRegular, l10n.scoreRegularBody, score.regularity),
            (l10n.scoreSteady, l10n.scoreSteadyBody, score.consistency),
          ].indexed) ...[
            if (i > 0) const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(title, style: geist(15, 500, color: c.ink)),
                ),
                Text(
                  percentText(value, l10n.localeName),
                  style: geist(15, 600, color: c.ink, tabular: true),
                ),
              ],
            ),
            const SizedBox(height: 7),
            ProgressLine(value, color: c.chart, height: 6),
            const SizedBox(height: 6),
            Text(body, style: geist(13, 400, color: c.muted)),
          ],
        ],
      ),
    );
  }
}

class _HoursCard extends StatelessWidget {
  const _HoursCard({required this.facts, required this.volume});

  final PeriodFacts facts;
  final Volume volume;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hours = facts.hours;
    var peak = 0;
    for (var h = 1; h < 24; h++) {
      if (hours[h] > hours[peak]) peak = h;
    }
    String at(int h) => '${(h % 24).toString().padLeft(2, '0')}:00';
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardTitle(
            l10n.hoursTitle,
            subtitle: hours[peak] == 0
                ? null
                : l10n.hoursPeak(at(peak), at(peak + 1)),
          ),
          Bars(
            height: 150,
            values: hours,
            labels: [
              for (var h = 0; h < 24; h++)
                h % 6 == 0 ? h.toString().padLeft(2, '0') : null,
            ],
            tip: (h) => '${at(h)}   ${volume(hours[h])}',
            semantics: l10n.hoursTitle,
          ),
        ],
      ),
    );
  }
}

class _Tools extends StatelessWidget {
  const _Tools();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final follows = context.select<AppState, bool>(
      (s) => s.settings.followsPlan,
    );
    return Column(
      children: [
        _Tool(
          icon: AppIcons.wandSparkles,
          title: l10n.planTitle,
          body: follows ? l10n.planActive : l10n.planBody,
          onTap: () => openPage<void>(context, const PlanPage()),
        ),
        // Needs the AI; there is no doing this on the phone.
        if (context.read<AnalysisState>().aiConfigured) ...[
          const SizedBox(height: 10),
          _Tool(
            icon: AppIcons.scanLine,
            title: l10n.measureTitle,
            body: l10n.measureBody,
            onTap: () => showMeasureSheet(context),
          ),
        ],
      ],
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool({
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    onTap: onTap,
    padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
    child: Row(
      children: [
        SizedBox.square(
          dimension: 58,
          child: Aurora(
            radius: 17,
            padding: EdgeInsets.zero,
            child: Center(child: Icon(icon, size: 25, color: Colors.white)),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(child: CardTitle(title, subtitle: body)),
        const SizedBox(width: 6),
        Icon(AppIcons.chevronRight, size: 18, color: context.colors.muted),
      ],
    ),
  );
}
