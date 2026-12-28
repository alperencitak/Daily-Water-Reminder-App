import 'dart:async';

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../modules/module.dart';
import '../../modules/module_data.dart';
import '../../modules/module_state.dart';
import '../../state/premium_state.dart';
import '../charts.dart';
import '../icons.dart';
import '../kit.dart';
import '../plus/paywall_screen.dart';
import '../plus/plus_hint.dart';
import '../tank/tank_card.dart' show durationText;
import '../theme.dart';

class FastingPage extends StatefulWidget {
  const FastingPage({super.key});

  @override
  State<FastingPage> createState() => _FastingPageState();
}

class _FastingPageState extends State<FastingPage> {
  late final Timer _clock;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }

  Future<void> _changeStart(ModuleState state) async {
    final start = state.data.fastStart!;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(start),
    );
    if (picked == null) return;
    final now = appNow();
    var at = DateTime(now.year, now.month, now.day, picked.hour, picked.minute);
    // A time later than now can only mean yesterday.
    if (at.isAfter(now)) at = at.subtract(const Duration(days: 1));
    await state.startFast(at: at);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final lang = l10n.localeName;
    final state = context.watch<ModuleState>();
    final data = state.data;
    final start = data.fastStart;
    final plus = context.select<PremiumState, bool>((p) => p.isPlus);
    final free = fastingChoices.first;
    final now = appNow();
    final passed = start == null ? Duration.zero : now.difference(start);
    final hours = plus || start != null ? data.fastHours : free;
    final goal = Duration(hours: hours);
    final reached = start != null && passed >= goal;
    String two(int n) => n.toString().padLeft(2, '0');
    String at(DateTime t) => DateFormat('E HH:mm', lang).format(t);

    return SubPage(
      title: Module.fasting.title.of(lang),
      bottom: PrimaryButton(
        label: start == null ? l10n.fastStart : l10n.fastEnd,
        color: start == null ? null : c.fill,
        onColor: start == null ? null : c.ink,
        onTap: () {
          HapticFeedback.mediumImpact();
          if (start != null) {
            state.endFast();
          } else {
            state.startFast(hours: hours);
          }
        },
      ),
      children: [
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(20, 30, 20, 24),
          child: Column(
            children: [
              Ring(
                value: passed.inSeconds / goal.inSeconds,
                size: 236,
                stroke: 14,
                color: reached ? c.success : Module.fasting.color,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      start == null
                          ? l10n.hoursShort(hours)
                          : '${passed.inHours}:${two(passed.inMinutes % 60)}:${two(passed.inSeconds % 60)}',
                      style: geist(40, 600, color: c.ink, tabular: true),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      start == null
                          ? l10n.fastReady
                          : reached
                          ? l10n.fastReached
                          : l10n.fastLeft(
                              durationText(l10n, (goal - passed).inMinutes + 1),
                            ),
                      style: geist(15, 400, color: c.muted),
                    ),
                  ],
                ),
              ),
              if (start != null) ...[
                const SizedBox(height: 26),
                Row(
                  children: [
                    Expanded(
                      child: Pressable(
                        onTap: () => _changeStart(state),
                        child: Stat(
                          value: at(start),
                          label: l10n.fastStarted,
                          size: 19,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Stat(
                        value: at(start.add(goal)),
                        label: l10n.fastGoalAt,
                        size: 19,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Segments<int>(
          values: fastingChoices,
          selected: hours,
          label: (h) => '$h:${24 - h}',
          locked: plus ? null : (h) => h > free,
          onChanged: (h) =>
              plus || h == free ? state.setFastHours(h) : openPaywall(context),
        ),
        if (data.fasts.isNotEmpty) ...[
          GroupTitle(l10n.fastHistory),
          RowsCard(
            children: [
              for (final f in data.fasts.reversed.take(plus ? 8 : 2))
                ListRow(
                  icon: f.length.inHours >= 12
                      ? AppIcons.circleCheck
                      : AppIcons.circle,
                  title: durationText(l10n, f.length.inMinutes),
                  value: DateFormat.MMMd(lang).format(f.end),
                ),
            ],
          ),
        ],
        if (!plus) ...[const SizedBox(height: 12), PlusHint(l10n.fastMore)],
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 16, 6, 0),
          child: Text(
            l10n.fastNote,
            style: geist(14, 400, color: c.muted, height: 1.45),
          ),
        ),
      ],
    );
  }
}
