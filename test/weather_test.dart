import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:remindertodrinkwaterapp/ai/ai_client.dart';
import 'package:remindertodrinkwaterapp/data/activities.dart';
import 'package:remindertodrinkwaterapp/data/models.dart';
import 'package:remindertodrinkwaterapp/data/places.dart';
import 'package:remindertodrinkwaterapp/data/water_repository.dart';
import 'package:remindertodrinkwaterapp/data/weather_api.dart';
import 'package:remindertodrinkwaterapp/services/notification_service.dart';
import 'package:remindertodrinkwaterapp/state/app_state.dart';
import 'package:remindertodrinkwaterapp/state/premium_state.dart';
import 'package:remindertodrinkwaterapp/state/weather_state.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<http.Request> asked;
  late double degrees;
  late bool online;
  late int status;
  late DateTime now;
  late AppState water;
  late PremiumState premium;

  setUp(() {
    useMemoryStorage();
    mockNotifications();
    asked = [];
    degrees = 31.4;
    online = true;
    status = 200;
    now = DateTime(2026, 7, 9, 10);
    appNow = () => now;
  });
  tearDown(() => appNow = DateTime.now);

  Future<WeatherState> start({
    bool plus = true,
    bool on = true,
    String? city = 'İzmir',
  }) async {
    final repo = WaterRepository();
    if (city != null) await repo.setString('weather_place', city);
    await repo.saveSettings(
      AppSettings(goalMl: 2000, adaptive: plus, heatRaisesGoal: on),
    );
    final api = WeatherApi(
      client: MockClient((request) async {
        asked.add(request);
        if (!online) throw http.ClientException('offline');
        Map<String, Object> hour(int ahead, double celsius) => {
          'time': now.add(Duration(hours: ahead)).toUtc().toIso8601String(),
          'data': {
            'instant': {
              'details': {'air_temperature': celsius},
            },
          },
        };
        return http.Response(
          jsonEncode({
            'properties': {
              // Tomorrow's heat has no say in today's goal.
              'timeseries': [
                hour(0, degrees - 4),
                hour(3, degrees),
                hour(30, 44),
              ],
            },
          }),
          status,
        );
      }),
    );
    final state = water = AppState(repo, NotificationService.instance);
    await water.refresh();
    water.loaded = true;
    // ignore: invalid_use_of_visible_for_testing_member
    premium = PremiumState(repo, AiClient(repo))..debugSet(plus: plus);
    final weather = WeatherState(repo, water, premium, api);
    addTearDown(() {
      weather.dispose();
      state.dispose();
    });
    await weather.load();
    return weather;
  }

  int? heatMl() => water.today.extra(ExtraSource.weather)?.ml;

  test('a hot day raises the goal', () async {
    final weather = await start();
    final request = asked.single;
    expect(request.url.host, 'api.met.no');
    // MET Norway turns away clients that don't say who they are.
    expect(request.headers['user-agent'], startsWith('WaterReminder/'));
    expect(weather.forecast!.maxCelsius, 31.4);
    expect(heatMl(), 300);
    expect(water.today.goalMl, 2300);
  });

  test('nothing is asked before a city is chosen', () async {
    final weather = await start(city: null);
    expect(asked, isEmpty);
    expect(weather.failed, isFalse);
    await weather.choose(Place.of('İzmir')!);
    expect(asked, hasLength(1));
    expect(heatMl(), 300);
  });

  test('nothing is asked without Plus or while it is switched off', () async {
    await start(plus: false);
    await start(on: false);
    expect(asked, isEmpty);
    expect(heatMl(), isNull);
  });

  test('asks again after three hours and keeps the warmest reading', () async {
    final weather = await start();
    degrees = 22;
    now = now.add(const Duration(hours: 2));
    await weather.refresh();
    expect(asked, hasLength(1));
    now = now.add(const Duration(hours: 2));
    await weather.refresh();
    expect(asked, hasLength(2));
    expect(heatMl(), 300);

    // The next day starts over.
    now = DateTime(2026, 7, 10, 8);
    await water.refresh();
    await pumpEventQueue();
    expect(asked, hasLength(3));
    expect(heatMl(), isNull);
  });

  test('without a connection it says so and tries again when asked', () async {
    online = false;
    final weather = await start();
    expect(weather.failed, isTrue);
    expect(water.today.goalMl, 2000);
    // Not with every change.
    await weather.refresh();
    expect(asked, hasLength(1));
    online = true;
    await weather.retry();
    expect(weather.failed, isFalse);
    expect(heatMl(), 300);
  });

  test('an answer that makes no sense counts as a failure', () async {
    status = 429;
    final weather = await start();
    expect(weather.failed, isTrue);
    expect(water.today.goalMl, 2000);
  });

  test('a chosen city is sent and remembered', () async {
    final weather = await start();
    degrees = 37;
    final antalya = Place.of('Antalya')!;
    await weather.choose(antalya);
    expect(asked.last.url.queryParameters, {'lat': '36.9', 'lon': '30.7'});
    expect(heatMl(), 600);
    expect((await start(city: null)).place, antalya);
  });

  test('when Plus ends, the heat no longer counts', () async {
    await start();
    expect(heatMl(), 300);
    // ignore: invalid_use_of_visible_for_testing_member
    premium.debugSet(plus: false);
    await pumpEventQueue();
    expect(heatMl(), isNull);
    expect(water.today.goalMl, 2000);
  });

  test('every place has its own name and a possible position', () {
    expect({for (final p in places) p.id}, hasLength(places.length));
    for (final p in places) {
      expect(p.lat, inInclusiveRange(-60, 70), reason: p.id);
      expect(p.lon, inInclusiveRange(-180, 180), reason: p.id);
      expect(p.name.tr.trim(), isNotEmpty);
    }
    expect(
      places.where((p) => p.lon > 25 && p.lon < 45).length,
      greaterThan(80),
    );
  });
}
