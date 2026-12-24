/// Pure rules for the fuel log form. No widgets, easy to test.
library;

import '../../data/database.dart' show FuelLog;
import '../../design/currency.dart';

/// Upper-cases a plate and collapses runs of spaces.
String normalizePlate(String raw) =>
    raw.trim().toUpperCase().replaceAll(RegExp(r'\s+'), ' ');

String? validateRequired(String? raw, String what) =>
    (raw == null || raw.trim().isEmpty) ? 'Enter the $what' : null;

/// Odometer: required, as fuel use is measured between readings; whole km.
String? validateOdometer(String? raw) {
  final t = (raw ?? '').trim().replaceAll(',', '');
  if (t.isEmpty) return 'Enter the odometer reading';
  final km = int.tryParse(t);
  if (km == null || km < 0) return 'Enter whole kilometres, e.g. 50000';
  if (km > 2000000) return 'That reading looks too high';
  return null;
}

int? parseOdometer(String raw) => int.tryParse(raw.trim().replaceAll(',', ''));

/// Litres: required, positive.
String? validateLiters(String? raw) {
  final t = (raw ?? '').trim();
  if (t.isEmpty) return 'Enter the litres';
  final l = double.tryParse(t);
  if (l == null || l <= 0) return 'Enter a positive number';
  if (l > 200) return 'That looks too high for one fill-up';
  return null;
}

/// Price per litre: required, positive, and believable in [money].
String? validatePrice(String? raw, Currency money) {
  if ((raw ?? '').trim().isEmpty) return 'Enter the price';
  final p = money.parse(raw);
  if (p == null || p <= 0) return money.askAmount;
  return money.checkLitre(p);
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
