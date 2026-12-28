/// Pure rules for the service visit form. No widgets, easy to test.
///
/// `validate*` functions return an error message (or null when valid) so they
/// plug straight into `TextFormField.validator`; `parse*` functions turn the
/// validated text into the value to store.
library;

import '../../data/database.dart' show ServiceVisit, ServiceVisitType;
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
  ServiceVisitType.alignment => 'Wheel alignment',
  ServiceVisitType.airFilter => 'Air filter',
  ServiceVisitType.cabinFilter => 'Cabin filter',
  ServiceVisitType.fuelFilter => 'Fuel filter',
  ServiceVisitType.airCon => 'Air-con',
  ServiceVisitType.wipers => 'Wipers',
  ServiceVisitType.suspension => 'Suspension',
  ServiceVisitType.clutch => 'Clutch',
  ServiceVisitType.valves => 'Valve clearance',
  ServiceVisitType.inspection => 'Inspection',
  ServiceVisitType.general => 'General',
  _ => type,
};

/// What a visit is called in lists: a general one is just a service.
String visitTitle(ServiceVisit v) => switch (v.type) {
  null || ServiceVisitType.general => 'Service',
  final t => serviceVisitTypeLabel(t),
};

/// [title] for the middle of a sentence. Letters like "ABS" stay as they are.
String inSentence(String title) =>
    RegExp(r'^\p{Lu}(?!\p{Lu})', unicode: true).hasMatch(title)
    ? title[0].toLowerCase() + title.substring(1)
    : title;

/// The owner's own types among [visits], latest first.
List<String> ownTypes(Iterable<ServiceVisit> visits) => {
  for (final v in [...visits]..sort((a, b) => b.date.compareTo(a.date)))
    if (v.type case final t? when !ServiceVisitType.all.contains(t)) t,
}.toList();

/// The longest name for a type of the owner's own.
const kTypeNameMax = 30;

/// The type to store for a [name] the owner typed. One that is already there,
/// built in or in [own], is used again, so that it keeps a single countdown.
String typeNamed(String name, Iterable<String> own) {
  final typed = name.trim().replaceAll(RegExp(r'\s+'), ' ');
  final key = typed.toLowerCase();
  if (key == 'service') return ServiceVisitType.general;
  for (final t in [...ServiceVisitType.all, ...own]) {
    if (serviceVisitTypeLabel(t).toLowerCase() == key) return t;
  }
  // A capital also keeps it apart from the built-in values.
  return typed.isEmpty ? typed : typed[0].toUpperCase() + typed.substring(1);
}

/// What is wrong with a due point, if anything. [km] and [date] are the visit's
/// own, [nextKm] and [nextDate] when the next one is due.
String? checkDue({
  required int? km,
  required DateTime? date,
  required int? nextKm,
  required DateTime? nextDate,
}) {
  if (date == null) {
    return nextKm == null && nextDate == null
        ? null
        : 'Add the date of the last service too';
  }
  if (nextDate != null && !nextDate.isAfter(date)) {
    return 'The due date must be after the service';
  }
  if (nextKm != null && km != null && nextKm <= km) {
    return 'Enter the odometer reading it is due at, not the gap';
  }
  return null;
}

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
