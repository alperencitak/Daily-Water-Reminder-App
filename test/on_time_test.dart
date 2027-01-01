import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remindertodrinkwaterapp/data/models.dart';
import 'package:remindertodrinkwaterapp/data/water_repository.dart';
import 'package:remindertodrinkwaterapp/services/notification_service.dart';
import 'package:remindertodrinkwaterapp/state/app_state.dart';

import 'helpers.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;

  /// What the system answers, and the alarm modes the app asked for.
  late bool allowed;
  late bool answer;
  late List<String> modes;

  setUp(() {
    useMemoryStorage();
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    allowed = false;
    answer = false;
    modes = [];
    messenger
      ..setMockMethodCallHandler(
        const MethodChannel('flutter_timezone'),
        (call) async => 'Europe/Istanbul',
      )
      ..setMockMethodCallHandler(
        const MethodChannel('home_widget'),
        (call) async => true,
      )
      ..setMockMethodCallHandler(
        const MethodChannel('dexterous.com/flutter/local_notifications'),
        (call) async {
          switch (call.method) {
            case 'initialize' || 'areNotificationsEnabled':
              return true;
            case 'canScheduleExactNotifications':
              return allowed;
            case 'requestExactAlarmsPermission':
              return allowed = answer;
            case 'pendingNotificationRequests':
              return <Map<Object?, Object?>>[];
            case 'zonedSchedule':
              final android = (call.arguments as Map)['platformSpecifics'];
              modes.add((android as Map)['scheduleMode'] as String);
          }
          return null;
        },
      );
  });

  test(
    'reminders ring to the minute only while the system allows it',
    () async {
      final service = NotificationService.instance;
      final state = AppState(WaterRepository(), service);
      // Reminders around the clock, so there is always one to plan.
      state.settings = const AppSettings(wakeMinutes: 0, sleepMinutes: 1439);

      Future<Set<String>> planned() async {
        modes.clear();
        await service.reschedule(state.settings, state.today, streak: 0);
        return modes.toSet();
      }

      expect(await planned(), {'inexactAllowWhileIdle'});

      await state.setOnTime(true);
      expect(state.settings.onTime, false, reason: 'the user said no');
      expect(await planned(), {'inexactAllowWhileIdle'});

      answer = true;
      await state.setOnTime(true);
      expect(state.settings.onTime, true);
      expect(await planned(), {'exactAllowWhileIdle'});

      // Taken back in the system settings: still reminds, just less exactly.
      allowed = false;
      expect(await planned(), {'inexactAllowWhileIdle'});
    },
  );
}
