import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../ai/ai_client.dart';
import '../../l10n/app_localizations.dart';
import '../../state/analysis_state.dart';
import '../../state/premium_state.dart';
import '../icons.dart';
import '../kit.dart';
import '../links.dart';
import '../theme.dart';
import '../widgets/aurora.dart';
import 'plus_pass.dart';

/// What the paywall opens with.
enum PlusTopic { everything, adaptiveGoal }

Future<void> openPaywall(
  BuildContext context, [
  PlusTopic topic = PlusTopic.everything,
]) {
  FocusManager.instance.primaryFocus?.unfocus();
  return Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => PaywallScreen(topic: topic),
    ),
  );
}

/// What Plus is and what it costs. Prices, trial and renewal are stated
/// exactly as Google Play reports them.
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key, this.topic = PlusTopic.everything});

  final PlusTopic topic;

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  bool _yearly = true;
  bool _wasPlus = false;
  bool _failureShown = true;

  @override
  void initState() {
    super.initState();
    final premium = context.read<PremiumState>();
    _wasPlus = premium.isPlus;
    if (premium.store != StoreStatus.ready) premium.refresh();
  }

  Future<void> _restore() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final found = await context.read<PremiumState>().restore();
    if (!found) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.restoreNone)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final premium = context.watch<PremiumState>();
    // Only sell what works in this build.
    final hasAi = context.read<AnalysisState>().aiConfigured;

    if (premium.buying) _failureShown = false;
    if (premium.failed && !_failureShown) {
      _failureShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.purchaseFailed)));
      });
    }

    final adaptive = widget.topic == PlusTopic.adaptiveGoal;
    final features = [
      if (adaptive) ...[
        (AppIcons.calendarRange, l10n.weekPlan, l10n.plusWeekBody),
        (AppIcons.thermometerSun, l10n.compareHeat, l10n.plusHeatBody),
        (AppIcons.footprints, l10n.compareSteps, l10n.plusStepsBody),
      ],
      if (hasAi) ...[
        (AppIcons.sparkles, l10n.plusAnalysis, l10n.plusAnalysisBody),
        (AppIcons.wandSparkles, l10n.plusPlan, l10n.plusPlanBody),
      ],
      if (!adaptive)
        (AppIcons.calendarRange, l10n.adaptiveTitle, l10n.plusWeekHeatBody),
      (AppIcons.layoutGrid, l10n.plusModules, l10n.plusModulesBody),
    ];
    const free = Comparison.no;
    final monthly = l10n.compareAMonth(freePerMonth);
    final rows = [
      if (hasAi) ...[
        (l10n.weekReport, monthly, null),
        (l10n.monthReport, free, null),
        (l10n.plusPlan, monthly, null),
        (l10n.plusMeasure, monthly, null),
      ],
      (l10n.weekPlan, free, null),
      (l10n.compareHeat, free, null),
      (l10n.compareSteps, free, null),
      (l10n.compareModules, l10n.compareBasic, l10n.compareAll),
      (l10n.plusNoAds, free, null),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: deepOverlay,
      child: Scaffold(
        backgroundColor: Sea.deep,
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _Header(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      MediaQuery.paddingOf(context).top + 8,
                      24,
                      30,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleButton(
                          icon: AppIcons.close,
                          label: l10n.close,
                          color: Colors.white.withValues(alpha: 0.14),
                          onColor: Colors.white,
                          onTap: () => Navigator.pop(context),
                        ),
                        const SizedBox(height: 14),
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.only(left: 8),
                            child: ExcludeSemantics(child: PlusPass()),
                          ),
                        ),
                        const SizedBox(height: 46),
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                premium.isPlus
                                    ? (_wasPlus
                                          ? l10n.plusActive
                                          : l10n.plusWelcome)
                                    : adaptive
                                    ? l10n.adaptiveTitle
                                    : hasAi
                                    ? l10n.plusHeadline
                                    : l10n.plusHeadlineNoAi,
                                style: geist(
                                  34,
                                  600,
                                  color: onAurora,
                                  height: 1.06,
                                ),
                              ),
                              if (premium.isPlus)
                                Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: Text(
                                    l10n.plusActiveBody,
                                    style: geist(17, 400, color: onAuroraSoft),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 14, 24, 22),
                    child: Column(
                      children: [
                        for (final (icon, title, body) in features)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  icon,
                                  size: 22,
                                  color: const Color(0xFF8AD5FF),
                                ),
                                const SizedBox(width: 17),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        style: geist(17, 600, color: onAurora),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        body,
                                        style: geist(
                                          15,
                                          400,
                                          color: Colors.white70,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (!premium.isPlus) ...[
                          const SizedBox(height: 18),
                          Comparison(rows),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            _footer(l10n, premium),
          ],
        ),
      ),
    );
  }

  Widget _footer(AppLocalizations l10n, PremiumState premium) {
    final offers = premium.offers;
    final yearly = offers.where((o) => o.yearly).firstOrNull;
    final monthly = offers.where((o) => !o.yearly).firstOrNull;
    final selected = _yearly ? yearly ?? monthly : monthly ?? yearly;

    return Container(
      decoration: const BoxDecoration(
        color: Sea.panel,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxPageWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (premium.isPlus)
                    PrimaryButton(
                      label: l10n.plusManage,
                      color: Colors.white,
                      onColor: Sea.deep,
                      onTap: () => launchUrl(
                        subscriptionsUrl,
                        mode: LaunchMode.externalApplication,
                      ),
                    )
                  else if (premium.store == StoreStatus.loading)
                    const Padding(
                      padding: EdgeInsets.all(26),
                      child: CircularProgressIndicator(color: Colors.white),
                    )
                  else if (selected == null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Text(
                        l10n.storeUnavailable,
                        textAlign: TextAlign.center,
                        style: geist(15, 500, color: Colors.white, height: 1.4),
                      ),
                    )
                  else ...[
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (yearly != null)
                            Expanded(
                              child: _Plan(
                                title: l10n.planYearly,
                                price: yearly.price,
                                note: _perMonth(l10n, yearly),
                                badge: _saving(l10n, yearly, monthly),
                                selected: selected == yearly,
                                onTap: () => setState(() => _yearly = true),
                              ),
                            ),
                          if (yearly != null && monthly != null)
                            const SizedBox(width: 10),
                          if (monthly != null)
                            Expanded(
                              child: _Plan(
                                title: l10n.planMonthly,
                                price: monthly.price,
                                selected: selected == monthly,
                                onTap: () => setState(() => _yearly = false),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    PrimaryButton(
                      label: selected.trialDays > 0
                          ? l10n.startTrial(selected.trialDays)
                          : l10n.subscribe,
                      busy: premium.buying,
                      onTap: () => premium.buy(selected),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      selected.trialDays > 0
                          ? l10n.termsTrial(
                              selected.trialDays,
                              _price(l10n, selected),
                            )
                          : l10n.termsPaid(_price(l10n, selected)),
                      textAlign: TextAlign.center,
                      style: geist(13, 400, color: Colors.white70, height: 1.4),
                    ),
                  ],
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      if (!premium.isPlus)
                        TextButton(
                          onPressed: _restore,
                          child: Text(
                            l10n.restore,
                            style: geist(14, 500, color: Colors.white),
                          ),
                        ),
                      TextButton(
                        onPressed: () => launchUrl(
                          privacyUrl,
                          mode: LaunchMode.externalApplication,
                        ),
                        child: Text(
                          l10n.privacyPolicy,
                          style: geist(14, 500, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _price(AppLocalizations l10n, PlusOffer o) =>
      o.yearly ? l10n.pricePerYear(o.price) : l10n.pricePerMonth(o.price);

  String? _perMonth(AppLocalizations l10n, PlusOffer yearly) {
    if (yearly.currency.isEmpty) return null;
    final format = NumberFormat.simpleCurrency(
      locale: Localizations.localeOf(context).toString(),
      name: yearly.currency,
    );
    return l10n.aboutPerMonth(format.format(yearly.rawPrice / 12));
  }

  /// Compared with twelve months at the monthly price.
  String? _saving(AppLocalizations l10n, PlusOffer yearly, PlusOffer? monthly) {
    if (monthly == null || monthly.rawPrice <= 0) return null;
    final percent = ((1 - yearly.rawPrice / (monthly.rawPrice * 12)) * 100)
        .floor();
    return percent >= 5 ? l10n.savePercent(percent) : null;
  }
}

/// What is free and what Plus adds, line by line. A row is its name, the free
/// version and Plus; null stands for a tick.
class Comparison extends StatelessWidget {
  const Comparison(this.rows, {super.key});

  final List<(String, String, String?)> rows;

  /// In place of a text: not in the free version.
  static const no = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final soft = Colors.white.withValues(alpha: 0.1);

    Widget cell(Widget child, {bool plus = false, bool last = false}) =>
        TableCell(
          verticalAlignment: TableCellVerticalAlignment.intrinsicHeight,
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
            decoration: BoxDecoration(
              color: plus ? const Color(0x2645B9F7) : null,
              borderRadius: plus && last
                  ? const BorderRadius.vertical(bottom: Radius.circular(16))
                  : null,
            ),
            child: child,
          ),
        );
    Widget text(String s, {bool strong = false}) => Text(
      s,
      textAlign: TextAlign.center,
      style: geist(
        14,
        strong ? 600 : 500,
        color: strong ? Colors.white : Colors.white70,
        height: 1.25,
      ),
    );

    return Table(
      columnWidths: const {
        0: FlexColumnWidth(),
        1: FixedColumnWidth(92),
        2: FixedColumnWidth(84),
      },
      children: [
        TableRow(
          children: [
            const SizedBox.shrink(),
            cell(text(l10n.compareFree)),
            TableCell(
              verticalAlignment: TableCellVerticalAlignment.intrinsicHeight,
              child: Container(
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  gradient: Sea.line,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Text('Plus', style: geist(14, 700, color: Sea.ink)),
              ),
            ),
          ],
        ),
        for (final (i, (name, free, plus)) in rows.indexed)
          TableRow(
            decoration: BoxDecoration(
              border: i == 0 ? null : Border(top: BorderSide(color: soft)),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 13, 8, 13),
                child: Text(
                  name,
                  style: geist(15, 500, color: Colors.white, height: 1.25),
                ),
              ),
              cell(
                free == no
                    ? Icon(
                        AppIcons.minus,
                        size: 17,
                        color: Colors.white38,
                        semanticLabel: l10n.compareNo,
                      )
                    : text(free),
              ),
              cell(
                plus == null
                    ? Icon(
                        AppIcons.check,
                        size: 19,
                        color: Colors.white,
                        semanticLabel: l10n.compareYes,
                      )
                    : text(plus, strong: true),
                plus: true,
                last: i == rows.length - 1,
              ),
            ],
          ),
      ],
    );
  }
}

/// The aurora, dissolving into the page below.
class _Header extends StatelessWidget {
  const _Header({required this.child, required this.padding});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      const Positioned.fill(
        child: Aurora(
          deep: true,
          radius: 0,
          padding: EdgeInsets.zero,
          child: SizedBox.expand(),
        ),
      ),
      const Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x0006192B), Color(0x3306192B), Sea.deep],
              stops: [0, 0.55, 1],
            ),
          ),
        ),
      ),
      Padding(padding: padding, child: child),
    ],
  );
}

class _Plan extends StatelessWidget {
  const _Plan({
    required this.title,
    required this.price,
    required this.selected,
    required this.onTap,
    this.note,
    this.badge,
  });

  final String title;
  final String price;
  final String? note;
  final String? badge;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    selected: selected,
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFF174A73) : const Color(0xFF12304D),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: selected ? Colors.white : Colors.transparent,
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            children: [
              Text(title, style: geist(15, 500, color: Colors.white70)),
              if (badge != null)
                Text(
                  badge!,
                  style: geist(14, 600, color: const Color(0xFF7FE0C0)),
                ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(price, style: geist(21, 600, color: Colors.white)),
          ),
          if (note != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(note!, style: geist(13, 400, color: Colors.white70)),
            ),
        ],
      ),
    ),
  );
}
