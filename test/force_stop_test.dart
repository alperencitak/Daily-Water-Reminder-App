import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remindertodrinkwaterapp/services/notification_service.dart';

import 'helpers.dart';

/// Android forgets the alarms of an app it force-stops. The notification
/// plugin keeps its own list and still reports them as pending.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Set<int> listed;
  late Set<int> alarms;
  late int calls;

  setUp(() {
    useMemoryStorage();
    mockNotifications();
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    listed = {};
    alarms = {};
    calls = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dexterous.com/flutter/local_notifications'),
          (call) async {
            switch (call.method) {
              case 'initialize':
                return true;
              case 'canScheduleExactNotifications':
                return false;
              case 'pendingNotificationRequests':
                return [
                  for (final id in listed) <Object?, Object?>{'id': id},
                ];
              case 'zonedSchedule':
                final id = (call.arguments as Map)['id'] as int;
                calls++;
                listed.add(id);
                alarms.add(id);
              case 'cancel':
                final id = (call.arguments as Map)['id'] as int;
                listed.remove(id);
                alarms.remove(id);
            }
            return null;
          },
        );
  });

  test('a new process brings back alarms that a force stop dropped', () async {
    await NotificationService.newProcess().rescheduleFromStorage();
    final planned = {...alarms};
    expect(planned, isNotEmpty);

    alarms.clear();
    await NotificationService.newProcess().rescheduleFromStorage();
    expect(alarms, planned);
    expect(listed, planned);
  });

  test('the same process leaves an unchanged schedule alone', () async {
    final service = NotificationService.newProcess();
    await service.rescheduleFromStorage();
    final before = calls;
    await service.rescheduleFromStorage();
    expect(calls, before);
  });
}
