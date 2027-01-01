import 'package:intl/intl.dart';

import '../data/models.dart';

/// Amounts are always stored in millilitres; this is the only place that turns
/// them into what the user reads.
class Volume {
  const Volume(this.unit, this.languageCode);

  final VolumeUnit unit;
  final String languageCode;

  String get suffix => unit == VolumeUnit.oz ? 'oz' : 'ml';

  /// Number only, e.g. "1.530" or "52".
  String number(num ml) {
    final value = unit == VolumeUnit.oz ? ml / mlPerOz : ml;
    return NumberFormat.decimalPattern(languageCode).format(value.round());
  }

  /// "250 ml" or "8 oz".
  String call(num ml) => '${number(ml)} $suffix';

  /// "1,5 L" for charts and totals; ounces stay ounces.
  String litres(num ml) {
    if (unit == VolumeUnit.oz) return call(ml);
    final f = NumberFormat.decimalPattern(languageCode)
      ..minimumFractionDigits = 1
      ..maximumFractionDigits = 1;
    // Rounded by hand: 4,050 ml is a hair below 4.05 as a double.
    return '${f.format((ml / 100).round() / 10)} L';
  }

  /// "2,4" or "81", where the unit is clear.
  String short(num ml) =>
      unit == VolumeUnit.oz ? number(ml) : litres(ml).replaceAll(' L', '');

  /// Sizes offered as one-tap amounts.
  List<int> get presets =>
      unit == VolumeUnit.oz ? const [118, 177, 237, 355, 473] : cupSizes;

  /// Step of the plus and minus buttons for the daily goal.
  int get goalStep => unit == VolumeUnit.oz ? 118 : 100;
}

/// Turkish puts the percent sign first.
String percentText(double fraction, String languageCode) {
  final p = (fraction * 100).round();
  return languageCode == 'tr' ? '%$p' : '$p%';
}
