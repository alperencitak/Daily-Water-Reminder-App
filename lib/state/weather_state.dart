import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';

import '../data/models.dart';
import '../data/places.dart';
import '../data/water_repository.dart';
import '../data/weather_api.dart';
import 'app_state.dart';
import 'premium_state.dart';

/// Today's heat, for a goal that follows the weather. Asks at most every
/// three hours, and only while the app is open.
class WeatherState extends ChangeNotifier with WidgetsBindingObserver {
  WeatherState(this._repo, this._water, this._premium, this._api);

  final WaterRepository _repo;
  final AppState _water;
  final PremiumState _premium;
  final WeatherApi _api;

  static const _placeKey = 'weather_place';
  static const _storeKey = 'weather_v1';
  static const _maxAge = Duration(hours: 3);

  Forecast? forecast;

  /// Chosen by the user. Until then nothing is asked.
  Place? place;
  bool busy = false;
  bool failed = false;

  bool get isOn => _premium.isPlus && _water.settings.heatRaisesGoal;

  Future<void> load() async {
    WidgetsBinding.instance.addObserver(this);
    place = Place.of(await _repo.getString(_placeKey));
    try {
      final raw = await _repo.getString(_storeKey);
      if (raw != null) {
        forecast = Forecast.fromStorage(
          jsonDecode(raw) as Map<String, dynamic>,
        );
      }
    } catch (e) {
      debugPrint('Weather: $e');
    }
    _water.addListener(refresh);
    _premium.addListener(refresh);
    await refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh();
  }

  Future<void> refresh() async {
    if (!isOn || place == null) {
      if (_water.today.extras.isNotEmpty) await _water.heatChanged(null);
      return;
    }
    final now = appNow();
    final known = forecast;
    final fresh =
        known != null &&
        known.date == dateOnly(now) &&
        now.difference(known.fetchedAt) < _maxAge;
    if (fresh) return _water.heatChanged(known.maxCelsius);
    // After a failure the next try comes with the next resume or change.
    if (busy || (_lastTry != null && now.difference(_lastTry!).inMinutes < 5)) {
      return;
    }
    await _fetch();
  }

  DateTime? _lastTry;

  Future<void> _fetch() async {
    final asked = place;
    if (asked == null) return;
    _lastTry = appNow();
    busy = true;
    failed = false;
    notifyListeners();
    try {
      // What is left of the day may be cooler than it has been.
      final next = (await _api.today(asked)).atLeast(forecast);
      if (asked != place) return;
      forecast = next;
      unawaited(_repo.setString(_storeKey, jsonEncode(next.toJson())));
    } on Exception {
      failed = true;
    }
    busy = false;
    notifyListeners();
    final known = forecast;
    if (known != null && known.date == dateOnly(appNow())) {
      await _water.heatChanged(known.maxCelsius);
    }
  }

  /// After a failure, when the user asks for it.
  Future<void> retry() async {
    if (isOn && !busy) await _fetch();
  }

  Future<void> choose(Place next) async {
    place = next;
    forecast = null;
    await _repo.setString(_placeKey, next.id);
    await _fetch();
  }

  /// Tests and the store screenshot tool.
  @visibleForTesting
  void debugSet(Forecast? forecast) {
    this.forecast = forecast;
    notifyListeners();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _water.removeListener(refresh);
    _premium.removeListener(refresh);
    super.dispose();
  }
}
