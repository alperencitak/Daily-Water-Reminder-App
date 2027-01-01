import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../content/messages.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../services/reminder_planner.dart';
import '../../state/app_state.dart';
import '../analysis/plan_page.dart';
import '../icons.dart';
import '../kit.dart';
import '../log_drink.dart';
import '../theme.dart';
import 'hours_row.dart';

/// Everything about when and how the app speaks up.
class RemindersPage extends StatefulWidget {
  const RemindersPage({super.key});

  @override
  State<RemindersPage> createState() => _RemindersPageState();
}

class _RemindersPageState extends State<RemindersPage> {
  /// The sample below the tone; another one each time a tone is chosen.
  String? _sample;

  String _example(ReminderTone tone) =>
      _sample ??= pickRandom(reminderMessages(tone)).of(context.lang);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final state = context.watch<AppState>();
    final s = state.settings;
    final on = s.remindersEnabled;
    void set(AppSettings next) => state.updateSettings(next);

    Widget block(String title, Widget child, {String? body}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: geist(16, 500, color: c.ink)),
          if (body != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                body,
                style: geist(14, 400, color: c.muted, height: 1.35),
              ),
            ),
          const SizedBox(height: 11),
          child,
        ],
      ),
    );

    return SubPage(
      title: l10n.sectionReminders,
      children: [
        RowsCard(
          children: [
            ToggleRow(
              icon: AppIcons.bell,
              title: l10n.waterReminders,
              subtitle: on ? l10n.perDay(dailySlots(s).length) : null,
              value: on,
              onChanged: (v) => set(s.copyWith(remindersEnabled: v)),
            ),
          ],
        ),
        if (on) ...[
          GroupTitle(l10n.whenTitle),
          RowsCard(
            children: [
              HoursRow(
                title: l10n.awakeHours,
                from: s.wakeMinutes,
                to: s.sleepMinutes,
                fromLabel: l10n.wakeTime,
                toLabel: l10n.sleepTime,
                onChanged: (wake, sleep) =>
                    set(s.copyWith(wakeMinutes: wake, sleepMinutes: sleep)),
              ),
              if (s.followsPlan)
                ListRow(
                  icon: AppIcons.wandSparkles,
                  title: l10n.planTitle,
                  subtitle: l10n.planActive,
                  onTap: () => openPage<void>(context, const PlanPage()),
                )
              else
                block(
                  l10n.howOften,
                  Segments<int>(
                    values: const [0, ...intervalChoices],
                    selected: s.intervalMinutes,
                    label: (m) =>
                        m == 0 ? l10n.autoLabel : l10n.minutesShort(m),
                    onChanged: (m) => set(s.copyWith(intervalMinutes: m)),
                  ),
                  body: s.intervalMinutes == 0
                      ? l10n.autoBody(s.effectiveIntervalMinutes)
                      : null,
                ),
              if (!s.followsPlan)
                block(
                  l10n.quietBeforeBed,
                  Segments<int>(
                    values: const [0, 60, 90, 120],
                    selected: s.quietBeforeBed,
                    label: (m) => m == 0 ? l10n.offLabel : l10n.minutesShort(m),
                    onChanged: (m) => set(s.copyWith(quietBeforeBed: m)),
                  ),
                  body: l10n.quietBody,
                ),
              if (defaultTargetPlatform == TargetPlatform.android)
                ToggleRow(
                  title: l10n.onTime,
                  subtitle: l10n.onTimeBody,
                  value: s.onTime && state.onTimeAllowed,
                  onChanged: state.setOnTime,
                ),
            ],
          ),
          GroupTitle(l10n.toneTitle),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Segments<ReminderTone>(
                  values: ReminderTone.values,
                  selected: s.tone,
                  label: (t) => switch (t) {
                    ReminderTone.funny => l10n.toneFunny,
                    ReminderTone.plain => l10n.tonePlain,
                    ReminderTone.coach => l10n.toneCoach,
                  },
                  onChanged: (t) {
                    _sample = null;
                    set(s.copyWith(tone: t));
                  },
                ),
                const SizedBox(height: 16),
                _Preview(
                  text: _example(s.tone),
                  onNext: () => setState(() => _sample = null),
                ),
              ],
            ),
          ),
          GroupTitle(l10n.smartTitle),
          RowsCard(
            children: [
              ToggleRow(
                title: l10n.stopAtGoal,
                value: s.stopWhenGoalReached,
                onChanged: (v) => set(s.copyWith(stopWhenGoalReached: v)),
              ),
              ToggleRow(
                title: l10n.skipAfterDrink,
                value: s.skipAfterDrink,
                onChanged: (v) => set(s.copyWith(skipAfterDrink: v)),
              ),
              ToggleRow(
                title: l10n.saveStreak,
                value: s.streakSaver,
                onChanged: (v) => set(s.copyWith(streakSaver: v)),
              ),
            ],
          ),
        ],
        GroupTitle(l10n.navAnalysis),
        RowsCard(
          children: [
            ToggleRow(
              icon: AppIcons.chartNoAxesColumn,
              title: l10n.analysisReminder,
              subtitle: l10n.analysisReminderBody,
              value: s.analysisReminder,
              onChanged: (v) => set(s.copyWith(analysisReminder: v)),
            ),
          ],
        ),
      ],
    );
  }
}

/// How a reminder will look in the notification shade.
class _Preview extends StatelessWidget {
  const _Preview({required this.text, required this.onNext});

  final String text;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    return Pressable(
      onTap: onNext,
      scale: 0.985,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        decoration: BoxDecoration(
          color: c.fill,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Color(0xFF0A79C9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                AppIcons.droplet,
                size: 18,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.notifTitle, style: geist(15, 600, color: c.ink)),
                  const SizedBox(height: 2),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Align(
                      key: ValueKey(text),
                      alignment: Alignment.centerLeft,
                      child: Text(
                        text,
                        style: geist(15, 400, color: c.ink, height: 1.35),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.notifActionDrink(
                      volumeOf(context)(
                        context.read<AppState>().settings.cupMl,
                      ),
                    ),
                    style: geist(14, 600, color: c.accent),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(AppIcons.refreshCw, size: 16, color: c.muted),
          ],
        ),
      ),
    );
  }
}
