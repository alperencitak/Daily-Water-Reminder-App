import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../ai/ai_client.dart';
import '../ai/analysis.dart';
import '../ai/insights.dart';
import '../ai/period.dart';
import '../data/models.dart';
import '../data/water_repository.dart';
import '../modules/module.dart';
import '../modules/module_state.dart';
import 'app_state.dart';

/// Written analyses, the personal plan and measuring a glass by photo.
class AnalysisState extends ChangeNotifier {
  AnalysisState(this._repo, this._water, this._modules, this._ai);

  final WaterRepository _repo;
  final AppState _water;
  final ModuleState _modules;
  final AiClient _ai;

  static const _storeKey = 'analyses_v1';
  static const _planKey = 'plan_v1';
  static const _consentKey = 'ai_consent_v1';
  static const _keep = 16;

  /// By [Period.key], oldest first.
  Map<String, Analysis> _done = {};

  /// The plan the reminders follow, with its notes.
  WaterPlan? plan;
  bool consented = false;

  /// What is being worked on: a period key or 'plan'.
  String? busy;

  /// Why the last AI call fell back to the phone, by period key or 'plan'.
  final failures = <String, AiFailure>{};

  bool get aiConfigured => _ai.isConfigured;

  int freeLeft(AiFeature feature) => _ai.freeLeft(feature);

  Future<void> load() async {
    await _ai.load();
    consented = await _repo.getFlag(_consentKey);
    try {
      final raw = await _repo.getString(_storeKey);
      if (raw != null) {
        _done = {
          for (final MapEntry(:key, :value)
              in (jsonDecode(raw) as Map<String, dynamic>).entries)
            key: Analysis.fromJson(value as Map<String, dynamic>),
        };
      }
      final plan = await _repo.getString(_planKey);
      if (plan != null) {
        this.plan = WaterPlan.fromJson(
          jsonDecode(plan) as Map<String, dynamic>,
        );
      }
    } catch (e) {
      debugPrint('Analyses: $e');
    }
    notifyListeners();
  }

  Future<void> acceptConsent() async {
    consented = true;
    notifyListeners();
    await _repo.setFlag(_consentKey, true);
  }

  Map<DateTime, int> get steps => _modules.data.has(Module.steps)
      ? {for (final s in _modules.steps) s.date: s.steps}
      : const {};

  PeriodFacts facts(Period period) =>
      PeriodFacts.of(period, _water.history, _water.settings, appNow());

  List<Insight> get insights => buildInsights(
    history: _water.history,
    today: _water.today,
    stats: _water.stats,
    settings: _water.settings,
    now: appNow(),
    steps: steps,
  );

  Analysis? of(Period period) => _done[period.key];

  /// Writes the analysis of [period]. Falls back to the rules on the phone
  /// when the AI can't be reached, and says so.
  Future<void> analyse(Period period, String languageCode) async {
    if (busy != null) return;
    final key = period.key;
    busy = key;
    failures.remove(key);
    notifyListeners();
    final now = appNow();
    final data = facts(period);
    final before = facts(period.previous);
    Analysis? result;
    try {
      result = await _ai.analyse(
        periodDigest(
          facts: data,
          before: before,
          settings: _water.settings,
          stats: _water.stats,
          now: now,
          languageCode: languageCode,
          steps: steps,
        ),
      );
    } on AiException catch (e) {
      failures[key] = e.failure;
      // Someone who may not use the AI is asked to subscribe instead.
      if (e.failure != AiFailure.freeUsedUp) {
        result = localAnalysis(
          facts: data,
          before: before,
          insights: insights,
          settings: _water.settings,
          now: now,
          languageCode: languageCode,
        );
      }
    }
    busy = null;
    // A written one isn't replaced by a simpler one.
    if (result != null && (result.byAi || !(_done[key]?.byAi ?? false))) {
      _done = {
        for (final e in _done.entries)
          if (e.key != key) e.key: e.value,
        key: result,
      };
      while (_done.length > _keep) {
        _done.remove(_done.keys.first);
      }
      unawaited(
        _repo.setString(
          _storeKey,
          jsonEncode({for (final e in _done.entries) e.key: e.value.toJson()}),
        ),
      );
    }
    notifyListeners();
  }

  /// Drafts a plan. Nothing changes until [usePlan].
  Future<WaterPlan?> draftPlan(String wishes, String languageCode) async {
    if (busy != null) return null;
    busy = 'plan';
    failures.remove('plan');
    notifyListeners();
    WaterPlan? result;
    try {
      final now = appNow();
      final month = PeriodFacts.of(
        Period(
          Span.month,
          DateTime(now.year, now.month, now.day - 28),
          DateTime(now.year, now.month, now.day - 1),
        ),
        _water.history,
        _water.settings,
        now,
      );
      result = await _ai.plan({
        'locale': languageCode,
        'unit': _water.settings.unit.name,
        'settings': settingsDigest(_water.settings),
        'average_ml_by_hour': [for (final h in month.hours) h.round()],
        'average_ml': month.averageMl,
      }, wishes: wishes);
    } on AiException catch (e) {
      failures['plan'] = e.failure;
      if (e.failure != AiFailure.freeUsedUp) {
        result = localPlan(_water.settings, languageCode);
      }
    }
    busy = null;
    notifyListeners();
    return result;
  }

  /// Reminders follow [next] from now on.
  Future<void> usePlan(WaterPlan next) async {
    plan = next;
    notifyListeners();
    await _repo.setString(_planKey, jsonEncode(next.toJson()));
    await _water.updateSettings(
      _water.settings.copyWith(plan: next.slots, remindersEnabled: true),
    );
  }

  /// Back to a reminder every n minutes.
  Future<void> dropPlan() async {
    plan = null;
    notifyListeners();
    await _repo.setString(_planKey, '{}');
    await _water.updateSettings(_water.settings.copyWith(plan: const []));
  }

  Future<Measurement> measure(Uint8List image, String languageCode) async {
    try {
      return await _ai.measure(image, locale: languageCode);
    } finally {
      notifyListeners();
    }
  }

  Future<void> flag(String text) => _ai.flag(text);

  /// Tests and the store screenshot tool.
  @visibleForTesting
  void debugSet(Period period, Analysis analysis) {
    _done = {..._done, period.key: analysis};
    notifyListeners();
  }
}
