import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';

import '../data/models.dart';
import '../data/water_repository.dart';
import '../services/notification_service.dart';
import 'module.dart';
import 'module_data.dart';
import 'steps.dart';

const moduleDataKey = 'modules_v1';

Future<ModuleData> loadModuleData(WaterRepository repo) async {
  final raw = await repo.getString(moduleDataKey);
  if (raw == null) return const ModuleData();
  try {
    return ModuleData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  } catch (e) {
    debugPrint('Modules: $e');
    return const ModuleData();
  }
}

Future<void> saveModuleData(WaterRepository repo, ModuleData data) =>
    repo.setString(moduleDataKey, jsonEncode(data.toJson()));

/// The extras the user switched on, and what they keep.
class ModuleState extends ChangeNotifier with WidgetsBindingObserver {
  ModuleState(
    this._repo,
    this._notifications, {
    this.stepSource = const StepSource(),
  });

  final WaterRepository _repo;
  final NotificationService _notifications;
  final StepSource stepSource;

  ModuleData data = const ModuleData();

  /// Oldest first.
  List<StepDay> steps = const [];
  StepAccess stepAccess = StepAccess.ok;

  Timer? _stepTimer;

  Future<void> load() async {
    WidgetsBinding.instance.addObserver(this);
    _notifications.onDataChanged(reload);
    data = await loadModuleData(_repo);
    notifyListeners();
    unawaited(_notifications.scheduleModules(data));
    if (data.has(Module.steps)) unawaited(_startSteps());
  }

  StepDay get stepsToday =>
      stepsOn(appNow()) ?? StepDay(dateOnly(appNow()), List.filled(24, 0), 0);

  StepDay? stepsOn(DateTime day) {
    final date = dateOnly(day);
    for (final s in steps.reversed) {
      if (s.date == date) return s;
    }
    return null;
  }

  Future<void> _set(ModuleData next) async {
    data = next;
    notifyListeners();
    await saveModuleData(_repo, next);
    // Setting dozens of alarms takes a moment; nobody has to wait for it.
    unawaited(_notifications.scheduleModules(next));
  }

  /// Switches a module on or off. Returns false when it couldn't be started.
  Future<bool> toggle(Module m, bool on) async {
    if (on == data.has(m)) return true;
    if (m == Module.steps) {
      if (on) {
        await _startSteps(ask: true);
        if (stepAccess != StepAccess.ok) return false;
      } else {
        _stepTimer?.cancel();
        steps = const [];
        unawaited(stepSource.stop());
      }
    }
    await _set(
      data.copyWith(
        enabled: on
            ? [...data.enabled, m]
            : data.enabled.where((e) => e != m).toList(),
      ),
    );
    return true;
  }

  /// Asks for the step permission again, after it was taken away.
  Future<bool> allowSteps() async {
    await _startSteps(ask: true);
    return stepAccess == StepAccess.ok;
  }

  Future<void> _startSteps({bool ask = false}) async {
    stepAccess = await stepSource.start(ask: ask);
    notifyListeners();
    if (stepAccess != StepAccess.ok) return;
    await refreshSteps();
    _stepTimer?.cancel();
    _stepTimer = Timer.periodic(
      const Duration(seconds: 20),
      (_) => refreshSteps(),
    );
  }

  Future<void> refreshSteps() async {
    steps = await stepSource.read();
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // A notification button may have written to storage meanwhile.
    if (state == AppLifecycleState.resumed) reload();
    if (!data.has(Module.steps)) return;
    if (state == AppLifecycleState.resumed) {
      // The permission may have been changed in the system settings.
      _startSteps();
    } else if (state == AppLifecycleState.paused) {
      _stepTimer?.cancel();
    }
  }

  /// Reads what a notification button wrote to storage.
  Future<void> reload() async {
    data = await loadModuleData(_repo);
    notifyListeners();
  }

  Future<void> setStepGoal(int goal) => _set(data.copyWith(stepGoal: goal));

  Future<void> setBreakPlan(Module m, BreakPlan plan) => _set(
    m == Module.move ? data.copyWith(move: plan) : data.copyWith(eyes: plan),
  );

  Future<void> logBreak(Module m) => _set(withBreak(data, m));

  Future<void> logBreath(int minutes) =>
      _set(data.copyWith(breathLog: _plus(data.breathLog, minutes)));

  Future<void> addWeight(double kg) {
    final today = dateOnly(appNow());
    return _set(
      data.copyWith(
        weights: [
          ...data.weights.where((w) => dateOnly(w.date) != today),
          WeightEntry(today, kg),
        ],
      ),
    );
  }

  Future<void> removeWeight(WeightEntry entry) => _set(
    data.copyWith(
      weights: data.weights.where((w) => w.date != entry.date).toList(),
    ),
  );

  Future<void> setTargetKg(double? kg) =>
      _set(data.copyWith(targetKg: () => kg));

  Future<void> saveVitamin(Vitamin? old, String name, int minutes) {
    final id =
        old?.id ??
        data.vitamins.fold(0, (max, v) => v.id > max ? v.id : max) + 1;
    final next = Vitamin(id: id, name: name, minutes: minutes);
    return _set(
      data.copyWith(
        vitamins: [...data.vitamins.where((v) => v.id != id), next]
          ..sort((a, b) => a.minutes.compareTo(b.minutes)),
      ),
    );
  }

  Future<void> removeVitamin(Vitamin v) => _set(
    data.copyWith(vitamins: data.vitamins.where((e) => e.id != v.id).toList()),
  );

  Set<int> get takenToday => data.taken[dayKey(appNow())] ?? const {};

  Future<void> setTaken(Vitamin v, bool taken) =>
      _set(withTaken(data, v.id, taken));

  Future<void> setFastHours(int hours) => _set(data.copyWith(fastHours: hours));

  Future<void> startFast({DateTime? at, int? hours}) =>
      _set(data.copyWith(fastStart: () => at ?? appNow(), fastHours: hours));

  /// Ends the running fast. Very short ones were started by accident.
  Future<void> endFast() {
    final start = data.fastStart;
    if (start == null) return Future.value();
    final fast = Fast(start, appNow());
    return _set(
      data.copyWith(
        fastStart: () => null,
        fasts: fast.length.inHours < 1 ? data.fasts : [...data.fasts, fast],
      ),
    );
  }

  /// Tests and the store screenshot tool.
  @visibleForTesting
  void debugSet({ModuleData? data, List<StepDay>? steps}) {
    this.data = data ?? this.data;
    this.steps = steps ?? this.steps;
    notifyListeners();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stepTimer?.cancel();
    super.dispose();
  }
}

Map<String, int> _plus(Map<String, int> log, int n) {
  final key = dayKey(appNow());
  return {...log, key: (log[key] ?? 0) + n};
}

ModuleData withBreak(ModuleData data, Module m) => m == Module.move
    ? data.copyWith(moveLog: _plus(data.moveLog, 1))
    : data.copyWith(eyesLog: _plus(data.eyesLog, 1));

ModuleData withTaken(ModuleData data, int id, bool taken) {
  final key = dayKey(appNow());
  final today = {...?data.taken[key]};
  taken ? today.add(id) : today.remove(id);
  return data.copyWith(taken: {...data.taken, key: today});
}
