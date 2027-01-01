import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remindertodrinkwaterapp/data/models.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// A fresh, empty storage for every test.
void useMemoryStorage() => SharedPreferencesAsyncPlatform.instance =
    InMemorySharedPreferencesAsync.empty();

/// A day with drinks given as (hour, ml).
DayLog dayWith(
  DateTime date, {
  int goal = 2000,
  List<(int, int)> drinks = const [],
}) => DayLog(
  date: dateOnly(date),
  goalMl: goal,
  entries: [
    for (final (hour, ml) in drinks)
      DrinkEntry(DateTime(date.year, date.month, date.day, hour), ml),
  ],
);

/// [count] days ending the day before [today], each with its goal met.
List<DayLog> goalDays(DateTime today, int count, {int goal = 2000}) => [
  for (var i = count; i >= 1; i--)
    dayWith(
      DateTime(today.year, today.month, today.day - i),
      goal: goal,
      drinks: [(9, goal ~/ 2), (15, goal - goal ~/ 2)],
    ),
];

/// A system that takes every notification and shows none.
void mockNotifications() {
  AndroidFlutterLocalNotificationsPlugin.registerWith();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  for (final (channel, answer) in <(String, Object? Function(String))>[
    ('flutter_timezone', (_) => 'Europe/Istanbul'),
    ('home_widget', (_) => true),
    (
      'dexterous.com/flutter/local_notifications',
      (method) => switch (method) {
        'initialize' || 'areNotificationsEnabled' => true,
        'canScheduleExactNotifications' => false,
        'pendingNotificationRequests' => <Map<Object?, Object?>>[],
        _ => null,
      },
    ),
  ]) {
    messenger.setMockMethodCallHandler(
      MethodChannel(channel),
      (call) async => answer(call.method),
    );
  }
}
