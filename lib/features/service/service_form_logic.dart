/// Pure rules for the service visit form. No widgets, easy to test.
///
/// `validate*` functions return an error message (or null when valid) so they
/// plug straight into `TextFormField.validator`; `parse*` functions turn the
/// validated text into the value to store.
library;

import '../../data/database.dart' show ServiceVisitType;
import '../../design/currency.dart';

/// Display label for a [ServiceVisitType] value.
String serviceVisitTypeLabel(String type) => switch (type) {
  ServiceVisitType.oilChange => 'Oil change',
  ServiceVisitType.tyres => 'Tyres',
  ServiceVisitType.brakePads => 'Brake pads',
  ServiceVisitType.battery => 'Battery',
  ServiceVisitType.coolant => 'Coolant',
  ServiceVisitType.transmission => 'Transmission',
  ServiceVisitType.chain => 'Chain or belt',
  ServiceVisitType.sparkPlug => 'Spark plug',
  ServiceVisitType.inspection => 'Inspection',
  ServiceVisitType.general => 'General',
  _ => type,
};

/// Odometer: optional (blank means "skip"); whole km, 0..2,000,000.
String? validateOdometer(String? raw) {
  final t = (raw ?? '').trim().replaceAll(',', '');
  if (t.isEmpty) return null;
  final km = int.tryParse(t);
  if (km == null || km < 0) return 'Enter whole kilometres, e.g. 50000';
  if (km > 2000000) return 'That reading looks too high';
  return null;
}

/// Odometer in km, or null when blank/invalid. Commas are ignored.
int? parseOdometer(String? raw) =>
    int.tryParse((raw ?? '').trim().replaceAll(',', ''));

/// Cost: optional (blank means "unknown"); a positive number.
String _askPlain(String raw) =>
    'Write ${raw.trim().replaceAll('.', '')} without the dot';

String? validateCost(String? raw, Currency money) {
  if ((raw ?? '').trim().isEmpty) return null;
  if (money.looksGrouped(raw)) return _askPlain(raw!);
  final c = money.parse(raw);
  return c == null || c <= 0 || !c.isFinite ? money.askAmount : null;
}

/// Discount: optional; 0 <= discount <= cost (when the cost is known).
String? validateDiscount(String? raw, Currency money, {String? costRaw}) {
  if ((raw ?? '').trim().isEmpty) return null;
  if (money.looksGrouped(raw)) return _askPlain(raw!);
  final d = money.parse(raw);
  if (d == null || !d.isFinite) {
    return money.whole ? money.askAmount : 'Enter 0 or more';
  }
  final cost = validateCost(costRaw, money) == null
      ? money.parse(costRaw)
      : null;
  if (cost != null && d > cost) return 'Discount cannot exceed the cost';
  return null;
}

/// What was actually paid: cost minus discount (missing discount = 0).
///
/// Null when the cost is unknown; never below zero.
double? computeNetCost(double? cost, double? discount) {
  if (cost == null) return null;
  final net = cost - (discount ?? 0);
  return net < 0 ? 0 : net;
}
