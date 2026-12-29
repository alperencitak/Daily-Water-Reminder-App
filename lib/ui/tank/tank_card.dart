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
import '../bob/bob.dart';
import '../bob/bob_clips.dart';
import '../theme.dart';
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
  final _bob = Bob();
  final _scenery = TankScenery();
  final _random = Random();
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  StreamSubscription<AccelerometerEvent>? _tilt;
  Timer? _clock;

  DrinkEntry? _lastEntry;
  bool _primed = false;
  bool _wasMet = false;

  /// What Bob is saying, and for how long he has been.
  String? _line;
  String? _lastLine;
  Timer? _quiet;
  double _lineAge = 0;
  double _lineWait = 0;

  /// Only what someone asked for by tapping is read out.
  bool _asked = false;

  /// Seconds until he says something by himself.
  double _untilRemark = 1.6;
  static DateTime? _greeted;

  double _scale = 1;
  bool _bubbled = false;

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
    final step = min(dt, 0.05);
    _bob.step(step, _room);
    if (_bob.isPushing != _bubbled) {
      _bubbled = !_bubbled;
      final at = _bob.position.translate(0, _bobSize * 0.32);
      if (_bubbled && at.dy > _sim.surface(at.dx)) {
        _sim.addBubbles(at.dx, at.dy, 4);
      }
    }
    _sim.step(dt);
    if (_line == null) {
      _untilRemark -= step;
      if (_untilRemark <= 0) _remark();
    } else {
      // He swims over and has waved before he starts.
      _lineWait += step;
      final there = _bob.isAt(_room.area.right) || _lineWait > 2.6;
      if (_lineAge > 0 || there && !_bob.isDue(BobClip.wave) || _lineWait > 8) {
        _lineAge += step;
      }
      if (_lineAge > _readingTime(_line!)) _hush();
    }
  }

  double get _bobSize => min(_size.width * 0.55, _size.height * 0.56);

  /// Where Bob may be: in the water, and clear of the writing.
  BobRoom get _room {
    final s = _bobSize;
    final Size(:width, :height) = _size;
    final writing = TankPainter.smallLine(_scale).$2;
    final (high, bottom, deep) = BobRoom.depth(
      s,
      _sim.restY,
      height - s * 0.37,
    );
    final top = max(high, writing + s * 0.38);
    final right = max(width / 2, width - s * 0.46);
    return BobRoom(
      Rect.fromLTRB(
        // Without enough water to swim he stays on his side.
        deep ? min(s * 0.62, right) : right - 6,
        min(top, bottom),
        right,
        bottom,
      ),
      corner: Offset(150 * _scale + s * 0.46, height - 66 * _scale - s * 0.44),
      deep: deep,
      stay: _line == null ? null : right,
    );
  }

  /// Something Bob says without being asked: hello now and then, a word in
  /// passing later on.
  void _remark() {
    final now = appNow();
    final hello =
        _greeted == null || now.difference(_greeted!).inMinutes.abs() >= 20;
    _untilRemark = 70 + _random.nextDouble() * 50;
    if (!mounted || !_primed) return;
    final state = context.read<AppState>();
    final mood = _moodOf(state);
    if (mood == BobMood.night) return;
    if (hello) _greeted = now;
    _say(
      mood == BobMood.calm && hello ? BobMood.hello : mood,
      clips: [
        if (mood == BobMood.calm || mood == BobMood.full) ...[
          if (hello) BobClip.wave,
          BobClip.talk,
        ],
      ],
    );
  }

  @override
  void dispose() {
    _clock?.cancel();
    _quiet?.cancel();
    _tilt?.cancel();
    _ticker.dispose();
    _bob.dispose();
    _scenery.dispose();
    _sim.dispose();
    super.dispose();
  }

  BobMood _moodOf(AppState state) =>
      bobMood(state.today, state.settings, appNow());

  void _say(
    BobMood mood, {
    List<BobClip> clips = const [],
    bool asked = false,
  }) {
    String next;
    do {
      next = bobLine(mood, context.lang);
    } while (next == _lastLine);
    _quiet?.cancel();
    if (context.reduceMotion) {
      _quiet = Timer(
        Duration(milliseconds: (_readingTime(next) * 1000).round()),
        _hush,
      );
    }
    if (!context.reduceMotion) _bob.perform(clips);
    setState(() {
      _asked = asked;
      _line = _lastLine = next;
      _lineAge = 0;
      _lineWait = 0;
    });
  }

  /// Seconds; longer lines take longer to read.
  static double _readingTime(String line) => 3.2 + line.length * 0.045;

  void _hush() {
    if (!mounted) return;
    setState(() {
      _line = null;
      _untilRemark = max(_untilRemark, 60);
    });
  }

  void _answer(AppState state) {
    final mood = _moodOf(state);
    _bob.drop();
    _say(
      mood,
      asked: true,
      clips: [
        if (mood == BobMood.calm || mood == BobMood.full) ...[
          BobClip.giggle,
          BobClip.talk,
        ],
      ],
    );
  }

  void _onTap(Offset at, AppState state) {
    HapticFeedback.selectionClick();
    if (!context.reduceMotion) {
      _sim.poke(at.dx, 200);
      if (at.dy > _sim.surface(at.dx)) {
        _sim.addBubbles(at.dx, at.dy, 4);
      }
    }
    _answer(state);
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
    _bob.posture = switch (_moodOf(state)) {
      BobMood.night => BobPosture.asleep,
      BobMood.low || BobMood.empty => BobPosture.sad,
      _ => BobPosture.up,
    };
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
      final done = today.goalMet && !_wasMet;
      if (done) {
        _sim
          ..splash(_size.width * 0.3, Colors.white, count: 16)
          ..splash(_size.width * 0.8, Colors.white, count: 16);
      }
      _bob
        ..drop()
        ..perform([
          if (done) ...[BobClip.cheer, BobClip.cheer] else BobClip.drink,
        ]);
      if (done || _random.nextDouble() < 0.4) {
        // Not in the middle of a build.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _say(done ? BobMood.goal : BobMood.thanks);
        });
      }
    }
    _wasMet = today.goalMet;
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
        _scale = scale;
        if (context.reduceMotion) _bob.place(_room.area.centerRight);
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
          liveRegion: _line != null && _asked,
          onTap: () => _answer(state),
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
                    scenery: _scenery,
                    bob: _bob,
                    bobSize: _bobSize,
                    look: TankLook.of(context),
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
                      lineRight: _room.area.right - _bobSize * 0.25,
                      lineAge: () => context.reduceMotion ? 1 : _lineAge,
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
