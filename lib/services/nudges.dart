import 'dart:convert';

import '../data/models.dart';
import '../data/water_repository.dart';

/// Something the app suggests by itself.
enum Nudge { widget, plus }

/// Decides when a suggestion is welcome. At most one every four days, the
/// widget three times in all, Plus every twelve days.
class Nudges {
  Nudges(this._repo);

  final WaterRepository _repo;

  static const _key = 'nudges';

  /// Days between two suggestions of any kind.
  static const _gap = 4;

  /// Days of use before the first one.
  static const _firstWidget = 1;
  static const _firstPlus = 3;

  /// Days until the widget is suggested again.
  static const _widgetAgain = [10, 30];
  static const _plusAgain = 12;

  Future<Map<String, dynamic>> _load() async {
    try {
      final raw = await _repo.getString(_key);
      if (raw != null) return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      // A damaged record starts over.
    }
    return {};
  }

  /// Whole days from the stored date under [key] to [now]; null without one.
  static int? _daysSince(Map<String, dynamic> log, String key, DateTime now) {
    final then = DateTime.tryParse(log[key] as String? ?? '');
    if (then == null) return null;
    final today = DateTime.utc(now.year, now.month, now.day);
    return today
        .difference(DateTime.utc(then.year, then.month, then.day))
        .inDays;
  }

  /// What to suggest now, if anything. The first call starts the clock.
  Future<Nudge?> due(
    DateTime now, {
    required bool plus,
    required Future<bool> Function() canAddWidget,
  }) async {
    final log = await _load();
    final used = _daysSince(log, 'first', now);
    if (used == null) {
      await _save({...log, 'first': dayKey(now)});
      return null;
    }
    if ((_daysSince(log, 'last', now) ?? _gap) < _gap) return null;

    final widgets = log['widgets'] as int? ?? 0;
    final widgetReady =
        used >= _firstWidget &&
        widgets <= _widgetAgain.length &&
        (widgets == 0 ||
            (_daysSince(log, 'widgetAt', now) ?? 0) >=
                _widgetAgain[widgets - 1]);
    if (widgetReady && await canAddWidget()) return Nudge.widget;

    final plusReady =
        !plus &&
        used >= _firstPlus &&
        (_daysSince(log, 'plusAt', now) ?? _plusAgain) >= _plusAgain;
    return plusReady ? Nudge.plus : null;
  }

  Future<void> shown(Nudge nudge, DateTime now) async {
    final log = await _load();
    final day = dayKey(now);
    await _save({
      ...log,
      'last': day,
      if (nudge == Nudge.widget) ...{
        'widgetAt': day,
        'widgets': (log['widgets'] as int? ?? 0) + 1,
      } else
        'plusAt': day,
    });
  }

  Future<void> _save(Map<String, dynamic> log) =>
      _repo.setString(_key, jsonEncode(log));
}
