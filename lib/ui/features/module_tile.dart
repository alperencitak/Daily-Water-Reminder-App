import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../modules/module.dart';
import '../../modules/module_state.dart';
import '../../modules/steps.dart';
import '../../services/native_bridge.dart';
import '../charts.dart';
import '../kit.dart';
import '../log_drink.dart';
import '../tank/tank_card.dart' show durationText;
import '../theme.dart';
import 'break_page.dart';
import 'breath_page.dart';
import 'fasting_page.dart';
import 'steps_page.dart';
import 'vitamins_page.dart';
import 'weight_page.dart';

Widget modulePage(Module m) => switch (m) {
  Module.steps => const StepsPage(),
  Module.move || Module.eyes => BreakPage(m),
  Module.breath => const BreathPage(),
  Module.weight => const WeightPage(),
  Module.vitamins => const VitaminsPage(),
  Module.fasting => const FastingPage(),
};

Future<void> openModule(BuildContext context, Module m) =>
    openPage<void>(context, modulePage(m));

/// Switches a module on or off and says why if it couldn't be started.
Future<bool> switchModule(BuildContext context, Module m, bool on) async {
  final modules = context.read<ModuleState>();
  final ok = await modules.toggle(m, on);
  if (ok || !context.mounted) return ok;
  final l10n = AppLocalizations.of(context);
  if (modules.stepAccess == StepAccess.denied) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.stepsDenied),
          duration: const Duration(seconds: 6),
          persist: false,
          action: SnackBarAction(
            label: l10n.openSettings,
            onPressed: openAppSettings,
          ),
        ),
      );
  } else {
    showNote(context, l10n.stepsUnsupported);
  }
  return false;
}

/// "78,4" in the user's language.
String decimal(double v, String lang, {int digits = 1}) =>
    (NumberFormat.decimalPattern(lang)
          ..minimumFractionDigits = digits
          ..maximumFractionDigits = digits)
        .format(v);

/// What a module has to say in a few words: the main value, what it means,
/// and progress if there is any.
({String value, String note, double? progress}) moduleSummary(
  BuildContext context,
  Module m,
) {
  final state = context.watch<ModuleState>();
  final data = state.data;
  final l10n = AppLocalizations.of(context);
  final lang = l10n.localeName;
  final now = appNow();
  final whole = NumberFormat.decimalPattern(lang);
  switch (m) {
    case Module.steps:
      final today = state.stepsToday;
      return (
        value: whole.format(today.steps),
        note: '${decimal(today.meters / 1000, lang)} km',
        progress: today.steps / data.stepGoal,
      );
    case Module.move || Module.eyes:
      final plan = m == Module.move ? data.move : data.eyes;
      final next = plan.next(now, days: 1, limit: 1).firstOrNull;
      return (
        value: l10n.breaksCount(
          data.countToday(m == Module.move ? data.moveLog : data.eyesLog),
        ),
        note: next == null
            ? l10n.noMoreToday
            : l10n.nextAt(TimeOfDay.fromDateTime(next).format(context)),
        progress: null,
      );
    case Module.breath:
      return (
        value: l10n.durationMinutes(data.countToday(data.breathLog)),
        note: l10n.todayLower,
        progress: null,
      );
    case Module.weight:
      final last = data.weights.lastOrNull;
      if (last == null) {
        return (value: '–', note: l10n.weightNone, progress: null);
      }
      final before = data.weights.length < 2
          ? null
          : data.weights[data.weights.length - 2];
      final change = before == null ? 0.0 : last.kg - before.kg;
      return (
        value: '${decimal(last.kg, lang)} kg',
        note: change.abs() < 0.05
            ? DateFormat.MMMd(lang).format(last.date)
            : '${change > 0 ? '+' : '−'}${decimal(change.abs(), lang)} kg',
        progress: null,
      );
    case Module.vitamins:
      final all = data.vitamins;
      final taken = all.where((v) => state.takenToday.contains(v.id)).length;
      final next = all
          .where((v) => !state.takenToday.contains(v.id))
          .firstOrNull;
      return (
        value: all.isEmpty ? '–' : '$taken / ${all.length}',
        note: all.isEmpty ? l10n.vitaminsNone : next?.name ?? l10n.vitaminsDone,
        progress: all.isEmpty ? null : taken / all.length,
      );
    case Module.fasting:
      final start = data.fastStart;
      if (start == null) {
        return (
          value: l10n.fastReady,
          note: l10n.hoursShort(data.fastHours),
          progress: null,
        );
      }
      final passed = now.difference(start).inMinutes;
      return (
        value: durationText(l10n, passed),
        note: passed >= data.fastHours * 60
            ? l10n.fastReached
            : l10n.fastOf(data.fastHours),
        progress: passed / (data.fastHours * 60),
      );
  }
}

/// Two tiles to a row.
class ModuleTiles extends StatelessWidget {
  const ModuleTiles(this.modules, {super.key});

  final List<Module> modules;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < modules.length; i += 2)
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : 10),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: ModuleTile(modules[i])),
                if (i + 1 < modules.length) ...[
                  const SizedBox(width: 10),
                  Expanded(child: ModuleTile(modules[i + 1])),
                ],
              ],
            ),
          ),
        ),
    ],
  );
}

class ModuleTile extends StatelessWidget {
  const ModuleTile(this.module, {super.key});

  final Module module;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = moduleSummary(context, module);
    final icon = Icon(
      module.icon,
      size: 19,
      color: onTint(context, module.color),
    );
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 15, 14, 15),
      onTap: () => openModule(context, module),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  module.title.of(context.lang),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: geist(14, 500, color: c.muted),
                ),
              ),
              const SizedBox(width: 8),
              if (s.progress case final p?)
                Ring(
                  value: p,
                  size: 36,
                  stroke: 4,
                  color: module.color,
                  child: Icon(
                    module.icon,
                    size: 16,
                    color: onTint(context, module.color),
                  ),
                )
              else
                SizedBox.square(dimension: 36, child: Center(child: icon)),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              s.value,
              style: geist(23, 600, color: c.ink, height: 1.15, tabular: true),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            s.note,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: geist(14, 400, color: c.muted),
          ),
        ],
      ),
    );
  }
}
