import 'dart:ui';

import '../l10n/app_localizations.dart';

/// The language picked in the settings, null to follow the phone. Every isolate
/// reads the settings first, which keeps this up to date there as well.
String? chosenLanguage;

/// Texts for code that runs without a BuildContext: notifications, the widget.
AppLocalizations systemLocalizations() {
  final code =
      chosenLanguage ?? PlatformDispatcher.instance.locale.languageCode;
  final supported = AppLocalizations.supportedLocales.any(
    (l) => l.languageCode == code,
  );
  return lookupAppLocalizations(Locale(supported ? code : 'en'));
}
