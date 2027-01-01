import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/models.dart';

/// Steps of one day.
class StepDay {
  const StepDay(this.date, this.hours, this.meters);

  final DateTime date;

  /// Steps in each hour of the day, 24 values.
  final List<int> hours;
  final double meters;

  int get steps => hours.fold(0, (a, b) => a + b);

  /// Rough share of energy used by walking; about 0.04 kcal per step.
  int get kcal => (steps * 0.04).round();
}

enum StepAccess { ok, denied, unsupported }

/// Steps recorded on the phone by Google Play services, also while the app is
/// closed. See StepRecorder.kt.
class StepSource {
  const StepSource();

  static const _channel = MethodChannel('dwr/steps');

  static bool get platformHasSteps =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Starts recording. Only asks for the permission when [ask] is set.
  Future<StepAccess> start({bool ask = false}) async {
    if (!platformHasSteps) return StepAccess.unsupported;
    try {
      return switch (await _channel.invokeMethod<String>('start', {
        'ask': ask,
      })) {
        'ok' => StepAccess.ok,
        'denied' => StepAccess.denied,
        _ => StepAccess.unsupported,
      };
    } on PlatformException {
      return StepAccess.unsupported;
    } on MissingPluginException {
      return StepAccess.unsupported;
    }
  }

  Future<void> stop() async {
    if (!platformHasSteps) return;
    try {
      await _channel.invokeMethod<void>('stop');
    } on PlatformException catch (e) {
      debugPrint('Steps: $e');
    }
  }

  /// Every recorded day, oldest first.
  Future<List<StepDay>> read() async {
    if (!platformHasSteps) return const [];
    try {
      final days = await _channel.invokeMapMethod<String, Object?>('read');
      final result = <StepDay>[];
      for (final MapEntry(:key, :value) in (days ?? const {}).entries) {
        final date = DateTime.tryParse(key);
        if (date == null || value is! Map) continue;
        final hours = (value['hours'] as List<Object?>).cast<int>();
        final meters = (value['meters'] as num? ?? 0).toDouble();
        final steps = hours.fold(0, (a, b) => a + b);
        result.add(
          StepDay(
            dateOnly(date),
            hours,
            // Without a recorded distance: an average stride of 72 cm.
            meters > 0 ? meters : steps * 0.72,
          ),
        );
      }
      return result..sort((a, b) => a.date.compareTo(b.date));
    } on PlatformException catch (e) {
      debugPrint('Steps: $e');
      return const [];
    } on MissingPluginException {
      return const [];
    }
  }
}
