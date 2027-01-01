import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:remindertodrinkwaterapp/state/premium_state.dart';

PricingPhaseWrapper _phase(String period, int micros, String price) =>
    PricingPhaseWrapper(
      billingCycleCount: micros == 0 ? 1 : 0,
      billingPeriod: period,
      formattedPrice: price,
      priceAmountMicros: micros,
      priceCurrencyCode: 'TRY',
      recurrenceMode: micros == 0
          ? RecurrenceMode.finiteRecurring
          : RecurrenceMode.infiniteRecurring,
    );

/// What Google Play answers for a subscription with these plans and offers.
List<GooglePlayProductDetails> _play(
  Map<String, List<PricingPhaseWrapper>> plans, {
  String id = plusProductId,
}) => GooglePlayProductDetails.fromProductDetails(
  ProductDetailsWrapper(
    description: '',
    name: 'Bob Plus',
    productId: id,
    productType: ProductType.subs,
    title: 'Bob Plus',
    subscriptionOfferDetails: [
      for (final MapEntry(:key, :value) in plans.entries)
        SubscriptionOfferDetailsWrapper(
          basePlanId: 'monthly',
          offerTags: const [],
          offerIdToken: key,
          pricingPhases: value,
        ),
    ],
  ),
);

void main() {
  final month = [_phase('P1M', 59990000, '₺59,99')];
  final trial = [_phase('P3D', 0, 'Free'), ...month];

  test('the three free days are found and bought, in any order', () {
    for (final plans in [
      {'base': month, 'trial': trial},
      {'trial': trial, 'base': month},
    ]) {
      final offer = PremiumState.offerFrom(_play(plans))!;
      expect(offer.trialDays, 3);
      expect(offer.price, '₺59,99');
      expect(offer.product!.offerToken, 'trial');
    }
  });

  test('someone who had the trial sees only the price', () {
    final offer = PremiumState.offerFrom(_play({'base': month}))!;
    expect(offer.trialDays, 0);
    expect(offer.price, '₺59,99');
    expect(offer.product!.offerToken, 'base');
  });

  test('there is no price without a monthly plan from the store', () {
    final year = [_phase('P1Y', 399990000, '₺399,99')];
    expect(PremiumState.offerFrom(const []), isNull);
    expect(PremiumState.offerFrom(_play({'year': year})), isNull);
    expect(
      PremiumState.offerFrom(_play({'base': month}, id: 'something_else')),
      isNull,
    );
  });
}
