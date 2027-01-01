import '../state/premium_state.dart' show plusProductId;

/// Pages outside the app.
final privacyUrl = Uri.parse('https://sites.google.com/view/dwrprivacypolicy');

/// Licence and origin of the forecast, which has to be credited.
final weatherSource = Uri.parse('https://api.met.no/doc/License');

/// Where Google Play lets users change or cancel this app's subscription.
final subscriptionsUrl = Uri.parse(
  'https://play.google.com/store/account/subscriptions'
  '?sku=$plusProductId&package=com.alperencitak.remindertodrinkwaterapp',
);
