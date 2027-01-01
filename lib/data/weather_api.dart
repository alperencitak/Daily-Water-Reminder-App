import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';
import 'places.dart';

/// Temperatures from MET Norway: free for every kind of app, without a key, under
/// CC BY 4.0 (the app names the source). Their terms ask for a client that says
/// who it is, rounded positions and no needless downloads; WeatherState asks at
/// most every three hours. Above 20 requests a second over all phones together
/// they want a caching server in between.
class WeatherApi {
  WeatherApi({http.Client? client}) : _http = client ?? http.Client();

  final http.Client _http;

  /// A website or address where MET Norway can reach the makers of the app, set
  /// at build time: --dart-define=WEATHER_CONTACT=example.com
  static const _contact = String.fromEnvironment('WEATHER_CONTACT');
  static const _agent = 'WaterReminder/5.0 $_contact';

  /// The warmest hour of what is left of today at [place]. Throws an [Exception]
  /// if there is no usable answer.
  Future<Forecast> today(Place place) async {
    final response = await _http
        .get(
          Uri.https('api.met.no', '/weatherapi/locationforecast/2.0/compact', {
            'lat': '${place.lat}',
            'lon': '${place.lon}',
          }),
          headers: {'user-agent': _agent.trim(), 'accept': 'application/json'},
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw http.ClientException('Weather: ${response.statusCode}');
    }
    final now = appNow();
    final max = _warmest(response.body, place.lon, now);
    if (max == null) throw const FormatException('Weather: no hours for today');
    return Forecast(date: dateOnly(now), maxCelsius: max, fetchedAt: now);
  }

  static double? _warmest(String body, double longitude, DateTime now) {
    // The local day, near enough: the sun moves 15 degrees an hour.
    final offset = Duration(hours: (longitude / 15).round());
    DateTime day(DateTime t) => dateOnly(t.toUtc().add(offset));
    double? max;
    try {
      final hours =
          ((jsonDecode(body) as Map)['properties'] as Map)['timeseries']
              as List;
      for (final hour in hours.cast<Map>()) {
        if (day(DateTime.parse(hour['time'] as String)) != day(now)) continue;
        final celsius =
            (((hour['data'] as Map)['instant'] as Map)['details']
                    as Map)['air_temperature']
                as num?;
        if (celsius != null && (max == null || celsius > max)) {
          max = celsius.toDouble();
        }
      }
    } on TypeError {
      throw const FormatException('Weather: unknown answer');
    }
    return max;
  }
}
