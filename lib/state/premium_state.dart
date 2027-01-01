import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import '../ai/ai_client.dart';
import '../data/water_repository.dart';

/// The subscription as created in the Play Console, with a monthly base plan.
/// The same id goes into PLUS_PRODUCTS in server/wrangler.jsonc.
const plusProductId = 'bob_plus_monthly';

/// What the subscription costs. Everything here comes from Google Play; the app
/// knows no price or trial of its own.
class PlusOffer {
  const PlusOffer({required this.price, required this.trialDays, this.product});

  /// Regular price of a month as formatted by the store, e.g. "₺49,99".
  final String price;

  /// 0 when the store offers this user no free trial.
  final int trialDays;
  final GooglePlayProductDetails? product;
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
  AppLifecycleListener? _lifecycle;

  bool _owned = false;

  bool get isPlus => _owned;
  StoreStatus store = StoreStatus.loading;

  /// Null while the store hasn't named a price.
  PlusOffer? offer;
  bool buying = false;

  /// The last purchase attempt failed (not set when the user backed out).
  bool failed = false;

  /// The last purchase waits for its payment, e.g. in cash or by a parent.
  bool pending = false;

  static bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void>? _started;

  /// Safe to await from several places; the store is asked once.
  Future<void> init() => _started ??= _start();

  Future<void> _start() async {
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
    // Subscribed, cancelled or run out while the app was in the background.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (!buying) unawaited(refresh());
      },
    );
    await refresh();
  }

  /// Asks the store for prices and for this account's active subscription.
  Future<void> refresh() async {
    if (!_supported) return;
    if (offer == null) store = StoreStatus.loading;
    try {
      if (!await InAppPurchase.instance.isAvailable()) {
        store = offer == null ? StoreStatus.unavailable : StoreStatus.ready;
        notifyListeners();
        return;
      }
      await _checkOwned();
      final response = await InAppPurchase.instance.queryProductDetails({
        plusProductId,
      });
      if (response.error == null) {
        offer = offerFrom(response.productDetails);
        if (offer == null) {
          debugPrint('No monthly plan for $plusProductId in Google Play');
        }
      }
      store = offer == null ? StoreStatus.unavailable : StoreStatus.ready;
    } catch (e) {
      debugPrint('Store not available: $e');
      store = offer == null ? StoreStatus.unavailable : StoreStatus.ready;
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
        .where((p) => p.productID == plusProductId)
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

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    for (final p in purchases) {
      if (p.productID != plusProductId) continue;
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
          _finishBuying(pending: true);
        case PurchaseStatus.canceled:
          _finishBuying();
        case PurchaseStatus.error:
          // Google also reports an error to someone who already subscribed.
          _finishBuying(failed: !await restore());
      }
    }
    if (purchases.isEmpty) _finishBuying();
  }

  void _finishBuying({bool failed = false, bool pending = false}) {
    buying = false;
    this.failed = failed;
    this.pending = pending;
    notifyListeners();
  }

  Future<void> _setPlus(GooglePlayPurchaseDetails? purchase) async {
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

  Future<void> buy() async {
    final product = offer?.product;
    if (product == null || buying) return;
    buying = true;
    failed = false;
    pending = false;
    notifyListeners();
    try {
      final started = await InAppPurchase.instance.buyNonConsumable(
        purchaseParam: GooglePlayPurchaseParam(
          productDetails: product,
          offerToken: product.offerToken,
        ),
      );
      if (!started) _finishBuying(failed: true);
    } catch (e) {
      debugPrint('Purchase failed to start: $e');
      _finishBuying(failed: true);
    }
  }

  /// Google returns one entry for the base plan and one for each offer this
  /// account may use. Takes the one with the longest free trial. Plans that
  /// don't renew monthly are left out, because the app says "a month".
  @visibleForTesting
  static PlusOffer? offerFrom(List<ProductDetails> products) {
    PlusOffer? best;
    for (final p in products.whereType<GooglePlayProductDetails>()) {
      final index = p.subscriptionIndex;
      if (p.id != plusProductId || index == null) continue;
      final phases =
          p.productDetails.subscriptionOfferDetails![index].pricingPhases;
      if (phases.isEmpty || phases.last.billingPeriod != 'P1M') continue;
      final first = phases.first;
      final trial = phases.length > 1 && first.priceAmountMicros == 0
          ? _days(first.billingPeriod)
          : 0;
      if (best == null || trial > best.trialDays) {
        best = PlusOffer(
          price: phases.last.formattedPrice,
          trialDays: trial,
          product: p,
        );
      }
    }
    return best;
  }

  /// Days in an ISO 8601 period such as P7D, P2W or P1M.
  static int _days(String period) {
    final m = RegExp(r'^P(\d+)([DWMY])$').firstMatch(period);
    if (m == null) return 0;
    return int.parse(m[1]!) * const {'D': 1, 'W': 7, 'M': 30, 'Y': 365}[m[2]!]!;
  }

  /// Tests and the store screenshot tool.
  @visibleForTesting
  void debugSet({bool? plus, StoreStatus? status, PlusOffer? offer}) {
    _owned = plus ?? _owned;
    store = status ?? store;
    this.offer = offer ?? this.offer;
    notifyListeners();
  }

  @override
  void dispose() {
    _purchases?.cancel();
    _lifecycle?.dispose();
    super.dispose();
  }
}
