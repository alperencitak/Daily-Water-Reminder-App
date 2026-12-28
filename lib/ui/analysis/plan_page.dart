import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../ai/ai_client.dart';
import '../../ai/analysis.dart';
import '../../ai/period.dart' show clock;
import '../../content/format.dart';
import '../../l10n/app_localizations.dart';
import '../../state/analysis_state.dart';
import '../../state/app_state.dart';
import '../icons.dart';
import '../kit.dart';
import '../log_drink.dart';
import '../plus/paywall_screen.dart';
import '../theme.dart';
import '../widgets/aurora.dart';
import 'ai_access.dart';

/// A drinking plan made for the user's day. Reminders follow it once accepted.
class PlanPage extends StatefulWidget {
  const PlanPage({super.key});

  @override
  State<PlanPage> createState() => _PlanPageState();
}

class _PlanPageState extends State<PlanPage> {
  final _wishes = TextEditingController();
  WaterPlan? _draft;

  @override
  void dispose() {
    _wishes.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final state = context.read<AnalysisState>();
    final lang = context.lang;
    if (!await mayAskAi(context, AiFeature.plan)) return;
    final draft = await state.draftPlan(_wishes.text.trim(), lang);
    if (!mounted) return;
    if (draft == null) {
      if (needsPlus(context, AiFeature.plan)) await openPaywall(context);
      return;
    }
    setState(() => _draft = draft);
  }

  void _toggleWish(String wish) {
    final text = _wishes.text;
    _wishes.text = text.contains(wish)
        ? text.replaceAll(wish, '').replaceAll(RegExp(r'\s+'), ' ').trim()
        : '$text $wish'.trim();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final state = context.watch<AnalysisState>();
    final water = context.watch<AppState>();
    final busy = state.busy == 'plan';
    final draft = _draft;
    final failure = state.failures['plan'];
    final active = water.settings.plan;
    final volume = volumeOf(context);

    if (draft != null) {
      return SubPage(
        title: l10n.planTitle,
        bottom: PrimaryButton(
          label: l10n.planUse,
          onTap: () async {
            await state.usePlan(draft);
            if (!context.mounted) return;
            setState(() => _draft = null);
            showNote(context, l10n.planUsed);
          },
        ),
        children: [
          Aurora(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AiTag(onPhone: !draft.byAi),
                const SizedBox(height: 22),
                Text(
                  l10n.planSummary(draft.steps.length, volume(draft.totalMl)),
                  style: geist(26, 600, color: onAurora, height: 1.15),
                ),
                const SizedBox(height: 8),
                Text(
                  draft.summary,
                  style: geist(15, 400, color: onAuroraSoft, height: 1.45),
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
          const SizedBox(height: 12),
          PlanTimeline(steps: draft.steps, volume: volume),
          const SizedBox(height: 10),
          Center(
            child: TextButton(
              onPressed: () => setState(() => _draft = null),
              child: Text(l10n.planChange),
            ),
          ),
        ],
      );
    }

    final notes = {
      for (final s in state.plan?.steps ?? <PlanStep>[]) s.minutes: s.note,
    };
    return SubPage(
      title: l10n.planTitle,
      children: [
        Aurora(
          working: busy,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AiTag(onPhone: !context.read<AnalysisState>().aiConfigured),
              const SizedBox(height: 26),
              Text(
                busy ? l10n.planWorking : l10n.planHeadline,
                style: geist(26, 600, color: onAurora, height: 1.15),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.planIntro,
                style: geist(15, 400, color: onAuroraSoft, height: 1.45),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _wishes,
                enabled: !busy,
                maxLines: 4,
                minLines: 2,
                maxLength: 300,
                textCapitalization: TextCapitalization.sentences,
                style: geist(16, 400, color: Colors.white, height: 1.4),
                cursorColor: Colors.white,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: l10n.planHint,
                  counterText: '',
                  hintStyle: geist(16, 400, color: Colors.white60, height: 1.4),
                  fillColor: Colors.white.withValues(alpha: 0.12),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final wish in [
                    l10n.wishDesk,
                    l10n.wishNight,
                    l10n.wishNoon,
                    l10n.wishShift,
                  ])
                    SoftButton(
                      label: wish,
                      color: _wishes.text.contains(wish)
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.14),
                      onColor: _wishes.text.contains(wish)
                          ? const Color(0xFF0B1330)
                          : Colors.white,
                      onTap: busy ? null : () => _toggleWish(wish),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              PrimaryButton(
                label: active.isEmpty ? l10n.planCreate : l10n.planCreateNew,
                icon: needsPlus(context, AiFeature.plan)
                    ? AppIcons.lock
                    : AppIcons.sparkles,
                busy: busy,
                color: Colors.white,
                onColor: const Color(0xFF0B1330),
                onTap: state.busy == null ? _create : null,
              ),
              if (freeUseText(context, AiFeature.plan) case final text?)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Center(
                    child: Text(
                      text,
                      textAlign: TextAlign.center,
                      style: geist(14, 400, color: onAuroraSoft),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (active.isNotEmpty) ...[
          GroupTitle(l10n.planCurrent),
          PlanTimeline(
            steps: [
              for (final s in active)
                PlanStep(s.minutes, s.ml, notes[s.minutes] ?? ''),
            ],
            volume: volume,
          ),
          const SizedBox(height: 10),
          Center(
            child: TextButton(
              style: TextButton.styleFrom(foregroundColor: c.danger),
              onPressed: state.dropPlan,
              child: Text(l10n.planDrop),
            ),
          ),
        ],
      ],
    );
  }
}

/// Glasses along the day, each drawn as large as it is.
class PlanTimeline extends StatelessWidget {
  const PlanTimeline({super.key, required this.steps, required this.volume});

  final List<PlanStep> steps;
  final Volume volume;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final most = steps.fold(1, (m, s) => s.ml > m ? s.ml : m);
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      child: Column(
        children: [
          for (final (i, s) in steps.indexed)
            MergeSemantics(
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    SizedBox(
                      width: 52,
                      child: Text(
                        clock(s.minutes),
                        style: geist(15, 600, color: c.ink, tabular: true),
                      ),
                    ),
                    SizedBox(
                      width: 34,
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: _StepDot(
                          first: i == 0,
                          last: i == steps.length - 1,
                          share: s.ml / most,
                          color: c.chart,
                          line: c.line,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        child: Text(
                          s.note,
                          style: geist(14, 400, color: c.muted, height: 1.3),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      volume(s.ml),
                      style: geist(16, 600, color: c.ink, tabular: true),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StepDot extends CustomPainter {
  _StepDot({
    required this.first,
    required this.last,
    required this.share,
    required this.color,
    required this.line,
  });

  final bool first;
  final bool last;
  final double share;
  final Color color;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    canvas
      ..drawLine(
        Offset(c.dx, first ? c.dy : 0),
        Offset(c.dx, last ? c.dy : size.height),
        Paint()
          ..color = line
          ..strokeWidth = 2,
      )
      ..drawCircle(c, 4 + 7 * share, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_StepDot old) => true;
}
