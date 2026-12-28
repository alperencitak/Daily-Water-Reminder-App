import 'dart:async';
import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../content/bilingual.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../modules/module.dart';
import '../../modules/module_state.dart';
import '../../state/premium_state.dart';
import '../icons.dart';
import '../kit.dart';
import '../plus/paywall_screen.dart';
import '../theme.dart';
import 'break_page.dart';

/// Seconds of each phase of one breath.
class Rhythm {
  const Rhythm(this.name, this.tagline, this.phases);

  final Bi name;
  final Bi tagline;

  /// In, hold, out, hold; a zero skips the phase.
  final List<double> phases;

  double get length => phases.fold(0, (a, b) => a + b);

  String pattern(String lang) => phases
      .where((p) => p > 0)
      .map((p) => NumberFormat('0.#', lang).format(p))
      .join('–');
}

const rhythms = [
  Rhythm(
    Bi('Even', 'Dengeli'),
    Bi('For any moment of the day', 'Günün her anı için'),
    [5.5, 0, 5.5, 0],
  ),
  Rhythm(
    Bi('Box', 'Kutu'),
    Bi('Before something important', 'Önemli bir işten önce'),
    [4, 4, 4, 4],
  ),
  Rhythm(
    Bi('Long exhale', 'Uzun veriş'),
    Bi('To wind down', 'Yavaşlamak için'),
    [4, 0, 8, 0],
  ),
];

class BreathPage extends StatefulWidget {
  const BreathPage({super.key});

  @override
  State<BreathPage> createState() => _BreathPageState();
}

class _BreathPageState extends State<BreathPage> {
  int _rhythm = 0;
  int _minutes = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final lang = context.lang;
    final data = context.watch<ModuleState>().data;
    final plus = context.select<PremiumState, bool>((p) => p.isPlus);
    // The free version has the even rhythm for a minute.
    final rhythm = plus ? _rhythm : 0;
    final minutes = plus ? _minutes : 1;
    return SubPage(
      title: Module.breath.title.of(lang),
      bottom: PrimaryButton(
        icon: AppIcons.play,
        label: l10n.startLabel,
        onTap: () => openPage<void>(
          context,
          BreathPlayer(rhythm: rhythms[rhythm], minutes: minutes),
        ),
      ),
      children: [
        for (final (i, r) in rhythms.indexed) ...[
          if (i > 0) const SizedBox(height: 10),
          Pressable(
            selected: i == rhythm,
            scale: 0.985,
            onTap: () => plus || i == 0
                ? setState(() => _rhythm = i)
                : openPaywall(context),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  width: 2,
                  color: i == rhythm ? c.accent : c.card,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: CardTitle(
                      r.name.of(lang),
                      subtitle: r.tagline.of(lang),
                    ),
                  ),
                  if (plus || i == 0)
                    Text(
                      r.pattern(context.lang),
                      style: geist(17, 600, color: c.muted, tabular: true),
                    )
                  else
                    const PlusTag(),
                ],
              ),
            ),
          ),
        ],
        GroupTitle(l10n.durationLabel),
        Segments<int>(
          values: const [1, 3, 5],
          selected: minutes,
          label: l10n.durationMinutes,
          locked: plus ? null : (v) => v > 1,
          onChanged: (v) => plus || v == 1
              ? setState(() => _minutes = v)
              : openPaywall(context),
        ),
        const SizedBox(height: 22),
        WeekCard(
          title: l10n.lastDays,
          color: Module.breath.color,
          values: [
            for (final d in lastDays(7))
              (data.breathLog[dayKey(d)] ?? 0).toDouble(),
          ],
          format: (v) => l10n.durationMinutes(v.round()),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 14, 6, 0),
          child: Text(
            l10n.breathNote,
            style: geist(14, 400, color: c.muted, height: 1.45),
          ),
        ),
      ],
    );
  }
}

/// A light that grows and shrinks at the pace of the breath.
class BreathPlayer extends StatefulWidget {
  const BreathPlayer({super.key, required this.rhythm, required this.minutes});

  final Rhythm rhythm;
  final int minutes;

  @override
  State<BreathPlayer> createState() => _BreathPlayerState();
}

class _BreathPlayerState extends State<BreathPlayer>
    with SingleTickerProviderStateMixin {
  static const _leadIn = 3.0;

  late final Ticker _ticker;
  final _time = ValueNotifier(-_leadIn);
  Duration _last = Duration.zero;
  int _phase = -1;
  bool _done = false;

  /// Whole breaths only, so nobody is cut off while exhaling.
  late final double _total =
      (widget.minutes * 60 / widget.rhythm.length).round() *
      widget.rhythm.length;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (_done) return;
    _time.value += min(dt, 0.1);
    final phase = _phaseAt(_time.value).$1;
    if (phase != _phase) {
      _phase = phase;
      HapticFeedback.lightImpact();
    }
    if (_time.value >= _total) {
      setState(() => _done = true);
      HapticFeedback.mediumImpact();
      unawaited(context.read<ModuleState>().logBreath(widget.minutes));
    }
  }

  /// Which phase it is (-1 while getting ready) and how far through.
  (int, double) _phaseAt(double t) {
    if (t < 0) return (-1, 1 + t / _leadIn);
    var left = t % widget.rhythm.length;
    for (final (i, p) in widget.rhythm.phases.indexed) {
      if (left < p) return (i, left / p);
      left -= p;
    }
    return (0, 0);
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
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: deepOverlay,
      child: Scaffold(
        backgroundColor: const Color(0xFF070C18),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: CircleButton(
                    icon: AppIcons.close,
                    label: l10n.close,
                    color: Colors.white10,
                    onColor: Colors.white,
                    onTap: () => Navigator.pop(context),
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) => ValueListenableBuilder(
                      valueListenable: _time,
                      builder: (context, t, _) {
                        final (phase, k) = _phaseAt(t);
                        final size = switch (phase) {
                          0 => Curves.easeInOutSine.transform(k),
                          1 => 1.0,
                          2 => 1 - Curves.easeInOutSine.transform(k),
                          _ => 0.0,
                        };
                        return CustomPaint(
                          size: box.biggest,
                          painter: _OrbPainter(_done ? 0.5 : size, t),
                          child: Center(
                            child: Semantics(
                              liveRegion: true,
                              child: Text(
                                _done
                                    ? l10n.wellDone
                                    : switch (phase) {
                                        -1 => l10n.getReady,
                                        0 => l10n.breatheIn,
                                        2 => l10n.breatheOut,
                                        _ => l10n.breatheHold,
                                      },
                                style: geist(26, 600, color: Colors.white),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                if (_done)
                  PrimaryButton(
                    label: l10n.close,
                    color: Colors.white,
                    onColor: const Color(0xFF070C18),
                    onTap: () => Navigator.pop(context),
                  )
                else
                  ValueListenableBuilder(
                    valueListenable: _time,
                    builder: (context, t, _) {
                      final left = max(0, (_total - max(0, t)).ceil());
                      return Text(
                        '${left ~/ 60}:${(left % 60).toString().padLeft(2, '0')}',
                        style: geist(
                          20,
                          500,
                          color: Colors.white70,
                          tabular: true,
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OrbPainter extends CustomPainter {
  _OrbPainter(this.fill, this.time);

  final double fill;
  final double time;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final most = min(size.width, size.height) * 0.46;
    final r = most * (0.42 + 0.58 * fill);
    // The widest it gets, as something to breathe towards.
    canvas.drawCircle(
      c,
      most,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.12),
    );
    const colors = [
      Color(0xFF1BA3B8),
      Color(0xFF3A7BFF),
      Color(0xFF7A5CFF),
      Color(0xFF2AD0B0),
      Color(0xFF4F97FA),
      Color(0xFF9A6BFF),
    ];
    for (var i = 0; i < 6; i++) {
      final a = i * pi / 3 + time * 0.12;
      final at = c + Offset(cos(a), sin(a)) * r * 0.36;
      canvas.drawCircle(
        at,
        r * 0.64,
        Paint()
          ..blendMode = BlendMode.screen
          ..shader = RadialGradient(
            colors: [
              colors[i].withValues(alpha: 0.62),
              colors[i].withValues(alpha: 0.26),
              colors[i].withValues(alpha: 0),
            ],
            stops: const [0, 0.62, 1],
          ).createShader(Rect.fromCircle(center: at, radius: r * 0.64)),
      );
    }
  }

  @override
  bool shouldRepaint(_OrbPainter old) => true;
}
