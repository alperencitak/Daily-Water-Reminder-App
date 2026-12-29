import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../services/home_widget_service.dart';
import '../../services/reminder_planner.dart';
import '../../state/analysis_state.dart';
import '../../state/app_state.dart';
import '../../state/premium_state.dart';
import '../analysis/measure_sheet.dart';
import '../bob/bob_perch.dart';
import '../goal/week_page.dart';
import '../icons.dart';
import '../kit.dart';
import '../links.dart';
import '../log_drink.dart';
import '../number_sheet.dart';
import '../plus/paywall_screen.dart';
import '../theme.dart';
import '../widgets/aurora.dart';
import '../widgets/banner_ad.dart';
import 'export.dart';
import 'goal_page.dart';
import 'language_sheet.dart';
import 'reminders_page.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxPageWidth),
          child: ListView(
            key: const PageStorageKey('settings'),
            padding: tabPadding(context),
            children: [
              PageTitle(l10n.navSettings),
              const _PlusCard(),
              const SizedBox(height: 12),
              const _Basics(),
              GroupTitle(l10n.sectionAppearance),
              const _Appearance(),
              GroupTitle(l10n.sectionMore),
              const _More(),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlusCard extends StatelessWidget {
  const _PlusCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final plus = context.select<PremiumState, bool>((p) => p.isPlus);
    return Pressable(
      scale: 0.985,
      onTap: () => openPaywall(context),
      child: PerchedBob(
        Perch.peek,
        right: 26,
        child: Aurora(
          radius: 24,
          padding: const EdgeInsets.fromLTRB(20, 20, 16, 20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plus ? l10n.plusActive : l10n.plusName,
                      style: geist(21, 600, color: onAurora),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      plus ? l10n.plusActiveBody : l10n.plusTeaser,
                      style: geist(15, 400, color: onAuroraSoft, height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Icon(AppIcons.chevronRight, size: 20, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

class _Basics extends StatelessWidget {
  const _Basics();

  Future<void> _pickCup(BuildContext context) =>
      openSheet<void>(context, (_) => const _CupSheet());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = context.select<AppState, AppSettings>((s) => s.settings);
    final plus = context.select<PremiumState, bool>((p) => p.isPlus);
    final volume = volumeOf(context);
    return RowsCard(
      children: [
        ListRow(
          icon: AppIcons.target,
          title: l10n.dailyGoal,
          value: volume(s.goalMl),
          onTap: () => openPage<void>(context, const GoalPage()),
        ),
        ListRow(
          icon: AppIcons.calendarRange,
          title: l10n.weekPlan,
          tag: plus ? null : const PlusTag(),
          value: s.week.isEmpty || !plus
              ? null
              : l10n.compareActivities(s.week.length),
          onTap: () => openWeekPlan(context),
        ),
        ListRow(
          icon: AppIcons.glassWater,
          title: l10n.cupSize,
          value: volume(s.cupMl),
          onTap: () => _pickCup(context),
        ),
        ListRow(
          icon: AppIcons.bell,
          title: l10n.sectionReminders,
          value: s.remindersEnabled
              ? l10n.timesADay(dailySlots(s).length)
              : l10n.offLabel,
          onTap: () => openPage<void>(context, const RemindersPage()),
        ),
      ],
    );
  }
}

class _CupSheet extends StatelessWidget {
  const _CupSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final state = context.watch<AppState>();
    final s = state.settings;
    final volume = volumeOf(context);
    void set(int ml) {
      state.updateSettings(s.copyWith(cupMl: ml));
      Navigator.pop(context);
    }

    final known = volume.presets.contains(s.cupMl);
    return Column(
      children: [
        SheetHeader(l10n.cupSize, body: l10n.cupBody),
        const SizedBox(height: 18),
        for (final ml in [...volume.presets, if (!known) s.cupMl]..sort())
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Pressable(
              selected: ml == s.cupMl,
              onTap: () => set(ml),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: c.fill,
                  gradient: ml == s.cupMl ? Sea.line : null,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        volume(ml),
                        style: geist(
                          16,
                          600,
                          color: ml == s.cupMl ? Sea.ink : c.ink,
                        ),
                      ),
                    ),
                    if (ml == s.cupMl)
                      const Icon(AppIcons.check, size: 19, color: Sea.ink),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 6),
        ListRow(
          icon: AppIcons.ruler,
          title: l10n.otherAmount,
          onTap: () async {
            final oz = volume.suffix == 'oz';
            final step = oz ? mlPerOz / 2 : 10.0;
            final ml = await showNumberSheet(
              context,
              title: l10n.cupSize,
              value: s.cupMl.toDouble(),
              min: oz ? step * 4 : minCupMl.toDouble(),
              max: oz ? step * 100 : maxCupMl.toDouble(),
              step: step,
              unit: volume.suffix,
              format: volume.number,
            );
            if (ml != null && context.mounted) set(ml.round());
          },
        ),
        if (context.read<AnalysisState>().aiConfigured) ...[
          Divider(height: 1, color: c.line),
          ListRow(
            icon: AppIcons.scanLine,
            title: l10n.measureTitle,
            onTap: () {
              final page = Navigator.of(context, rootNavigator: true).context;
              Navigator.pop(context);
              showMeasureSheet(page);
            },
          ),
        ],
      ],
    );
  }
}

class _Appearance extends StatelessWidget {
  const _Appearance();

  /// Switching units moves the glass to the nearest round size, so nobody ends
  /// up with a "6.76 oz" glass.
  void _setUnit(AppState state, VolumeUnit unit) {
    if (unit == state.settings.unit) return;
    final sizes = unit == VolumeUnit.oz
        ? const [118, 177, 237, 355, 473]
        : cupSizes;
    final cup = state.settings.cupMl;
    state.updateSettings(
      state.settings.copyWith(
        unit: unit,
        cupMl: sizes.reduce(
          (a, b) => (a - cup).abs() <= (b - cup).abs() ? a : b,
        ),
      ),
    );
  }

  Future<void> _editName(BuildContext context) =>
      openSheet<void>(context, (_) => const _NameSheet());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final state = context.watch<AppState>();
    final s = state.settings;
    return RowsCard(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Segments<ThemeMode>(
            values: ThemeMode.values,
            selected: s.themeMode,
            label: (m) => switch (m) {
              ThemeMode.system => l10n.themeSystem,
              ThemeMode.light => l10n.themeLight,
              ThemeMode.dark => l10n.themeDark,
            },
            onChanged: (m) => state.updateSettings(s.copyWith(themeMode: m)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.unitTitle,
                  style: geist(16, 500, color: c.ink),
                ),
              ),
              SizedBox(
                width: 132,
                child: Segments<VolumeUnit>(
                  values: VolumeUnit.values,
                  selected: s.unit,
                  label: (u) => u.name,
                  onChanged: (u) => _setUnit(state, u),
                ),
              ),
            ],
          ),
        ),
        ListRow(
          title: l10n.languageTitle,
          value: languageName(l10n, s.language),
          onTap: () => showLanguageSheet(context),
        ),
        ToggleRow(
          title: l10n.tiltWater,
          value: s.tilt,
          onChanged: (v) => state.updateSettings(s.copyWith(tilt: v)),
        ),
        ListRow(
          title: l10n.yourName,
          value: s.name.isEmpty ? l10n.notSet : s.name,
          onTap: () => _editName(context),
        ),
      ],
    );
  }
}

class _NameSheet extends StatefulWidget {
  const _NameSheet();

  @override
  State<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<_NameSheet> {
  late final _name = TextEditingController(
    text: context.read<AppState>().settings.name,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final state = context.read<AppState>();
    state.updateSettings(state.settings.copyWith(name: _name.text.trim()));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        SheetHeader(l10n.yourName, body: l10n.onbNameBody),
        const SizedBox(height: 18),
        TextField(
          controller: _name,
          autofocus: true,
          maxLength: 24,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.givenName],
          style: geist(18, 500, color: context.colors.ink),
          decoration: const InputDecoration(counterText: ''),
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: 14),
        PrimaryButton(label: l10n.save, onTap: _save),
      ],
    );
  }
}

class _More extends StatefulWidget {
  const _More();

  @override
  State<_More> createState() => _MoreState();
}

class _MoreState extends State<_More> {
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();
  bool _canPin = false;
  bool _adOptions = false;

  @override
  void initState() {
    super.initState();
    canPinHomeWidget().then((v) {
      if (mounted) setState(() => _canPin = v);
    });
    Ads.ready.addListener(_readAdOptions);
    _readAdOptions();
  }

  /// Before the ads have started there is no answer yet.
  Future<void> _readAdOptions() async {
    final v = await Ads.privacyOptionsRequired();
    if (mounted) setState(() => _adOptions = v);
  }

  @override
  void dispose() {
    Ads.ready.removeListener(_readAdOptions);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        RowsCard(
          children: [
            if (_canPin)
              ListRow(
                icon: AppIcons.smartphone,
                title: l10n.addWidget,
                onTap: pinHomeWidget,
              ),
            ListRow(
              icon: AppIcons.download,
              title: l10n.exportData,
              onTap: () => shareLog(context.read<AppState>().history),
            ),
            ListRow(
              icon: AppIcons.shieldCheck,
              title: l10n.privacyPolicy,
              onTap: () =>
                  launchUrl(privacyUrl, mode: LaunchMode.externalApplication),
            ),
            if (_adOptions)
              ListRow(
                icon: AppIcons.slidersHorizontal,
                title: l10n.privacyOptions,
                onTap: Ads.showPrivacyOptions,
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.all(18),
          child: FutureBuilder<PackageInfo>(
            future: _info,
            builder: (context, snap) => Text(
              snap.hasData ? l10n.version(snap.data!.version) : '',
              style: geist(14, 400, color: context.colors.muted),
            ),
          ),
        ),
      ],
    );
  }
}
