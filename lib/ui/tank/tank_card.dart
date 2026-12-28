import 'dart:async';
import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../content/format.dart';
import '../../content/messages.dart';
import '../../data/models.dart';
import '../../data/pace.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../theme.dart';
import 'fish_painter.dart';
import 'swimmer.dart';
import 'tank_painter.dart';
import 'water_sim.dart';

/// The day at a glance: a glass tank that fills up with every drink. A puddle
/// in the morning, full to the brim when the goal is reached.
class TankCard extends StatefulWidget {
  const TankCard({super.key, this.height = 392});

  final double height;

  @override
  State<TankCard> createState() => _TankCardState();
}

class _TankCardState extends State<TankCard>
    with SingleTickerProviderStateMixin {
  final _sim = WaterSim();
  final _fish = Swimmer();
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  StreamSubscription<AccelerometerEvent>? _tilt;
  Timer? _clock;

  DrinkEntry? _lastEntry;
  bool _primed = false;

  /// What Bob is saying; null shows what is left to drink.
  String? _line;
  Timer? _quiet;

  Size _size = Size.zero;

  @override
  void initState() {
    super.initState();
    // The pace depends on the time.
    _clock = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      if (_ticker.isActive) _ticker.stop();
    } else if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _listenToTilt(bool wantsTilt) {
    if (wantsTilt && _tilt == null) {
      _tilt = accelerometerEventStream(
        samplingPeriod: SensorInterval.uiInterval,
      ).listen(_onTilt, onError: (Object _) {}, cancelOnError: true);
    } else if (!wantsTilt && _tilt != null) {
      _tilt!.cancel();
      _tilt = null;
      _sim.targetTilt = 0;
    }
  }

  void _onTilt(AccelerometerEvent e) {
    // Lying flat there is no "down" on the screen.
    final upright = sqrt(e.x * e.x + e.y * e.y);
    _sim.targetTilt = upright < 3 || e.y < 0
        ? 0
        : atan2(e.x, e.y).clamp(-0.22, 0.22);
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (_size.isEmpty) return;
    _fish.step(min(dt, 0.05), _room);
    _sim.step(dt);
  }

  /// A little smaller in the morning, so all of it fits into the puddle.
  double get _length =>
      _size.width * (0.232 + 0.038 * (_sim.level / 0.35).clamp(0, 1));

  /// Where the fish may be: under the surface, and clear of the writing.
  Rect get _room {
    final l = _length;
    final puddle = _sim.level < 0.3;
    final bottom = _size.height - (puddle ? l * 0.50 : 74 + l * 0.30);
    final top = max(_sim.restY + l * 0.44, 158 + l * 0.2);
    return Rect.fromLTRB(
      puddle ? _size.width * 0.60 : l * 0.95,
      min(top, bottom),
      _size.width - l * 0.95,
      bottom,
    );
  }

  @override
  void dispose() {
    _clock?.cancel();
    _quiet?.cancel();
    _tilt?.cancel();
    _ticker.dispose();
    _sim.dispose();
    super.dispose();
  }

  void _say(AppState state) {
    final now = appNow();
    final mood = state.settings.isAsleep(now)
        ? BobMood.night
        : state.today.goalMet
        ? BobMood.full
        : lagNow(state.today, state.settings, now) > worryingLag
        ? BobMood.low
        : BobMood.calm;
    String next;
    do {
      next = bobLine(mood, context.lang);
    } while (next == _line);
    _quiet?.cancel();
    _quiet = Timer(const Duration(seconds: 5), () {
      if (mounted) setState(() => _line = null);
    });
    setState(() => _line = next);
  }

  void _onTap(Offset at, AppState state) {
    HapticFeedback.selectionClick();
    if (!context.reduceMotion) {
      _sim.poke(at.dx, 200);
      if (at.dy > _sim.surface(at.dx)) {
        _sim.addBubbles(at.dx, at.dy, 4);
        _fish.call(at, _room);
      }
    }
    _say(state);
  }

  static const _emptyY = 0.8;
  static const _fullY = 0.03;

  /// How full the tank is drawn. A surface right behind the small writing would
  /// strike it through, so it stops a little above or below.
  double _levelFor(double progress, double scale) {
    final level = progress.clamp(0.0, 1.0);
    final height = _size.height;
    if (height == 0) return level;
    final (top, bottom) = TankPainter.smallLine(scale);
    final y = height * (_emptyY + (_fullY - _emptyY) * level);
    final above = top - 6;
    final below = bottom + 6;
    if (y <= above || y >= below) return level;
    final free = y - above < below - y ? above : below;
    return (free / height - _emptyY) / (_fullY - _emptyY);
  }

  /// Follows the log, however it changed: here, from a notification or the
  /// widget.
  void _follow(AppState state, double scale) {
    final today = state.today;
    _sim
      ..targetLevel = _levelFor(today.progress, scale)
      ..targetAmount = today.totalMl.toDouble();
    final lag = lagNow(today, state.settings, appNow());
    _fish.energy = (1 - lag * 1.6).clamp(0.3, 1.0);
    final last = state.today.entries.lastOrNull;
    final fresh =
        _primed &&
        last != null &&
        last != _lastEntry &&
        (_lastEntry == null || last.time.isAfter(_lastEntry!.time));
    if (!_primed && state.loaded) {
      _primed = true;
      _sim.settle();
    } else if (fresh && !context.reduceMotion) {
      final x = _size.width * 0.66;
      _sim.pour(x, Colors.white);
      _fish.call(Offset(x - _length * 0.4, _room.top), _room);
    }
    _lastEntry = last;
    if (context.reduceMotion) _sim.settle();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    final settings = state.settings;
    _listenToTilt(
      settings.tilt &&
          !context.reduceMotion &&
          TickerMode.valuesOf(context).enabled,
    );
    final volume = Volume(settings.unit, l10n.localeName);
    final now = appNow();
    final today = state.today;
    final behind = lagNow(today, settings, now) > worryingLag;
    final pace = paceNow(today, settings, now);

    final amount = volume.number(today.totalMl);
    final percent = percentText(today.progress, l10n.localeName);
    final goal = l10n.tankGoal(volume(today.goalMl));
    final left = max(0, today.goalMl - today.totalMl);
    // The pace is a guide, not a measurement.
    int roughly(int ml) => (ml / 50).round() * 50;
    final paceText = today.goalMet
        ? l10n.paceDone
        : switch (today.totalMl - pace) {
            final d when d < -settings.cupMl * 0.6 => l10n.paceBehind(
              volume(roughly(-d)),
            ),
            final d when d > settings.cupMl * 0.6 => l10n.paceAhead(
              volume(roughly(d)),
            ),
            _ => l10n.paceOn,
          };
    final title = today.goalMet ? l10n.tankFull : l10n.tankLeft(volume(left));
    final note = today.goalMet
        ? l10n.tankFullNote
        : today.totalMl == 0
        ? l10n.tankFirst
        : l10n.tankGlasses((left / settings.cupMl).ceil());

    final scale = (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(
      0.9,
      1.25,
    );
    return LayoutBuilder(
      builder: (context, box) {
        _size = Size(box.maxWidth, widget.height);
        _sim.layout(
          _size,
          emptyY: _size.height * _emptyY,
          fullY: _size.height * _fullY,
        );
        _follow(state, scale);
        if (context.reduceMotion) _fish.place(_room.center);
        return Semantics(
          button: true,
          label: l10n.tankSemantics(
            volume(today.totalMl),
            volume(today.goalMl),
            paceText,
            title,
            note,
          ),
          value: _line,
          liveRegion: _line != null,
          onTap: () => _say(state),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (d) => _onTap(d.localPosition, state),
            child: RepaintBoundary(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: CustomPaint(
                  size: _size,
                  painter: TankPainter(
                    sim: _sim,
                    fish: _fish,
                    fishPainter: FishPainter(
                      FishStyle.of(settings.fish).palette,
                    ),
                    length: _length,
                    hud: TankHud(
                      scale: scale,
                      number: volume.number,
                      amount: amount,
                      unit: volume.suffix,
                      percent: percent,
                      goal: goal,
                      pace: paceText,
                      progress: today.progress.clamp(0.0, 1.0),
                      expected: today.goalMet
                          ? null
                          : (pace / today.goalMl).clamp(0.0, 1.0),
                      title: title,
                      note: note,
                      line: _line,
                      behind: behind,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// "2 h 40 min", "45 min".
String durationText(AppLocalizations l10n, int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h == 0) return l10n.durationMinutes(m);
  return m == 0 ? l10n.durationHours(h) : l10n.durationBoth(h, m);
}
