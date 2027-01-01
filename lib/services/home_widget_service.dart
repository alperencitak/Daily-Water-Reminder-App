import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import '../content/format.dart';
import '../content/language.dart';
import '../data/models.dart';
import 'notification_service.dart';

const _provider =
    'com.alperencitak.remindertodrinkwaterapp.widget.WaterWidgetProvider';

bool get _supported =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// Runs in a background isolate when "+" on the home screen widget is tapped.
@pragma('vm:entry-point')
Future<void> onHomeWidgetAction(Uri? uri) async {
  if (uri?.host != 'drink') return;
  DartPluginRegistrant.ensureInitialized();
  await NotificationService.instance.init();
  await NotificationService.instance.logOutsideApp();
}

Future<void> registerHomeWidget() async {
  if (!_supported) return;
  await HomeWidget.registerInteractivityCallback(onHomeWidgetAction);
}

/// Whether the launcher can add the widget when the app asks for it.
Future<bool> canPinHomeWidget() async {
  if (!_supported) return false;
  try {
    return await HomeWidget.isRequestPinWidgetSupported() ?? false;
  } on Exception {
    return false;
  }
}

/// Whether the widget is worth suggesting: possible, and not there yet.
Future<bool> canSuggestHomeWidget() async {
  if (!await canPinHomeWidget()) return false;
  try {
    return (await HomeWidget.getInstalledWidgets()).isEmpty;
  } on Exception {
    return false;
  }
}

/// Opens the system's "add to home screen" dialog.
Future<void> pinHomeWidget() =>
    HomeWidget.requestPinWidget(qualifiedAndroidName: _provider);

/// Sends finished texts to the native widget, which only has to draw them.
Future<void> pushToHomeWidget(
  AppSettings settings,
  DayLog today,
  int streak,
) async {
  if (!_supported) return;
  final l10n = systemLocalizations();
  final volume = Volume(settings.unit, l10n.localeName);
  try {
    await Future.wait([
      HomeWidget.saveWidgetData('day', dayKey(today.date)),
      HomeWidget.saveWidgetData('amount', volume.number(today.totalMl)),
      HomeWidget.saveWidgetData('goal', '/ ${volume(today.goalMl)}'),
      HomeWidget.saveWidgetData(
        'percent',
        (today.progress * 100).round().clamp(0, 100),
      ),
      HomeWidget.saveWidgetData('zero', volume.number(0)),
      HomeWidget.saveWidgetData('add', '+${volume(settings.cupMl)}'),
      HomeWidget.saveWidgetData('streak', streak),
      HomeWidget.saveWidgetData('language', l10n.localeName),
    ]);
    await HomeWidget.updateWidget(qualifiedAndroidName: _provider);
  } catch (e) {
    // The widget is a convenience; logging a drink must never fail because
    // of it.
    debugPrint('Home widget update failed: $e');
  }
}
