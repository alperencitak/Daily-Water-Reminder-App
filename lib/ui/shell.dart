import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../ai/period.dart';
import '../data/models.dart';
import '../data/water_repository.dart';
import '../l10n/app_localizations.dart';
import '../modules/module.dart';
import '../modules/module_state.dart';
import '../services/home_widget_service.dart';
import '../services/notification_service.dart';
import '../services/nudges.dart';
import '../state/app_state.dart';
import '../state/premium_state.dart';
import 'analysis/analysis_screen.dart';
import 'features/features_screen.dart';
import 'features/module_tile.dart';
import 'icons.dart';
import 'kit.dart';
import 'nudge_sheet.dart';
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

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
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

  /// Set once the app has said hello; suggestions come after that.
  bool _greeted = false;

  /// Something else had the user's attention in this visit.
  bool _interrupted = false;
  DateTime? _leftAt;
  late final PremiumState _premium = context.read<PremiumState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _notification.addListener(_openFromNotification);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _openFromNotification();
      _greet();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _premium.removeListener(_startAds);
    _notification.removeListener(_openFromNotification);
    _jump.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _leftAt = appNow();
    } else if (state == AppLifecycleState.resumed && _greeted) {
      final left = _leftAt;
      _leftAt = null;
      _startAds();
      // A short look at another app is still the same visit.
      if (left != null && appNow().difference(left).inMinutes >= 30) {
        _interrupted = false;
        _suggest();
      }
    }
  }

  /// Now and then the widget or Plus, but never in the way of something else.
  Future<void> _suggest() async {
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (!mounted || _interrupted || _index != _today) return;
    final nudges = Nudges(widget.repo);
    final next = await nudges.due(
      appNow(),
      plus: _premium.isPlus,
      canAddWidget: canSuggestHomeWidget,
    );
    if (next == null || !mounted || _interrupted || _index != _today) return;
    if (ModalRoute.of(context)?.isCurrent != true) return;
    final app = WidgetsBinding.instance.lifecycleState;
    if (app != null && app != AppLifecycleState.resumed) return;
    await nudges.shown(next, appNow());
    if (mounted) await showNudge(context, next);
  }

  /// Goes where the tapped notification points to.
  void _openFromNotification() {
    final payload = _notification.value;
    if (payload == null || !mounted) return;
    _notification.value = null;
    _interrupted = true;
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
      _interrupted = true;
      await widget.repo.setFlag(WaterRepository.onboardedKey, true);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      await showNews(context);
    }
    if (!mounted) return;
    await _askForNotifications();
    if (!mounted) return;
    // Ads wait for the store's answer, so members never see one flash by.
    var slow = false;
    await _premium.init().timeout(
      const Duration(seconds: 5),
      onTimeout: () => slow = true,
    );
    if (!mounted) return;
    _premium.addListener(_startAds);
    _startAds();
    _greeted = true;
    // By now the user is busy, so the next visit has to do.
    if (!slow) await _suggest();
  }

  /// Explains why before showing the system prompt, once.
  Future<void> _askForNotifications() async {
    final state = context.read<AppState>();
    if (state.notificationsAllowed ||
        await widget.repo.getFlag(WaterRepository.permissionAskedKey)) {
      return;
    }
    _interrupted = true;
    await widget.repo.setFlag(WaterRepository.permissionAskedKey, true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    if (await showPermissionSheet(context)) {
      await state.requestNotificationPermission();
    }
  }

  /// Also when a subscription ends while the app is open.
  void _startAds() {
    if (!_premium.isPlus) unawaited(Ads.init());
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
