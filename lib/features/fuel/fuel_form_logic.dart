/// Pure rules for the fuel log form. No widgets, easy to test.
library;

import '../../data/database.dart' show FuelLog;
import '../../design/currency.dart';
import '../../design/units.dart';

/// Upper-cases a plate and collapses runs of spaces.
String normalizePlate(String raw) =>
    raw.trim().toUpperCase().replaceAll(RegExp(r'\s+'), ' ');

String? validateRequired(String? raw, String what) =>
    (raw == null || raw.trim().isEmpty) ? 'Enter the $what' : null;

/// Odometer: required, as fuel use is measured between readings.
String? validateOdometer(String? raw, [Units units = Units.metric]) =>
    (raw ?? '').trim().isEmpty
    ? 'Enter the odometer reading'
    : units.checkOdometer(raw);

/// Litres or gallons: required, positive.
String? validateVolume(String? raw, [Units units = Units.metric]) {
  final t = (raw ?? '').trim();
  if (t.isEmpty) return 'Enter the ${units.volumeWord}s';
  final v = double.tryParse(t);
  if (v == null || v <= 0) return 'Enter a positive number';
  if (units.toLitres(v) > 200) return 'That looks too high for one fill-up';
  return null;
}

/// Price per litre or gallon: required, positive, and believable in [money].
String? validatePrice(
  String? raw,
  Currency money, [
  Units units = Units.metric,
]) {
  if ((raw ?? '').trim().isEmpty) return 'Enter the price';
  final p = money.parse(raw);
  if (p == null || p <= 0) return money.askAmount;
  return money.checkLitre(units.pricePerLitre(p));
}

/// The most recent fill-up by date; of two on one day, the one logged last.
FuelLog? lastFillUp(List<FuelLog> logs) {
  FuelLog? last;
  for (final l in logs) {
    final c = last == null ? 1 : l.date.compareTo(last.date);
    if (c > 0 || (c == 0 && l.id > last!.id)) last = l;
  }
  return last;
}
