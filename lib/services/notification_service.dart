import 'dart:convert';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../content/bilingual.dart';
import '../content/format.dart';
import '../content/language.dart';
import '../content/messages.dart';
import '../data/models.dart';
import '../data/stats.dart';
import '../data/water_repository.dart';
import '../l10n/app_localizations.dart';
import '../modules/module.dart';
import '../modules/module_data.dart';
import '../modules/module_state.dart';
import 'home_widget_service.dart';
import 'reminder_planner.dart';

const _waterChannel = 'reminder_notifications'; // same id as the native app, keeps user's channel settings
const _extrasChannel = 'extras';
const _analysisChannel = 'analysis';

const _actionDrink = 'drink';
const _actionSnooze = 'snooze';
const _actionDone = 'done';

// Pictures of Bob, in drawable-nodpi.
const _bobDrink = 'bob_drink';
const _bobSad = 'bob_sad';
const _bobCheer = 'bob_cheer';
const _bobWave = 'bob_wave';

/// Every kind of notification has its own range of ids, so one can be planned
/// again without touching the others.
enum _Group {
  water(1, 899999),
  snooze(900000, 908999),
  goal(909000, 909999),
  move(910000, 919999),
  eyes(920000, 929999),
  vitamins(930000, 939999),
  fasting(940000, 949999),
  analysis(950000, 959999);

  const _Group(this.first, this.last);

  final int first;
  final int last;

  bool owns(int id) => id >= first && id <= last;
}

const _waterSignature = 'schedule_signature';
const _moduleSignature = 'module_schedule_signature';

/// Called by the plugin in a background isolate when a notification action
/// (e.g. "I drank 200 ml") is tapped while the app isn't running.
@pragma('vm:entry-point')
Future<void> onBackgroundNotificationResponse(
  NotificationResponse response,
) async {
  DartPluginRegistrant.ensureInitialized();
  await NotificationService.instance.init();
  await NotificationService.instance.handleAction(response);
}

class NotificationService {
  NotificationService._();

  /// What a newly started process has: nothing registered yet.
  @visibleForTesting
  NotificationService.newProcess();

  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  final _repo = WaterRepository();
  bool _initialized = false;

  /// Whether this process has registered its alarms. Android drops them all
  /// when it force-stops an app, but the plugin still lists them as pending.
  /// A new process therefore registers them again instead of trusting the list.
  bool _waterRegistered = false;
  bool _modulesRegistered = false;

  final _dataListeners = <VoidCallback>[];

  /// [listener] is called (in the UI isolate) after a notification action
  /// changed stored data.
  void onDataChanged(VoidCallback listener) => _dataListeners.add(listener);

  /// What the user tapped, for the app to open the matching page. Holds the
  /// payload until someone takes it.
  final opened = ValueNotifier<String?>(null);

  Future<void> init() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      // Unknown zone id: use a fixed zone with the device's current offset.
      final hours = DateTime.now().timeZoneOffset.inHours;
      final name = hours == 0
          ? 'Etc/UTC'
          : 'Etc/GMT${hours > 0 ? '-' : '+'}${hours.abs()}';
      tz.setLocalLocation(tz.getLocation(name));
    }

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('ic_stat_water'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: _onResponse,
      onDidReceiveBackgroundNotificationResponse:
          onBackgroundNotificationResponse,
    );
    _initialized = true;
  }

  Future<void> _onResponse(NotificationResponse response) async {
    if (response.actionId == null) {
      opened.value = response.payload;
    } else if (await handleAction(response)) {
      for (final listener in _dataListeners) {
        listener();
      }
    }
  }

  /// The notification that started the app, if any.
  Future<void> readLaunch() async {
    try {
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        final response = launch?.notificationResponse;
        if (response?.actionId == null) opened.value = response?.payload;
      }
    } catch (e) {
      debugPrint('Launch details: $e');
    }
  }

  AppLocalizations get _l10n => systemLocalizations();

  String get _languageCode => _l10n.localeName;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  Future<bool> areEnabled() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await _android?.areNotificationsEnabled() ?? false;
    }
    final perms = await _ios?.checkPermissions();
    return perms?.isEnabled ?? true;
  }

  Future<bool> requestPermission() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await _android?.requestNotificationsPermission() ?? false;
    }
    return await _ios?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ) ??
        false;
  }

  /// Whether the system lets reminders ring to the minute.
  Future<bool> canBeOnTime() async {
    try {
      return await _android?.canScheduleExactNotifications() ?? true;
    } on PlatformException catch (e) {
      debugPrint('Exact alarms: $e');
      return false;
    }
  }

  /// Opens the system page that allows it, if needed. Returns the result.
  Future<bool> requestOnTime() async {
    try {
      return await _android?.requestExactAlarmsPermission() ?? true;
    } on PlatformException catch (e) {
      debugPrint('Exact alarms: $e');
      return false;
    }
  }

  Future<AndroidScheduleMode> _mode(AppSettings settings) async =>
      settings.onTime && await canBeOnTime()
      ? AndroidScheduleMode.exactAllowWhileIdle
      : AndroidScheduleMode.inexactAllowWhileIdle;

  /// Bob comes along with every word about water: [bob] is his picture.
  NotificationDetails _waterDetails(
    AppSettings settings,
    int ml, {
    String bob = _bobDrink,
  }) {
    final l10n = _l10n;
    final amount = Volume(settings.unit, l10n.localeName)(ml);
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _waterChannel,
        l10n.notifChannelName,
        channelDescription: l10n.notifChannelDesc,
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
        icon: 'ic_stat_water',
        largeIcon: DrawableResourceAndroidBitmap(bob),
        color: const Color(0xFF1F94E0),
        styleInformation: const DefaultStyleInformation(true, true),
        actions: [
          AndroidNotificationAction(
            _actionDrink,
            l10n.notifActionDrink(amount),
            icon: const DrawableResourceAndroidBitmap('ic_action_drink'),
          ),
          AndroidNotificationAction(_actionSnooze, l10n.notifActionSnooze),
        ],
      ),
      iOS: const DarwinNotificationDetails(),
    );
  }

  /// For breaks, vitamins and the fasting timer; [action] is its one button.
  NotificationDetails _extrasDetails(String? action, {String? bob}) {
    final l10n = _l10n;
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _extrasChannel,
        l10n.notifExtrasName,
        channelDescription: l10n.notifExtrasDesc,
        category: AndroidNotificationCategory.reminder,
        icon: 'ic_stat_water',
        largeIcon: bob == null ? null : DrawableResourceAndroidBitmap(bob),
        color: const Color(0xFF1F94E0),
        styleInformation: const DefaultStyleInformation(true, true),
        actions: [
          if (action != null) AndroidNotificationAction(_actionDone, action),
        ],
      ),
      iOS: const DarwinNotificationDetails(),
    );
  }

  NotificationDetails _analysisDetails() {
    final l10n = _l10n;
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _analysisChannel,
        l10n.notifAnalysisName,
        channelDescription: l10n.notifAnalysisDesc,
        icon: 'ic_stat_water',
        color: const Color(0xFF1F94E0),
        styleInformation: const DefaultStyleInformation(true, true),
      ),
      iOS: const DarwinNotificationDetails(),
    );
  }

  /// Brings all schedules up to date with what is stored. Safe to call often:
  /// on start, resume, after drinking, after setting changes, and from the
  /// periodic background task.
  Future<void> rescheduleFromStorage() async {
    final settings = await _repo.loadSettings();
    final today = await _repo.loadDay(DateTime.now(), settings);
    final streak = await _currentStreak();
    await reschedule(settings, today, streak: streak);
    await scheduleModules();
    await pushToHomeWidget(settings, today, streak);
  }

  Future<int> _currentStreak() async =>
      WaterStats.from(await _repo.loadHistory(), DateTime.now()).currentStreak;

  /// One at a time; a burst of calls (start + resume + worker) shouldn't
  /// interleave cancel and schedule.
  Future<void> _enqueue(Future<void> Function() action) {
    final run = _queue.then((_) => action());
    return _queue = run.catchError(
      (Object e) => debugPrint('Reschedule failed: $e'),
    );
  }

  Future<void> _queue = Future.value();

  Future<void> reschedule(
    AppSettings settings,
    DayLog today, {
    required int streak,
  }) => _enqueue(() => _scheduleWater(settings, today, streak));

  /// Plans breaks, vitamins, the fasting timer and the analysis note. Reads
  /// what isn't given from storage.
  Future<void> scheduleModules([ModuleData? data]) => _enqueue(() async {
    await _scheduleModules(
      data ?? await loadModuleData(_repo),
      await _repo.loadSettings(),
    );
  });

  Future<List<int>> _pending(bool Function(int id) test) async => [
    for (final r in await _plugin.pendingNotificationRequests())
      if (test(r.id)) r.id,
  ];

  Future<void> _at(
    int id,
    DateTime t, {
    required NotificationDetails details,
    required String title,
    required String body,
    required String payload,
    required AndroidScheduleMode mode,
  }) => _plugin.zonedSchedule(
    id: id,
    scheduledDate: tz.TZDateTime(
      tz.local,
      t.year,
      t.month,
      t.day,
      t.hour,
      t.minute,
    ),
    notificationDetails: details,
    androidScheduleMode: mode,
    title: title,
    body: body,
    payload: payload,
  );

  Future<void> _scheduleWater(
    AppSettings settings,
    DayLog today,
    int streak,
  ) async {
    await init();
    final plan = planReminders(
      settings: settings,
      today: today,
      now: DateTime.now(),
      streak: streak,
    );

    final mode = await _mode(settings);

    // Everything the plan depends on besides the clock. If it's unchanged and
    // this process registered the reminders, the schedule is already right.
    final signature = jsonEncode([
      settings.toJson(),
      dayKey(today.date),
      today.goalMl,
      today.skipped.toList(),
      today.goalMet,
      today.lastDrink?.millisecondsSinceEpoch,
      _languageCode,
      streak,
      mode.name,
    ]);
    final pending = await _pending(_Group.water.owns);
    if (_waterRegistered &&
        pending.length == plan.length &&
        await _repo.getString(_waterSignature) == signature) {
      return;
    }

    for (final id in pending) {
      await _plugin.cancel(id: id);
    }
    await _repo.setString(_waterSignature, signature);

    final l10n = _l10n;
    final volume = Volume(settings.unit, l10n.localeName);
    final deck = MessageDeck(reminderMessages(settings.tone));
    final waits = MessageDeck(bobWaits);
    final funny = settings.tone == ReminderTone.funny;
    var id = _Group.water.first;
    for (final reminder in plan) {
      final ml = reminder.ml ?? settings.cupMl;
      final message = deck.next().of(_languageCode);
      final activity = reminder.activity?.title.of(_languageCode) ?? '';
      await _at(
        id++,
        reminder.time,
        details: _waterDetails(
          settings,
          ml,
          bob: switch (reminder.kind) {
            ReminderKind.empty || ReminderKind.streakSaver => _bobSad,
            ReminderKind.morning => _bobWave,
            _ => _bobDrink,
          },
        ),
        title: switch (reminder.kind) {
          ReminderKind.morning => l10n.notifMorningTitle,
          ReminderKind.streakSaver => l10n.notifStreakTitle(streak),
          ReminderKind.empty => l10n.notifEmptyTitle,
          ReminderKind.beforeActivity => l10n.notifBeforeTitle(activity),
          ReminderKind.afterActivity => l10n.notifAfterTitle(activity),
          ReminderKind.regular =>
            reminder.ml == null
                ? l10n.notifTitle
                : l10n.notifPlanTitle(volume(ml)),
        },
        body: switch (reminder.kind) {
          ReminderKind.morning when !funny => l10n.notifMorningBody,
          ReminderKind.streakSaver => l10n.notifStreakBody,
          ReminderKind.empty => waits.next().of(_languageCode),
          ReminderKind.beforeActivity => l10n.notifBeforeBody,
          ReminderKind.afterActivity => l10n.notifAfterBody(volume(ml)),
          _ => message,
        },
        payload: 'water:$ml',
        mode: mode,
      );
    }
    _waterRegistered = true;
  }

  Future<void> _scheduleModules(ModuleData data, AppSettings settings) async {
    await init();
    final now = DateTime.now();
    final paused = settings.pausedUntil;
    final from = paused != null && paused.isAfter(now) ? paused : now;
    final l10n = _l10n;
    final plan =
        <
          ({
            int id,
            DateTime at,
            NotificationDetails details,
            String title,
            String body,
            String payload,
          })
        >[];

    void breaks(Module m, BreakPlan b, _Group group, List<Bi> messages) {
      if (!data.has(m)) return;
      final deck = MessageDeck(messages);
      final details = _extrasDetails(l10n.notifActionDone);
      for (final (i, at) in b.next(from).indexed) {
        plan.add((
          id: group.first + i,
          at: at,
          details: details,
          title: m.title.of(_languageCode),
          body: deck.next().of(_languageCode),
          payload: m.name,
        ));
      }
    }

    breaks(Module.move, data.move, _Group.move, moveMessages);
    breaks(Module.eyes, data.eyes, _Group.eyes, eyeMessages);

    if (data.has(Module.vitamins)) {
      final taken = data.taken[dayKey(now)] ?? const <int>{};
      final details = _extrasDetails(l10n.notifActionTaken);
      for (final (i, v) in data.vitamins.indexed) {
        for (var d = 0; d < 5; d++) {
          final at = DateTime(now.year, now.month, now.day + d, 0, v.minutes);
          if (!at.isAfter(from) || (d == 0 && taken.contains(v.id))) continue;
          plan.add((
            id: _Group.vitamins.first + i * 10 + d,
            at: at,
            details: details,
            title: v.name,
            body: l10n.notifVitaminBody,
            payload: 'vitamins:${v.id}',
          ));
        }
      }
    }

    final fastEnd = data.fastEnd;
    if (data.has(Module.fasting) && fastEnd != null && fastEnd.isAfter(now)) {
      plan.add((
        id: _Group.fasting.first,
        at: fastEnd,
        details: _extrasDetails(null),
        title: l10n.notifFastTitle(data.fastHours),
        body: l10n.notifFastBody,
        payload: Module.fasting.name,
      ));
    }

    if (settings.analysisReminder) {
      final monday = DateTime(
        now.year,
        now.month,
        now.day + (8 - now.weekday) % 7,
        9,
        30,
      );
      final week = monday.isAfter(now)
          ? monday
          : DateTime(monday.year, monday.month, monday.day + 7, 9, 30);
      final month = DateTime(now.year, now.month + 1, 1, 10);
      plan.add((
        id: _Group.analysis.first,
        at: week,
        details: _analysisDetails(),
        title: l10n.notifWeekTitle,
        body: l10n.notifWeekBody,
        payload: 'analysis:week',
      ));
      // Two on one morning would be noise.
      if (dateOnly(month) != dateOnly(week)) {
        plan.add((
          id: _Group.analysis.first + 1,
          at: month,
          details: _analysisDetails(),
          title: l10n.notifMonthTitle,
          body: l10n.notifMonthBody,
          payload: 'analysis:month',
        ));
      }
    }

    final mode = await _mode(settings);
    final signature = jsonEncode([
      for (final p in plan) [p.id, p.at.millisecondsSinceEpoch, p.title],
      _languageCode,
      mode.name,
    ]);
    final pending = await _pending((id) => id >= _Group.move.first);
    if (_modulesRegistered &&
        pending.length == plan.length &&
        await _repo.getString(_moduleSignature) == signature) {
      return;
    }
    for (final id in pending) {
      await _plugin.cancel(id: id);
    }
    await _repo.setString(_moduleSignature, signature);
    for (final p in plan) {
      await _at(
        p.id,
        p.at,
        details: p.details,
        title: p.title,
        body: p.body,
        payload: p.payload,
        mode: mode,
      );
    }
    _modulesRegistered = true;
  }

  /// Logs one glass of water from outside the app (notification or widget).
  Future<void> logOutsideApp([int? ml]) async {
    final settings = await _repo.loadSettings();
    final before = await _repo.loadDay(DateTime.now(), settings);
    final today = await _repo.addDrink(ml ?? settings.cupMl);
    final streak = await _currentStreak();
    await reschedule(settings, today, streak: streak);
    await pushToHomeWidget(settings, today, streak);
    if (today.goalMet && !before.goalMet) await _celebrate();
  }

  /// Bob is happy even when nobody has the app open.
  Future<void> _celebrate() async {
    await init();
    final l10n = _l10n;
    await _plugin.show(
      id: _Group.goal.first,
      title: l10n.notifGoalTitle,
      body: l10n.notifGoalBody,
      notificationDetails: _extrasDetails(null, bob: _bobCheer),
      payload: 'water',
    );
  }

  /// Handles notification buttons. Returns true if stored data changed.
  Future<bool> handleAction(NotificationResponse response) async {
    final (kind, value) = switch ((response.payload ?? '').split(':')) {
      [final kind, final value] => (kind, int.tryParse(value)),
      [final kind] => (kind, null),
      _ => ('', null),
    };
    switch (response.actionId) {
      case _actionDrink:
        await logOutsideApp(value);
        return true;
      case _actionSnooze:
        final settings = await _repo.loadSettings();
        final ml = value ?? settings.cupMl;
        await _plugin.zonedSchedule(
          id: _Group.snooze.first,
          scheduledDate: tz.TZDateTime.now(tz.local)
              .add(const Duration(minutes: 15)),
          notificationDetails: _waterDetails(settings, ml),
          androidScheduleMode: await _mode(settings),
          title: _l10n.notifTitle,
          body: pickRandom(reminderMessages(settings.tone)).of(_languageCode),
          payload: 'water:$ml',
        );
        return false;
      case _actionDone:
        final data = await loadModuleData(_repo);
        final next = switch (Module.values.asNameMap()[kind]) {
          Module.move => withBreak(data, Module.move),
          Module.eyes => withBreak(data, Module.eyes),
          Module.vitamins when value != null => withTaken(data, value, true),
          _ => null,
        };
        if (next == null) return false;
        await saveModuleData(_repo, next);
        await scheduleModules(next);
        return true;
      default:
        return false;
    }
  }
}
