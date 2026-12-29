import 'package:flutter_test/flutter_test.dart';
import 'package:remindertodrinkwaterapp/data/water_repository.dart';
import 'package:remindertodrinkwaterapp/services/nudges.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  late Nudges nudges;
  final start = DateTime(2026, 11, 12, 22);

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    nudges = Nudges(WaterRepository());
  });

  /// Opens the app once a day and notes what it suggested.
  Future<List<(int, Nudge)>> live(
    int days, {
    bool plus = false,
    bool widget = true,
  }) async {
    final seen = <(int, Nudge)>[];
    for (var i = 0; i < days; i++) {
      final now = DateTime(start.year, start.month, start.day + i, 9);
      final next = await nudges.due(
        now,
        plus: plus,
        canAddWidget: () async => widget,
      );
      if (next == null) continue;
      seen.add((i, next));
      await nudges.shown(next, now);
      expect(
        await nudges.due(now, plus: plus, canAddWidget: () async => widget),
        isNull,
      );
    }
    return seen;
  }

  test('the first day is left alone, then they keep their distance', () async {
    final seen = await live(90);
    expect(seen.take(3), [
      (1, Nudge.widget),
      (5, Nudge.plus),
      (11, Nudge.widget),
    ]);
    for (var i = 1; i < seen.length; i++) {
      expect(seen[i].$1 - seen[i - 1].$1, greaterThanOrEqualTo(4));
    }
    expect(seen.where((s) => s.$2 == Nudge.widget), hasLength(3));
    expect(seen.where((s) => s.$2 == Nudge.plus).length, lessThanOrEqualTo(8));
  });

  test('members only hear about the widget', () async {
    final seen = await live(90, plus: true);
    expect(seen.map((s) => s.$2).toSet(), {Nudge.widget});
  });

  test('a widget that is there is not suggested', () async {
    final seen = await live(40, widget: false);
    expect(seen.first, (3, Nudge.plus));
    expect(seen.map((s) => s.$2).toSet(), {Nudge.plus});
  });

  test('a member with the widget hears nothing', () async {
    expect(await live(90, plus: true, widget: false), isEmpty);
  });
}
