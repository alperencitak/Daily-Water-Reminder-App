import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/goal.dart';
import '../../l10n/app_localizations.dart';
import '../../modules/module.dart';
import '../../modules/module_state.dart';
import '../../state/app_state.dart';
import '../icons.dart';
import '../kit.dart';
import '../log_drink.dart';
import '../settings/body_form.dart';
import '../settings/hours_row.dart';
import '../settings/language_sheet.dart';
import '../tank/live_tank.dart';
import '../theme.dart';

/// First run: a few short steps while the tank fills up above them.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});

  final Future<void> Function() onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _steps = 5;

  /// Free extras; the others are found later, under Features.
  static const _offered = [Module.steps, Module.move, Module.eyes];

  final _name = TextEditingController();
  int _step = 0;
  int _kg = 70;
  Activity _activity = Activity.moving;
  int _wake = 8 * 60;
  int _sleep = 23 * 60;
  final _modules = <Module>{};
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _go(int step) {
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.lightImpact();
    setState(() => _step = step);
  }

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    HapticFeedback.mediumImpact();
    final state = context.read<AppState>();
    final modules = context.read<ModuleState>();
    await state.updateSettings(
      state.settings.copyWith(
        goalMl: recommendedGoal(_kg, _activity),
        name: _name.text.trim(),
        wakeMinutes: _wake,
        sleepMinutes: _sleep,
      ),
    );
    for (final m in _offered.where(_modules.contains)) {
      // Without the permission the step counter simply stays off.
      await modules.toggle(m, true);
    }
    await widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final last = _step == _steps - 1;
    final height = MediaQuery.sizeOf(context).height;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _go(_step - 1);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        // The tank reaches up behind the status bar and is dark in any theme.
        value: pageOverlay(context).copyWith(
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: c.page,
          body: Column(
            children: [
              AnimatedContainer(
                duration: context.reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 420),
                curve: Curves.easeInOutCubic,
                height:
                    height *
                    (keyboard
                        ? 0.2
                        : switch (_step) {
                            0 => 0.62,
                            1 => 0.34,
                            4 => 0.42,
                            _ => 0.26,
                          }),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: LiveTank(
                        level: 0.24 + _step * 0.17,
                        fishSize: switch (_step) {
                          0 => 0.36,
                          4 => 0.27,
                          _ => 0.21,
                        },
                      ),
                    ),
                    if (_step == 0)
                      Positioned(
                        right: 16,
                        top: MediaQuery.paddingOf(context).top + 10,
                        child: SoftButton(
                          icon: AppIcons.globe,
                          label: switch (l10n.localeName) {
                            'tr' => 'Türkçe',
                            _ => 'English',
                          },
                          color: Colors.white.withValues(alpha: 0.16),
                          onColor: Colors.white,
                          onTap: () => showLanguageSheet(context),
                        ),
                      )
                    else
                      Positioned(
                        left: 10,
                        top: MediaQuery.paddingOf(context).top + 6,
                        child: CircleButton(
                          icon: AppIcons.chevronLeft,
                          label: MaterialLocalizations.of(context)
                              .backButtonTooltip,
                          color: Colors.white.withValues(alpha: 0.16),
                          onColor: Colors.white,
                          onTap: () => _go(_step - 1),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: SafeArea(
                  top: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: maxPageWidth),
                      child: Column(
                        children: [
                          Expanded(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 260),
                              layoutBuilder: (child, old) => Stack(
                                alignment: Alignment.topCenter,
                                children: [...old, ?child],
                              ),
                              child: SingleChildScrollView(
                                key: ValueKey(_step),
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  28,
                                  24,
                                  12,
                                ),
                                child: _content(l10n),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 6, 24, 14),
                            child: PrimaryButton(
                              label: _step == 0
                                  ? l10n.onbStart
                                  : last
                                  ? l10n.onbFinish
                                  : l10n.continueLabel,
                              busy: _saving,
                              onTap: last ? _finish : () => _go(_step + 1),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _heading(String title, String body, {double size = 28}) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: geist(size, 600, color: c.ink, height: 1.12),
          ),
        ),
        const SizedBox(height: 10),
        Text(body, style: geist(17, 400, color: c.muted, height: 1.45)),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _content(AppLocalizations l10n) {
    final c = context.colors;
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: switch (_step) {
          0 => [_heading(l10n.onbWelcomeTitle, l10n.onbWelcomeBody, size: 38)],
          1 => [
            _heading(l10n.onbNameTitle, l10n.onbNameBody),
            TextField(
              controller: _name,
              maxLength: 24,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.givenName],
              style: geist(19, 500, color: c.ink),
              decoration: InputDecoration(
                hintText: l10n.yourName,
                counterText: '',
                fillColor: c.card,
              ),
              onSubmitted: (_) => _go(2),
            ),
          ],
          2 => [
            _heading(l10n.onbBodyTitle, l10n.onbBodyBody),
            BodyForm(
              kg: _kg,
              activity: _activity,
              onChanged: (kg, activity) => setState(() {
                _kg = kg;
                _activity = activity;
              }),
            ),
          ],
          3 => [
            _heading(l10n.onbDayTitle, l10n.onbDayBody),
            RowsCard(
              children: [
                HoursRow(
                  title: l10n.awakeHours,
                  from: _wake,
                  to: _sleep,
                  fromLabel: l10n.wakeTime,
                  toLabel: l10n.sleepTime,
                  onChanged: (wake, sleep) => setState(() {
                    _wake = wake;
                    _sleep = sleep;
                  }),
                ),
              ],
            ),
            GroupTitle(l10n.onbExtras),
            RowsCard(
              children: [
                for (final m in _offered)
                  ToggleRow(
                    icon: m.icon,
                    title: m.title.of(context.lang),
                    subtitle: m.tagline.of(context.lang),
                    value: _modules.contains(m),
                    onChanged: (v) => setState(
                      () => v ? _modules.add(m) : _modules.remove(m),
                    ),
                  ),
              ],
            ),
          ],
          _ => _plan(l10n),
        },
      ),
    );
  }

  List<Widget> _plan(AppLocalizations l10n) {
    final c = context.colors;
    final volume = volumeOf(context);
    final name = _name.text.trim();
    final goal = recommendedGoal(_kg, _activity);
    final plan = context.read<AppState>().settings.copyWith(
      goalMl: goal,
      wakeMinutes: _wake,
      sleepMinutes: _sleep,
    );
    return [
      Text(
        name.isEmpty ? l10n.onbPlanTitle : l10n.onbPlanTitleName(name),
        style: geist(20, 600, color: c.muted, height: 1.2),
      ),
      const SizedBox(height: 6),
      FittedBox(
        child: Text.rich(
          TextSpan(
            text: volume.number(goal),
            style: geist(76, 600, color: c.ink, height: 1),
            children: [
              TextSpan(
                text: ' ${volume.suffix}',
                style: geist(26, 500, color: c.muted),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      Text(
        l10n.onbPlanBody(plan.glassesPerDay, plan.effectiveIntervalMinutes),
        style: geist(17, 400, color: c.ink, height: 1.45),
      ),
      const SizedBox(height: 16),
      Text(l10n.goalNote, style: geist(14, 400, color: c.muted, height: 1.45)),
    ];
  }
}
