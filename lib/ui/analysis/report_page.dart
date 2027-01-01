import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../ai/ai_client.dart';
import '../../ai/analysis.dart';
import '../../ai/period.dart';
import '../../l10n/app_localizations.dart';
import '../../state/analysis_state.dart';
import '../../state/app_state.dart';
import '../charts.dart';
import '../icons.dart';
import '../kit.dart';
import '../log_drink.dart';
import '../theme.dart';
import '../widgets/aurora.dart';
import 'ai_access.dart';
import 'analysis_screen.dart' show periodDates;
import 'plan_page.dart';

/// The whole analysis, with its suggestions ready to apply.
class ReportPage extends StatelessWidget {
  const ReportPage({super.key, required this.period});

  final Period period;

  Future<void> _again(BuildContext context) async {
    final state = context.read<AnalysisState>();
    final lang = context.lang;
    if (await mayAskAi(
      context,
      AiFeature.analysis,
      plusOnly: period.span == Span.month,
    )) {
      await state.analyse(period, lang);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final lang = l10n.localeName;
    final state = context.watch<AnalysisState>();
    final analysis = state.of(period);
    if (analysis == null) {
      return SubPage(title: l10n.navAnalysis, children: const []);
    }
    final score = state.facts(period).score;
    final failure = state.failures[period.key];
    final busy = state.busy == period.key;
    return SubPage(
      title: period.span == Span.week ? l10n.weekReport : l10n.monthReport,
      actions: [
        CircleButton(
          icon: AppIcons.refreshCw,
          label: l10n.analyseAgain,
          color: Colors.transparent,
          onTap: state.busy != null ? null : () => _again(context),
        ),
      ],
      children: [
        Aurora(
          working: busy,
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AiTag(onPhone: !analysis.byAi),
                        const SizedBox(height: 12),
                        Text(
                          periodDates(period, lang),
                          style: geist(15, 500, color: onAuroraSoft),
                        ),
                      ],
                    ),
                  ),
                  if (score != null)
                    MergeSemantics(
                      child: Ring(
                        value: score.total / 100,
                        size: 96,
                        stroke: 8,
                        color: Colors.white,
                        track: Colors.white24,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${score.total}',
                              style: geist(
                                32,
                                600,
                                color: Colors.white,
                                height: 1,
                                tabular: true,
                              ),
                            ),
                            Text(
                              l10n.scoreUnit,
                              style: geist(12, 500, color: onAuroraSoft),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 26),
              Text(
                analysis.headline,
                style: geist(30, 600, color: onAurora, height: 1.1),
              ),
              const SizedBox(height: 12),
              Text(
                analysis.summary,
                style: geist(16, 400, color: onAuroraSoft, height: 1.5),
              ),
            ],
          ),
        ),
        if (failure != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 14, 6, 0),
            child: Text(
              failureText(l10n, failure),
              style: geist(14, 500, color: c.warning, height: 1.4),
            ),
          ),
        if (analysis.findings.isNotEmpty) ...[
          GroupTitle(l10n.findingsTitle),
          SurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: Column(
              children: [
                for (final (i, f) in analysis.findings.indexed) ...[
                  if (i > 0) Divider(height: 1, color: c.line),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: _FindingRow(f),
                  ),
                ],
              ],
            ),
          ),
        ],
        if (analysis.outlook.isNotEmpty || analysis.advice.isNotEmpty) ...[
          GroupTitle(l10n.nextTitle),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (analysis.outlook.isNotEmpty)
                  Text(
                    analysis.outlook,
                    style: geist(16, 400, color: c.ink, height: 1.5),
                  ),
                for (final (i, a) in analysis.advice.indexed)
                  Padding(
                    padding: EdgeInsets.only(
                      top: i == 0 && analysis.outlook.isEmpty ? 0 : 12,
                    ),
                    child: AdviceButton(a),
                  ),
              ],
            ),
          ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 16, 6, 0),
          child: Text(
            '${l10n.writtenAt(DateFormat.MMMd(lang).add_Hm().format(analysis.createdAt))}\n'
            '${l10n.disclaimer}',
            style: geist(13, 400, color: c.muted, height: 1.45),
          ),
        ),
        if (analysis.byAi)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 6),
              ),
              onPressed: () async {
                final text =
                    '${analysis.headline}\n${analysis.summary}\n'
                    '${analysis.findings.map((f) => '${f.title}: ${f.detail}').join('\n')}\n'
                    '${analysis.outlook}';
                try {
                  await state.flag(text);
                  if (context.mounted) showNote(context, l10n.flagDone);
                } on AiException {
                  if (context.mounted) showNote(context, l10n.flagFailed);
                }
              },
              child: Text(l10n.flagText),
            ),
          ),
      ],
    );
  }
}

class _FindingRow extends StatelessWidget {
  const _FindingRow(this.finding);

  final Finding finding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (icon, color) = switch (finding.kind) {
      FindingKind.strength => (AppIcons.circleCheck, c.success),
      FindingKind.pattern => (AppIcons.activity, c.accent),
      FindingKind.risk => (AppIcons.circleAlert, c.warning),
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 21, color: color),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(finding.title, style: geist(16, 600, color: c.ink)),
              const SizedBox(height: 4),
              Text(
                finding.detail,
                style: geist(15, 400, color: c.muted, height: 1.45),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Applies one suggestion and says so.
class AdviceButton extends StatelessWidget {
  const AdviceButton(this.advice, {super.key});

  final Advice advice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final state = context.watch<AppState>();
    final s = state.settings;
    final (icon, label, done, apply) = switch (advice) {
      GoalAdvice(:final ml) => (
        AppIcons.target,
        l10n.adviceGoal(volumeOf(context)(ml)),
        s.goalMl == ml,
        () => state.updateSettings(s.copyWith(goalMl: ml)),
      ),
      IntervalAdvice(:final minutes) => (
        AppIcons.bell,
        l10n.adviceInterval(minutes),
        !s.followsPlan && s.effectiveIntervalMinutes == minutes,
        () => state.updateSettings(
          s.copyWith(
            intervalMinutes: minutes,
            plan: const [],
            remindersEnabled: true,
          ),
        ),
      ),
      QuietAdvice(:final minutes) => (
        AppIcons.moon,
        l10n.adviceQuiet(minutes),
        s.quietBeforeBed == minutes,
        () => state.updateSettings(s.copyWith(quietBeforeBed: minutes)),
      ),
      PlanAdvice() => (
        AppIcons.wandSparkles,
        l10n.advicePlan,
        s.followsPlan,
        () => openPage<void>(context, const PlanPage()),
      ),
    };
    return Pressable(
      onTap: done
          ? null
          : () {
              HapticFeedback.mediumImpact();
              apply();
            },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: c.fill,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(
              done ? AppIcons.check : icon,
              size: 20,
              color: done ? c.success : c.accent,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label, style: geist(15, 600, color: c.ink)),
            ),
            const SizedBox(width: 8),
            Text(
              done ? l10n.applied : l10n.apply,
              style: geist(15, 600, color: done ? c.success : c.accent),
            ),
          ],
        ),
      ),
    );
  }
}
