import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../ai/period.dart';
import '../data/water_repository.dart';
import '../l10n/app_localizations.dart';
import '../modules/module.dart';
import '../modules/module_state.dart';
import '../services/notification_service.dart';
import '../state/app_state.dart';
import '../state/premium_state.dart';
import 'analysis/analysis_screen.dart';
import 'features/features_screen.dart';
import 'features/module_tile.dart';
import 'icons.dart';
import 'kit.dart';
import 'onboarding/news_sheet.dart';
import 'onboarding/onboarding_screen.dart';
import 'settings/settings_screen.dart';
import 'theme.dart';
import 'today/today_screen.dart';
import 'widgets/banner_ad.dart';
import 'widgets/nav_bar.dart';
import 'widgets/permission_sheet.dart';

/// How the app greets the user this time.
enum Greeting {
  /// Never used before: goal, name and hours first.
  firstRun,

  /// Updated from an earlier version: show what's new once.
  news,
  none;

  static Future<Greeting> pick(WaterRepository repo, AppState state) async {
    if (await repo.getFlag(WaterRepository.onboardedKey)) return none;
    final known =
        await repo.hasSettings() ||
        state.history.any((d) => d.entries.isNotEmpty);
    return known ? news : firstRun;
  }
}

/// The first run, then the app itself.
class AppRoot extends StatefulWidget {
  const AppRoot({super.key, required this.repo, required this.greeting});

  final WaterRepository repo;
  final Greeting greeting;

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  late bool _firstRun = widget.greeting == Greeting.firstRun;

  Future<void> _done() async {
    await widget.repo.setFlag(WaterRepository.onboardedKey, true);
    if (mounted) setState(() => _firstRun = false);
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.colors.page,
    child: AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      // Without keys the switcher takes both for the same child and drops the
      // old one at once instead of fading it out.
      child: _firstRun
          ? OnboardingScreen(key: const ValueKey('first run'), onDone: _done)
          : AppShell(
              key: const ValueKey('app'),
              repo: widget.repo,
              news: widget.greeting == Greeting.news,
            ),
    ),
  );
}

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.repo, this.news = false});

  final WaterRepository repo;
  final bool news;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const _today = 0;
  static const _analysis = 1;
  static const _features = 2;

  int _index = _today;

  /// Tabs are built when first opened and then kept.
  final _opened = {_today};

  /// Tells the analysis which period a notification was about.
  final _jump = ValueNotifier<Span?>(null);

  ValueNotifier<String?> get _notification =>
      NotificationService.instance.opened;

  @override
  void initState() {
    super.initState();
    _notification.addListener(_openFromNotification);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _openFromNotification();
      _greet();
    });
  }

  @override
  void dispose() {
    _notification.removeListener(_openFromNotification);
    _jump.dispose();
    super.dispose();
  }

  /// Goes where the tapped notification points to.
  void _openFromNotification() {
    final payload = _notification.value;
    if (payload == null || !mounted) return;
    _notification.value = null;
    final parts = payload.split(':');
    if (parts.first == 'analysis') {
      _jump.value = Span.values.asNameMap()[parts.last] ?? Span.week;
      _select(_analysis);
      return;
    }
    _select(_today);
    final module = Module.values.asNameMap()[parts.first];
    if (module != null && context.read<ModuleState>().data.has(module)) {
      openModule(context, module);
    }
  }

  Future<void> _greet() async {
    if (widget.news) {
      await widget.repo.setFlag(WaterRepository.onboardedKey, true);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      await showNews(context);
    }
    if (!mounted) return;
    await _askForNotifications();
    if (!mounted) return;
    await _startAds();
  }

  /// Explains why before showing the system prompt, once.
  Future<void> _askForNotifications() async {
    final state = context.read<AppState>();
    if (state.notificationsAllowed ||
        await widget.repo.getFlag(WaterRepository.permissionAskedKey)) {
      return;
    }
    await widget.repo.setFlag(WaterRepository.permissionAskedKey, true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    if (await showPermissionSheet(context)) {
      await state.requestNotificationPermission();
    }
  }

  /// Ads wait for the store's answer, so members never see one flash by.
  Future<void> _startAds() async {
    final premium = context.read<PremiumState>();
    await premium.init().timeout(const Duration(seconds: 10), onTimeout: () {});
    if (!premium.isPlus) await Ads.init();
  }

  void _select(int i) {
    if (i == _index) return;
    FocusManager.instance.primaryFocus?.unfocus();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() {
      _index = i;
      _opened.add(i);
    });
  }

  Widget _tab(int i) => switch (i) {
    _today => TodayScreen(
      onOpenFeatures: () => _select(_features),
      onOpenAnalysis: () => _select(_analysis),
    ),
    _analysis => AnalysisScreen(jump: _jump),
    _features => const FeaturesScreen(),
    _ => const SettingsScreen(),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final plus = context.select<PremiumState, bool>((p) => p.isPlus);
    final items = [
      NavItem(AppIcons.droplet, l10n.navToday),
      NavItem(AppIcons.chartNoAxesColumn, l10n.navAnalysis),
      NavItem(AppIcons.layoutGrid, l10n.navFeatures),
      NavItem(AppIcons.slidersHorizontal, l10n.navSettings),
    ];

    return PopScope(
      canPop: _index == _today,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _select(_today);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: pageOverlay(context),
        child: Scaffold(
          backgroundColor: context.colors.page,
          // The page goes on behind the floating bar.
          extendBody: true,
          body: AuroraWash(
            child: ValueListenableBuilder<bool>(
              valueListenable: Ads.slotOpen,
              builder: (context, banner, child) => Column(
                children: [
                  if (!plus)
                    Padding(
                      padding: EdgeInsets.only(
                        top: banner ? MediaQuery.paddingOf(context).top : 0,
                      ),
                      child: const BannerAdView(),
                    ),
                  Expanded(
                    // With a banner on top the status bar inset is used up.
                    child: MediaQuery.removePadding(
                      context: context,
                      removeTop: banner && !plus,
                      child: child!,
                    ),
                  ),
                ],
              ),
              child: IndexedStack(
                index: _index,
                children: [
                  for (var i = 0; i < items.length; i++)
                    // Hidden tabs stay alive, but nothing in them moves.
                    TickerMode(
                      enabled: i == _index,
                      child: _opened.contains(i)
                          ? _tab(i)
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: NavBar(
            items: items,
            index: _index,
            onChanged: _select,
          ),
        ),
      ),
    );
  }
}
