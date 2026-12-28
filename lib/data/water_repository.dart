import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../content/language.dart';
import 'models.dart';

/// Persistent storage. Uses [SharedPreferencesAsync] (no in-memory cache) so the
/// UI isolate and background isolates (notification actions, widget, WorkManager)
/// always see each other's writes.
class WaterRepository {
  WaterRepository([SharedPreferencesAsync? prefs])
    : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;

  static const _settingsKey = 'settings';
  static const _dayPrefix = 'day_';
  static const migratedKey = 'migrated_native_v3';
  static const permissionAskedKey = 'permission_asked';
  static const onboardedKey = 'onboarded_v5';

  /// Changes to a day are read-modify-write. They run one after another, so two
  /// quick taps can't both start from the same state and lose a drink.
  static Future<void>? _last;

  static Future<T> _serial<T>(Future<T> Function() action) {
    final previous = _last;
    final run = previous == null ? action() : previous.then((_) => action());
    late final Future<void> mine;
    mine = run.then<void>((_) {}, onError: (_) {}).whenComplete(() {
      if (identical(_last, mine)) _last = null;
    });
    _last = mine;
    return run;
  }

  Future<AppSettings> loadSettings() async {
    final raw = await _prefs.getString(_settingsKey);
    var settings = const AppSettings();
    if (raw != null) {
      try {
        settings = AppSettings.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
      } catch (_) {
        // Damaged settings start over.
      }
    }
    chosenLanguage = settings.language;
    return settings;
  }

  Future<bool> hasSettings() async =>
      await _prefs.getString(_settingsKey) != null;

  Future<void> saveSettings(AppSettings settings) {
    chosenLanguage = settings.language;
    return _prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  /// [settings] give the goal of a day without a record, and always that of
  /// today.
  Future<DayLog> loadDay(DateTime day, AppSettings settings) async {
    final date = dateOnly(day);
    final fresh = DayLog(date: date, goalMl: settings.goalMl);
    final raw = await _prefs.getString('$_dayPrefix${dayKey(date)}');
    var log = fresh;
    if (raw != null) {
      try {
        log = DayLog.fromJson(date, jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        // A damaged record starts over.
      }
    }
    return date == dateOnly(appNow()) ? log.synced(settings) : log;
  }

  Future<void> _saveDay(DayLog log) => _prefs.setString(
    '$_dayPrefix${dayKey(log.date)}',
    jsonEncode(log.toJson()),
  );

  /// Applies [change] to the stored version of [day] and returns the result.
  Future<DayLog> updateDay(DateTime day, DayLog Function(DayLog) change) =>
      _serial(() async {
        final updated = change(await loadDay(day, await loadSettings()));
        await _saveDay(updated);
        return updated;
      });

  /// Every stored day, oldest first.
  Future<List<DayLog>> loadHistory() async {
    final keys = (await _prefs.getKeys())
        .where((k) => k.startsWith(_dayPrefix))
        .toSet();
    if (keys.isEmpty) return [];
    final all = await _prefs.getAll(allowList: keys);
    final logs = <DayLog>[];
    for (final MapEntry(:key, :value) in all.entries) {
      final date = DateTime.tryParse(key.substring(_dayPrefix.length));
      if (value is! String || date == null) continue;
      try {
        logs.add(
          DayLog.fromJson(date, jsonDecode(value) as Map<String, dynamic>),
        );
      } catch (_) {
        // One damaged day must not hide the others.
      }
    }
    logs.sort((a, b) => a.date.compareTo(b.date));
    return logs;
  }

  /// Logs a drink and returns the updated day. Past days keep their own goal.
  Future<DayLog> addDrink(int ml, {DateTime? at}) async {
    final time = at ?? appNow();
    return updateDay(
      time,
      (day) => day.copyWith(
        entries: _sorted([...day.entries, DrinkEntry(time, ml)]),
      ),
    );
  }

  Future<DayLog> removeEntry(DrinkEntry entry) => updateDay(
    entry.time,
    // Only the first match: two identical drinks are two drinks.
    (day) => day.copyWith(entries: [...day.entries]..remove(entry)),
  );

  Future<DayLog> restoreEntry(DrinkEntry entry) => updateDay(
    entry.time,
    (day) => day.copyWith(entries: _sorted([...day.entries, entry])),
  );

  static List<DrinkEntry> _sorted(List<DrinkEntry> entries) =>
      entries..sort((a, b) => a.time.compareTo(b.time));

  Future<String?> getString(String key) => _prefs.getString(key);

  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  Future<bool> getFlag(String key) async => await _prefs.getBool(key) ?? false;

  Future<void> setFlag(String key, bool value) => _prefs.setBool(key, value);
}
