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
import '../widgets/aurora.dart';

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
        if (start == null && data.fasts.isEmpty) ...[
          const _Intro(),
          const SizedBox(height: 12),
        ],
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
                const SizedBox(height: 20),
                const _KeepDrinking(),
                const SizedBox(height: 22),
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
        const SizedBox(height: 12),
        _PlanOfTheDay(hours),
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
        GroupTitle(l10n.fastHoursTitle),
        const _Allowed(),
        GroupTitle(l10n.fastNotTitle),
        RowsCard(
          children: [
            ListRow(
              icon: AppIcons.moon,
              title: l10n.fastNotRamadan,
              subtitle: l10n.fastNotRamadanBody,
            ),
            ListRow(
              icon: AppIcons.droplets,
              title: l10n.fastNotWater,
              subtitle: l10n.fastNotWaterBody,
            ),
          ],
        ),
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

/// What this is, for people who have only heard the word.
class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Aurora(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.fastIntroTitle,
            style: geist(24, 600, color: onAurora, height: 1.15),
          ),
          const SizedBox(height: 7),
          Text(
            l10n.fastIntroBody,
            style: geist(15.5, 400, color: onAuroraSoft, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _KeepDrinking extends StatelessWidget {
  const _KeepDrinking();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 8, 15, 8),
      decoration: BoxDecoration(
        color: c.fill,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(AppIcons.glassWater, size: 18, color: c.accent),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              AppLocalizations.of(context).fastDrink,
              style: geist(15, 550, color: c.ink),
            ),
          ),
        ],
      ),
    );
  }
}

/// 24 hours with the chosen plan, after an early dinner.
class _PlanOfTheDay extends StatelessWidget {
  const _PlanOfTheDay(this.hours);

  final int hours;

  static const _lastBite = 20;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    String at(int hour) =>
        TimeOfDay(hour: hour % 24, minute: 0).format(context);
    const round = Radius.circular(14);
    final fasting = Module.fasting.color;
    final eating = c.success;
    Widget part(int flex, Color color, IconData icon, {required bool first}) =>
        Expanded(
          flex: flex,
          child: Container(
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: context.isDark ? 0.34 : 0.2),
              borderRadius: BorderRadius.horizontal(
                left: first ? round : const Radius.circular(4),
                right: first ? const Radius.circular(4) : round,
              ),
            ),
            child: Icon(icon, size: 20, color: onTint(context, color)),
          ),
        );
    Widget key(Color color, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 7),
        Flexible(
          child: Text(text, style: geist(14, 500, color: c.ink)),
        ),
      ],
    );
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.fastPlan(hours, 24 - hours),
            style: geist(18, 600, color: c.ink, height: 1.25),
          ),
          const SizedBox(height: 5),
          Text(switch (hours) {
            12 => l10n.fastLevel12,
            14 => l10n.fastLevel14,
            16 => l10n.fastLevel16,
            _ => l10n.fastLevel18,
          }, style: geist(15, 400, color: c.muted, height: 1.4)),
          const SizedBox(height: 18),
          ExcludeSemantics(
            child: Row(
              children: [
                part(hours, fasting, AppIcons.moon, first: true),
                const SizedBox(width: 3),
                part(24 - hours, eating, AppIcons.utensils, first: false),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 18,
            runSpacing: 6,
            children: [
              key(fasting, l10n.fastBarFast),
              key(eating, l10n.fastBarEat),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            l10n.fastExample(at(_lastBite), at(_lastBite + hours)),
            style: geist(14, 400, color: c.muted, height: 1.4),
          ),
        ],
      ),
    );
  }
}

/// What may be had while fasting, and what has to wait.
class _Allowed extends StatelessWidget {
  const _Allowed();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    Widget column(IconData icon, Color color, String title, String list) =>
        Expanded(
          child: SurfaceCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 19, color: color),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(title, style: geist(16, 600, color: c.ink)),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                for (final line in list.split('\n'))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Text(
                      line,
                      style: geist(15, 400, color: c.muted, height: 1.3),
                    ),
                  ),
              ],
            ),
          ),
        );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          column(AppIcons.check, c.success, l10n.fastYes, l10n.fastYesList),
          const SizedBox(width: 10),
          column(AppIcons.clock, c.warning, l10n.fastNo, l10n.fastNoList),
        ],
      ),
    );
  }
}
