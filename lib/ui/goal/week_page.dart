import 'dart:math';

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

/// The user's regular activities, and what else may raise the goal.
class WeekPage extends StatelessWidget {
  const WeekPage({super.key});

  void _edit(BuildContext context, [WeeklyActivity? activity]) {
    final count = context.read<AppState>().settings.week.length;
    if (activity == null &&
        count >= freeActivities &&
        !context.read<PremiumState>().isPlus) {
      openPaywall(context);
    } else {
      showActivitySheet(context, activity);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final lang = l10n.localeName;
    final settings = context.select<AppState, AppSettings>((s) => s.settings);
    final plus = context.select<PremiumState, bool>((p) => p.isPlus);
    final volume = volumeOf(context);
    final week = settings.week;
    final active = {for (final a in week) ...a.days}.length;
    final extra = week.fold(0, (sum, a) => sum + a.ml * a.days.length);
    return SubPage(
      title: l10n.weekPlan,
      bottom: PrimaryButton(
        icon: plus || week.length < freeActivities
            ? AppIcons.plus
            : AppIcons.lock,
        label: l10n.activityAdd,
        onTap: () => _edit(context),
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
                  active == 0
                      ? l10n.weekEmptyTitle
                      : l10n.weekActiveDays(active),
                  style: geist(26, 600, color: onAurora, height: 1.15),
                ),
              ),
              const SizedBox(height: 7),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  active == 0
                      ? l10n.weekEmptyBody
                      : l10n.weekExtra(volume.litres(extra)),
                  style: geist(15, 400, color: onAuroraSoft, height: 1.45),
                ),
              ),
              const SizedBox(height: 22),
              WeekGoals(settings: settings, volume: volume),
            ],
          ),
        ),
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
                  onTap: () => _edit(context, a),
                ),
            ],
          ),
        ],
        if (!plus)
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 14, 6, 0),
            child: Text(
              l10n.weekFreeLimit(freeActivities),
              style: geist(14, 400, color: c.muted, height: 1.45),
            ),
          ),
        GroupTitle(l10n.autoTitle),
        const _Automatic(),
      ],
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
                              ? NightSky.night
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
    final plus = context.select<PremiumState, bool>((p) => p.isPlus);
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
              tag: plus ? null : const PlusTag(),
              value: weather.isOn,
              onChanged: (on) async {
                if (on && !plus) return openPaywall(context);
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
