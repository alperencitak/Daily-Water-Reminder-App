import 'dart:async';
import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../modules/module.dart';
import '../../modules/module_state.dart';
import '../../state/app_state.dart';
import '../icons.dart';
import '../kit.dart';
import '../log_drink.dart';
import '../theme.dart';
import 'figures.dart';

/// Leads through a break, one step after the other, hands free.
class GuidePage extends StatefulWidget {
  const GuidePage({super.key, required this.module, required this.steps});

  final Module module;
  final List<GuideStep> steps;

  @override
  State<GuidePage> createState() => _GuidePageState();
}

class _GuidePageState extends State<GuidePage>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _time = ValueNotifier(0.0);
  Duration _last = Duration.zero;
  int _step = 0;
  bool _paused = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (_paused || _done) return;
    // Time in the background counts: a break is a break.
    _time.value += dt;
    if (_time.value >= widget.steps[_step].seconds) _next();
  }

  void _next() {
    HapticFeedback.mediumImpact();
    if (_step == widget.steps.length - 1) {
      setState(() => _done = true);
      unawaited(context.read<ModuleState>().logBreak(widget.module));
      return;
    }
    setState(() => _step++);
    _time.value = 0;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final lang = context.lang;
    final color = onTint(context, widget.module.color);
    final step = widget.steps[_step];
    return Scaffold(
      backgroundColor: c.page,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            children: [
              Row(
                children: [
                  CircleButton(
                    icon: AppIcons.close,
                    label: l10n.close,
                    onTap: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ValueListenableBuilder(
                      valueListenable: _time,
                      builder: (context, t, _) => Row(
                        children: [
                          for (final (i, s) in widget.steps.indexed) ...[
                            if (i > 0) const SizedBox(width: 4),
                            Expanded(
                              flex: s.seconds,
                              child: _Bar(
                                _done || i < _step
                                    ? 1
                                    : i > _step
                                    ? 0
                                    : t / s.seconds,
                                color,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
              ),
              Expanded(
                child: _done
                    ? _finished(l10n)
                    : LayoutBuilder(
                        builder: (context, box) {
                          final size = min(
                            box.maxWidth,
                            box.maxHeight * 0.68,
                          ).clamp(120.0, 420.0);
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ExcludeSemantics(
                                child: CustomPaint(
                                  size: Size.square(size),
                                  painter: _FigurePainter(step, _time, color),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                step.title.of(lang),
                                textAlign: TextAlign.center,
                                style: geist(
                                  27,
                                  600,
                                  color: c.ink,
                                  height: 1.15,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                step.hint.of(lang),
                                textAlign: TextAlign.center,
                                style: geist(
                                  16,
                                  400,
                                  color: c.muted,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
              ),
              if (_done)
                Column(
                  children: [
                    PrimaryButton(
                      icon: AppIcons.droplet,
                      label: l10n.addAmount(
                        volumeOf(context)(
                          context.read<AppState>().settings.cupMl,
                        ),
                      ),
                      onTap: () {
                        final cup = context.read<AppState>().settings.cupMl;
                        unawaited(logDrink(context, cup));
                        Navigator.pop(context);
                      },
                    ),
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(l10n.close),
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    ValueListenableBuilder(
                      valueListenable: _time,
                      builder: (context, t, _) => SizedBox(
                        width: 84,
                        child: Text(
                          '${max(0, (step.seconds - t).ceil())}',
                          style: geist(44, 600, color: c.ink, tabular: true),
                        ),
                      ),
                    ),
                    const Spacer(),
                    CircleButton(
                      icon: _paused ? AppIcons.play : AppIcons.pause,
                      label: _paused ? l10n.resume : l10n.pauseLabel,
                      onTap: () => setState(() => _paused = !_paused),
                    ),
                    const SizedBox(width: 10),
                    SoftButton(
                      label: l10n.skip,
                      icon: AppIcons.arrowRight,
                      onTap: _next,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _finished(AppLocalizations l10n) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      IconTile(AppIcons.check, color: context.colors.success, size: 84),
      const SizedBox(height: 24),
      SheetHeader(l10n.breakDoneTitle, body: l10n.breakDoneBody),
    ],
  );
}

class _Bar extends StatelessWidget {
  const _Bar(this.value, this.color);

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(3),
    child: ColoredBox(
      color: color.withValues(alpha: 0.18),
      child: SizedBox(
        height: 5,
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: value.clamp(0.0, 1.0),
          child: ColoredBox(color: color),
        ),
      ),
    ),
  );
}

class _FigurePainter extends CustomPainter {
  _FigurePainter(this.step, this.time, this.color) : super(repaint: time);

  final GuideStep step;
  final ValueNotifier<double> time;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) =>
      step.paint(canvas, size.width, time.value, color);

  @override
  bool shouldRepaint(_FigurePainter old) =>
      old.step != step || old.color != color;
}

/// A still picture of a step, for lists and headers.
class StepPicture extends StatelessWidget {
  const StepPicture(
    this.step, {
    super.key,
    required this.color,
    this.size = 96,
    this.at = 1.2,
  });

  final GuideStep step;
  final Color color;
  final double size;

  /// The moment to show, in seconds.
  final double at;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _FigurePainter(step, ValueNotifier(at), color),
  );
}
