import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import '../ai/ai_client.dart';
import '../data/water_repository.dart';

/// Subscriptions as created in the Play Console. Keep in step with
/// PLUS_PRODUCTS in server/wrangler.jsonc.
const plusMonthlyId = 'bob_plus_monthly';
const plusYearlyId = 'bob_plus_yearly';

/// One way to subscribe, with everything the paywall has to disclose.
class PlusOffer {
  const PlusOffer({
    required this.yearly,
    required this.price,
    required this.rawPrice,
    required this.currency,
    required this.trialDays,
    this.product,
  });

  final bool yearly;

  /// Regular price as formatted by the store, e.g. "₺49,99".
  final String price;
  final double rawPrice;
  final String currency;

  /// 0 when the store offers this user no free trial.
  final int trialDays;
  final ProductDetails? product;
}

enum StoreStatus { loading, ready, unavailable }

/// Bob Plus: who has it, what it costs, and buying it.
///
/// Google Play is the source of truth. The last answer is cached so members
/// keep their features offline, for a few days at most.
class PremiumState extends ChangeNotifier {
  PremiumState(this._repo, this._ai);

  final WaterRepository _repo;
  final AiClient _ai;

  static const _cacheKey = 'plus_until';
  static const _offlineGrace = Duration(days: 4);

  StreamSubscription<List<PurchaseDetails>>? _purchases;
  GooglePlayPurchaseDetails? _active;

  static const _testKey = 'test_plus';

  /// Builds that show a switch for Plus in the settings: debug builds, and
  /// release builds made with --dart-define=TEST_PLUS=true. Never the one for
  /// the store.
  static const isTestBuild = kDebugMode || bool.fromEnvironment('TEST_PLUS');

  bool _owned = false;

  /// Plus without a subscription, for trying it out in a test build.
  bool testPlus = false;

  bool get isPlus => _owned || testPlus;
  StoreStatus store = StoreStatus.loading;
  List<PlusOffer> offers = const [];
  bool buying = false;

  /// The last purchase attempt failed (not set when the user backed out).
  bool failed = false;

  static bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void>? _started;

  /// Safe to await from several places; the store is asked once.
  Future<void> init() => _started ??= _start();

  Future<void> _start() async {
    if (isTestBuild) {
      testPlus = await _repo.getFlag(_testKey);
      _ai.testPlus = testPlus;
    }
    final until = int.tryParse(await _repo.getString(_cacheKey) ?? '');
    if (until != null && DateTime.now().millisecondsSinceEpoch < until) {
      _owned = true;
    }
    notifyListeners();
    if (!_supported) {
      store = StoreStatus.unavailable;
      notifyListeners();
      return;
    }
    _purchases = InAppPurchase.instance.purchaseStream.listen(
      _onPurchases,
      onError: (Object _) => _finishBuying(failed: true),
    );
    await refresh();
  }

  /// Asks the store for prices and for this account's active subscription.
  Future<void> refresh() async {
    if (!_supported) return;
    try {
      if (!await InAppPurchase.instance.isAvailable()) {
        store = StoreStatus.unavailable;
        notifyListeners();
        return;
      }
      await _checkOwned();
      final response = await InAppPurchase.instance.queryProductDetails({
        plusMonthlyId,
        plusYearlyId,
      });
      offers = _toOffers(response.productDetails);
      store = offers.isEmpty ? StoreStatus.unavailable : StoreStatus.ready;
    } catch (e) {
      debugPrint('Store not available: $e');
      store = StoreStatus.unavailable;
    }
    notifyListeners();
  }

  /// Returns true when an active subscription was found.
  Future<bool> restore() async {
    try {
      await _checkOwned();
    } catch (_) {}
    notifyListeners();
    return _owned;
  }

  Future<void> _checkOwned() async {
    final android = InAppPurchase.instance
        .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
    final owned = await android.queryPastPurchases();
    // On an error the cached answer stays until it runs out.
    if (owned.error != null) return;
    final active = owned.pastPurchases
        .where((p) => _isPlus(p.productID))
        .where((p) => p.status != PurchaseStatus.pending)
        .firstOrNull;
    if (active == null) {
      await _setPlus(null);
    } else {
      if (active.pendingCompletePurchase) {
        await InAppPurchase.instance.completePurchase(active);
      }
      await _setPlus(active);
    }
  }

  static bool _isPlus(String id) => id == plusMonthlyId || id == plusYearlyId;

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    for (final p in purchases) {
      if (!_isPlus(p.productID)) continue;
      switch (p.status) {
        case PurchaseStatus.purchased || PurchaseStatus.restored:
          // Unacknowledged purchases are refunded by Google after 3 days.
          if (p.pendingCompletePurchase) {
            await InAppPurchase.instance.completePurchase(p);
          }
          if (p is GooglePlayPurchaseDetails) await _setPlus(p);
          _finishBuying();
        case PurchaseStatus.pending:
          // Paid in cash or waiting for approval: nothing to unlock yet.
          _finishBuying();
        case PurchaseStatus.canceled:
          _finishBuying();
        case PurchaseStatus.error:
          _finishBuying(failed: true);
      }
    }
    if (purchases.isEmpty) _finishBuying();
  }

  void _finishBuying({bool failed = false}) {
    buying = false;
    this.failed = failed;
    notifyListeners();
  }

  Future<void> _setPlus(GooglePlayPurchaseDetails? purchase) async {
    _active = purchase;
    _ai.purchase = purchase == null
        ? null
        : (
            productId: purchase.productID,
            token: purchase.verificationData.serverVerificationData,
          );
    _owned = purchase != null;
    notifyListeners();
    final until = _owned
        ? DateTime.now().add(_offlineGrace).millisecondsSinceEpoch
        : 0;
    await _repo.setString(_cacheKey, '$until');
  }

  Future<void> buy(PlusOffer offer) async {
    final product = offer.product;
    if (product is! GooglePlayProductDetails || buying) return;
    buying = true;
    failed = false;
    notifyListeners();
    final current = _active;
    try {
      final started = await InAppPurchase.instance.buyNonConsumable(
        purchaseParam: GooglePlayPurchaseParam(
          productDetails: product,
          offerToken: product.offerToken,
          changeSubscriptionParam:
              current != null && current.productID != product.id
              ? ChangeSubscriptionParam(
                  oldPurchaseDetails: current,
                  replacementMode: ReplacementMode.withTimeProration,
                )
              : null,
        ),
      );
      if (!started) _finishBuying(failed: true);
    } catch (e) {
      debugPrint('Purchase failed to start: $e');
      _finishBuying(failed: true);
    }
  }

  /// Google returns one entry per offer; keep the best one for each product.
  static List<PlusOffer> _toOffers(List<ProductDetails> products) {
    final best = <String, PlusOffer>{};
    for (final p in products.whereType<GooglePlayProductDetails>()) {
      final index = p.subscriptionIndex;
      final phases = index == null
          ? null
          : p.productDetails.subscriptionOfferDetails?[index].pricingPhases;
      if (phases == null || phases.isEmpty) continue;
      final regular = phases.last;
      final trial = phases.first.priceAmountMicros == 0
          ? _days(phases.first.billingPeriod)
          : 0;
      final offer = PlusOffer(
        yearly: p.id == plusYearlyId,
        price: regular.formattedPrice,
        rawPrice: regular.priceAmountMicros / 1e6,
        currency: regular.priceCurrencyCode,
        trialDays: trial,
        product: p,
      );
      final known = best[p.id];
      if (known == null || offer.trialDays > known.trialDays) {
        best[p.id] = offer;
      }
    }
    return best.values.toList()
      ..sort((a, b) => a.yearly == b.yearly ? 0 : (a.yearly ? -1 : 1));
  }

  /// Days in an ISO 8601 period such as P7D, P2W or P1M.
  static int _days(String period) {
    final m = RegExp(r'^P(\d+)([DWMY])$').firstMatch(period);
    if (m == null) return 0;
    return int.parse(m[1]!) * const {'D': 1, 'W': 7, 'M': 30, 'Y': 365}[m[2]!]!;
  }

  Future<void> setTestPlus(bool on) async {
    if (!isTestBuild) return;
    testPlus = on;
    _ai.testPlus = on;
    notifyListeners();
    await _repo.setFlag(_testKey, on);
  }

  /// Tests and the store screenshot tool.
  @visibleForTesting
  void debugSet({bool? plus, StoreStatus? status, List<PlusOffer>? offers}) {
    _owned = plus ?? _owned;
    store = status ?? store;
    this.offers = offers ?? this.offers;
    notifyListeners();
  }

  @override
  void dispose() {
    _purchases?.cancel();
    super.dispose();
  }
}
