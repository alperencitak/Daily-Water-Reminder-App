import 'dart:math';

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../content/format.dart';
import '../../data/activities.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../modules/module.dart';
import '../../modules/module_state.dart';
import '../../state/app_state.dart';
import '../../state/premium_state.dart';
import '../../state/weather_state.dart';
import '../features/module_tile.dart';
import '../icons.dart';
import '../kit.dart';
import '../links.dart';
import '../log_drink.dart';
import '../plus/paywall_screen.dart';
import '../theme.dart';
import '../widgets/aurora.dart';
import 'activity_sheet.dart';
import 'city_page.dart';

/// Monday to Sunday of the week around [now].
List<DateTime> weekOf(DateTime now) => [
  for (var i = 0; i < 7; i++)
    DateTime(now.year, now.month, now.day - now.weekday + 1 + i),
];

/// "Mon, Wed, Fri".
String dayNames(Set<int> days, String lang) => [
  for (final d in weekOf(appNow()))
    if (days.contains(d.weekday)) DateFormat.E(lang).format(d),
].join(', ');

Future<void> openWeekPlan(BuildContext context) =>
    openPage<void>(context, const WeekPage());

/// The user's regular activities, and what else may raise the goal. Without Plus
/// it is all there to try, and the plan is kept, but the goal doesn't follow it.
class WeekPage extends StatelessWidget {
  const WeekPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final lang = l10n.localeName;
    final settings = context
        .select<AppState, AppSettings>((s) => s.settings)
        .copyWith(adaptive: true);
    final plus = context.select<PremiumState, bool>((p) => p.isPlus);
    final volume = volumeOf(context);
    final week = settings.week;
    final active = {for (final a in week) ...a.days}.length;
    final extra = week.fold(0, (sum, a) => sum + a.ml * a.days.length);
    return SubPage(
      title: l10n.weekPlan,
      bottom: plus || week.isEmpty
          ? PrimaryButton(
              icon: AppIcons.plus,
              label: l10n.activityAdd,
              onTap: () => showActivitySheet(context),
            )
          : Column(
              children: [
                PrimaryButton(
                  label: l10n.planUse,
                  onTap: () => openPaywall(context, PlusTopic.adaptiveGoal),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.planPreview,
                  textAlign: TextAlign.center,
                  style: geist(13.5, 450, color: c.muted, height: 1.35),
                ),
              ],
            ),
      children: [
        Aurora(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  active > 0
                      ? l10n.weekActiveDays(active)
                      : plus
                      ? l10n.weekEmptyTitle
                      : l10n.planTryTitle,
                  style: geist(26, 600, color: onAurora, height: 1.15),
                ),
              ),
              const SizedBox(height: 7),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  active > 0
                      ? l10n.weekExtra(volume.litres(extra))
                      : plus
                      ? l10n.weekEmptyBody
                      : l10n.planTryBody,
                  style: geist(15, 400, color: onAuroraSoft, height: 1.45),
                ),
              ),
              const SizedBox(height: 22),
              WeekGoals(settings: settings, volume: volume),
            ],
          ),
        ),
        if (!plus || week.isEmpty) const _QuickStart(),
        if (week.isNotEmpty) ...[
          GroupTitle(l10n.weekActivities),
          RowsCard(
            children: [
              for (final a in week)
                ListRow(
                  icon: a.kind.icon,
                  iconColor: c.accent,
                  title: a.kind.title.of(lang),
                  subtitle: [
                    dayNames(a.days, lang),
                    [
                      l10n.durationMinutes(a.minutes),
                      if (a.at case final at?)
                        TimeOfDay(
                          hour: at ~/ 60,
                          minute: at % 60,
                        ).format(context),
                    ].join(', '),
                  ].join('\n'),
                  value: '+${volume(a.ml)}',
                  onTap: () => showActivitySheet(context, a),
                ),
            ],
          ),
        ],
        if (plus) ...[
          GroupTitle(l10n.autoTitle),
          const _Automatic(),
        ] else ...[
          GroupTitle(l10n.exampleTitle),
          const _ExampleDay(),
        ],
      ],
    );
  }
}

/// Common activities on their usual days, one tap each.
class _QuickStart extends StatelessWidget {
  const _QuickStart();

  static const _common = [
    (ActivityKind.walk, {2, 4, 6}, 45),
    (ActivityKind.gym, {1, 3, 5}, 60),
    (ActivityKind.run, {2, 6}, 40),
    (ActivityKind.football, {6}, 60),
    (ActivityKind.swim, {7}, 45),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final state = context.watch<AppState>();
    Widget chip(IconData icon, String text, VoidCallback onTap, [bool? on]) =>
        Pressable(
          selected: on,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.fromLTRB(14, 8, 17, 8),
            decoration: BoxDecoration(
              color: on == true ? c.accent : c.card,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  on == true ? AppIcons.check : icon,
                  size: 20,
                  color: on == true ? c.onAccent : c.accent,
                ),
                const SizedBox(width: 9),
                Flexible(
                  child: Text(
                    text,
                    style: geist(
                      16,
                      600,
                      color: on == true ? c.onAccent : c.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GroupTitle(l10n.planQuick),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (kind, days, minutes) in _common)
              if (state.settings.week.where((a) => a.kind == kind).firstOrNull
                  case final planned)
                chip(kind.icon, kind.title.of(l10n.localeName), () {
                  HapticFeedback.lightImpact();
                  if (planned != null) {
                    state.removeActivity(planned);
                  } else {
                    state.saveActivity(
                      WeeklyActivity(
                        id: state.nextActivityId,
                        kind: kind,
                        days: days,
                        minutes: minutes,
                      ),
                    );
                  }
                }, planned != null),
            chip(
              AppIcons.plus,
              ActivityKind.other.title.of(l10n.localeName),
              () => showActivitySheet(context),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 11, 4, 0),
          child: Text(
            l10n.planQuickBody,
            style: geist(14, 400, color: c.muted, height: 1.4),
          ),
        ),
      ],
    );
  }
}

/// Shows people without Plus what steps and the heat would do to their goal.
class _ExampleDay extends StatefulWidget {
  const _ExampleDay();

  @override
  State<_ExampleDay> createState() => _ExampleDayState();
}

class _ExampleDayState extends State<_ExampleDay> {
  double _steps = 9000;
  double _degrees = 30;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final volume = volumeOf(context);
    final usual = context.select<AppState, int>((s) => s.settings.goalMl);
    final steps = l10n.exampleSteps(
      NumberFormat.decimalPattern(l10n.localeName).format(_steps.round()),
    );
    final degrees = '${_degrees.round()}°';
    final forSteps = stepExtraMl(_steps.round(), const []);
    final forHeat = heatExtraMl(_degrees.round());

    Widget row(IconData icon, String text, int extra, Slider slider) => Column(
      children: [
        const SizedBox(height: 16),
        Row(
          children: [
            Icon(icon, size: 21, color: c.accent),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                text,
                style: geist(16, 600, color: c.ink, tabular: true),
              ),
            ),
            Text(
              '+${volume(extra)}',
              style: geist(
                16,
                600,
                color: extra > 0 ? c.accent : c.muted,
                tabular: true,
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context)
              .copyWith(tickMarkShape: SliderTickMarkShape.noTickMark),
          child: slider,
        ),
      ],
    );

    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.exampleBody,
            style: geist(15, 400, color: c.muted, height: 1.4),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
            decoration: BoxDecoration(
              gradient: Sea.line,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              children: [
                Text(l10n.exampleTotal, style: geist(15, 550, color: Sea.ink)),
                TweenAnimationBuilder<double>(
                  tween: Tween(end: (usual + forSteps + forHeat).toDouble()),
                  duration: context.reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 350),
                  curve: Curves.easeOutCubic,
                  builder: (_, ml, _) => Text(
                    volume(ml),
                    style: geist(28, 650, color: Sea.ink, tabular: true),
                  ),
                ),
              ],
            ),
          ),
          row(
            AppIcons.footprints,
            steps,
            forSteps,
            Slider(
              value: _steps,
              max: 16000,
              divisions: 16,
              semanticFormatterCallback: (_) => steps,
              onChanged: (v) => setState(() => _steps = v),
            ),
          ),
          row(
            AppIcons.thermometerSun,
            degrees,
            forHeat,
            Slider(
              value: _degrees,
              min: 15,
              max: 40,
              divisions: 25,
              semanticFormatterCallback: (_) => degrees,
              onChanged: (v) => setState(() => _degrees = v),
            ),
          ),
        ],
      ),
    );
  }
}

/// Seven bars: the usual goal, and on top of it what the activities add.
class WeekGoals extends StatelessWidget {
  const WeekGoals({
    super.key,
    required this.settings,
    required this.volume,
    this.height = 92,
  });

  final AppSettings settings;
  final Volume volume;
  final double height;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final now = appNow();
    final days = weekOf(now);
    final goals = [for (final d in days) settings.goalOn(d)];
    final most = goals.reduce(max);
    // Seven columns only leave room for so much.
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final (i, day) in days.indexed)
          Expanded(
            child: Semantics(
              label:
                  '${DateFormat.EEEE(lang).format(day)}, ${volume(goals[i])}',
              excludeSemantics: true,
              child: Column(
                children: [
                  FittedBox(
                    child: Text(
                      volume.short(goals[i]),
                      textScaler: scaler,
                      style: geist(
                        13,
                        600,
                        color: goals[i] > settings.goalMl
                            ? onAurora
                            : onAuroraSoft,
                        tabular: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: 7),
                  _Bar(
                    usual: height * settings.goalMl / most,
                    extra: height * (goals[i] - settings.goalMl) / most,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: day.weekday == now.weekday
                          ? Colors.white
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: FittedBox(
                      child: Text(
                        DateFormat.E(lang).format(day),
                        maxLines: 1,
                        textScaler: scaler,
                        style: geist(
                          12.5,
                          600,
                          color: day.weekday == now.weekday
                              ? Sea.deep
                              : onAuroraSoft,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.usual, required this.extra});

  final double usual;
  final double extra;

  @override
  Widget build(BuildContext context) {
    final duration = context.reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 380);
    const round = Radius.circular(6);
    return Column(
      children: [
        AnimatedContainer(
          duration: duration,
          curve: Curves.easeOutCubic,
          width: 24,
          height: max(0, extra - 2),
          margin: EdgeInsets.only(bottom: extra > 0 ? 2 : 0),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: round),
          ),
        ),
        AnimatedContainer(
          duration: duration,
          curve: Curves.easeOutCubic,
          width: 24,
          height: usual,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.24),
            borderRadius: extra > 0
                ? const BorderRadius.vertical(bottom: round)
                : const BorderRadius.all(round),
          ),
        ),
      ],
    );
  }
}

/// Steps and heat: what raises the goal without the user doing anything.
class _Automatic extends StatelessWidget {
  const _Automatic();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = l10n.localeName;
    final state = context.watch<AppState>();
    final settings = state.settings;
    final weather = context.watch<WeatherState>();
    final counting = context.select<ModuleState, bool>(
      (m) => m.data.has(Module.steps),
    );
    final volume = volumeOf(context);
    final forecast = weather.forecast;
    return Column(
      children: [
        RowsCard(
          children: [
            ToggleRow(
              icon: AppIcons.footprints,
              title: l10n.autoSteps,
              subtitle: l10n.autoStepsBody(
                NumberFormat.decimalPattern(lang).format(freeSteps),
                volume(50),
              ),
              value: counting && settings.stepsRaiseGoal,
              onChanged: (on) async {
                if (on && !await switchModule(context, Module.steps, true)) {
                  return;
                }
                await state.updateSettings(
                  state.settings.copyWith(stepsRaiseGoal: on),
                );
              },
            ),
            ToggleRow(
              icon: AppIcons.thermometerSun,
              title: l10n.autoHeat,
              subtitle: l10n.autoHeatBody,
              value: weather.isOn,
              onChanged: (on) async {
                await state.updateSettings(
                  settings.copyWith(heatRaisesGoal: on),
                );
                if (on && weather.place == null && context.mounted) {
                  await openPage<void>(context, const CityPage());
                }
              },
            ),
            if (weather.isOn) ...[
              ListRow(
                icon: AppIcons.mapPin,
                title: l10n.heatCity,
                value: weather.place?.name.of(lang) ?? l10n.heatCityChoose,
                onTap: () => openPage<void>(context, const CityPage()),
              ),
              if (weather.place != null)
                ListRow(
                  icon: AppIcons.cloudSun,
                  title: weather.failed && forecast == null
                      ? l10n.heatFailed
                      : forecast == null
                      ? l10n.heatLoading
                      : l10n.heatToday('${forecast.maxCelsius.round()}'),
                  value: switch (state.today.extra(ExtraSource.weather)) {
                    null => null,
                    final e => '+${volume(e.ml)}',
                  },
                  onTap: weather.failed ? weather.retry : null,
                ),
            ],
          ],
        ),
        if (weather.isOn)
          TextButton(
            onPressed: () =>
                launchUrl(weatherSource, mode: LaunchMode.externalApplication),
            child: Text(l10n.weatherCredit),
          ),
      ],
    );
  }
}
