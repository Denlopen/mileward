/// Which reminders to schedule, from the logbook. Pure Dart, easy to test.
///
/// - Insurance: the latest active policy per vehicle, 30 days before
///   expiry and on the expiry day. Older policies are assumed renewed.
/// - Road tax: the latest record per vehicle, same timing. Ending on the same
///   day as the insurance, the two share their reminders.
/// - Warranties: every active one, and the fitted battery's own, same timing.
///   A battery warranty logged both ways for the same day counts once.
/// - Service: each one with a due date, 7 days before and on the day.
///   (Km-based due points can't be timed: the app doesn't know when the
///   odometer will get there.)
///
/// Reminders go off at [kReminderHour]:00 local time; ones already in the
/// past are skipped.
library;

import '../../design/dates.dart';
import '../../data/database.dart';
import '../health/cover_logic.dart';
import '../service/service_due.dart';
import '../service/service_form_logic.dart';

const kReminderHour = 9;
const kExpiryLeadDays = 30;
const kServiceLeadDays = 7;

class PlannedReminder {
  const PlannedReminder({
    required this.at,
    required this.title,
    required this.body,
  });

  /// Local time to notify.
  final DateTime at;
  final String title;
  final String body;

  @override
  String toString() => '$at $title — $body';
}

String vehicleLabel(Vehicle v) =>
    '${v.nickname ?? '${v.make} ${v.model}'} (${v.plate})';

/// [kReminderHour]:00 on the calendar day [days] before [day]. Calendar
/// arithmetic, not a Duration, so a daylight-saving change can't shift it
/// onto the wrong day.
DateTime _at(DateTime day, {int daysBefore = 0}) =>
    DateTime(day.year, day.month, day.day - daysBefore, kReminderHour);

/// Latest of [items] per vehicle by [date].
Map<int, T> _latestPerVehicle<T>(
  Iterable<T> items,
  int Function(T) vehicleId,
  DateTime Function(T) date,
) {
  final latest = <int, T>{};
  for (final i in items) {
    final cur = latest[vehicleId(i)];
    if (cur == null || date(i).isAfter(date(cur))) latest[vehicleId(i)] = i;
  }
  return latest;
}

List<PlannedReminder> planReminders({
  required List<Vehicle> vehicles,
  required List<Insurance> insurances,
  required List<RoadTax> roadTaxes,
  required List<Warranty> warranties,
  required List<Battery> batteries,
  required List<ServiceVisit> serviceVisits,
  required DateTime now,
}) {
  final out = <PlannedReminder>[];
  void add(DateTime day, String title, String body, {int daysBefore = 0}) {
    final at = _at(day, daysBefore: daysBefore);
    if (at.isAfter(now)) {
      out.add(PlannedReminder(at: at, title: title, body: body));
    }
  }

  void expiry(
    Vehicle v,
    String what,
    DateTime expires,
    String detail, {
    bool two = false,
  }) {
    final name = vehicleLabel(v);
    final verb = two ? 'expire' : 'expires';
    add(
      expires,
      daysBefore: kExpiryLeadDays,
      '$what $verb in $kExpiryLeadDays days',
      '$name: $detail $verb on ${fmtDate.format(expires)}.',
    );
    add(expires, '$what $verb today', '$name: renew $detail today.');
  }

  void warrantyEnds(Vehicle v, String what, DateTime ends, {String? from}) {
    final name = vehicleLabel(v);
    final it = 'the ${inSentence(what)}${from == null ? '' : ' from $from'}';
    add(
      ends,
      daysBefore: kExpiryLeadDays,
      '$what ends in $kExpiryLeadDays days',
      '$name: $it ends on ${fmtDate.format(ends)}. '
          'Get any faults checked before then.',
    );
    add(ends, '$what ends today', '$name: today is the last day of $it.');
  }

  final insurance = _latestPerVehicle(
    // Same rule as the screens: any policy that isn't cancelled.
    insurances.where((i) => i.status != InsuranceStatus.cancelled),
    (i) => i.vehicleId,
    (i) => i.expiryDate,
  );
  final roadTax = _latestPerVehicle(
    roadTaxes,
    (r) => r.vehicleId,
    (r) => r.expiryDate,
  );

  for (final v in vehicles) {
    final i = insurance[v.id];
    final r = roadTax[v.id];
    final together =
        i != null && r != null && daysUntil(i.expiryDate, r.expiryDate) == 0;
    if (i != null) {
      final policy = i.provider == null
          ? 'the insurance'
          : 'the ${i.provider} policy';
      expiry(
        v,
        together ? 'Insurance and road tax' : 'Insurance',
        i.expiryDate,
        together ? '$policy and the road tax' : policy,
        two: together,
      );
    }
    if (r != null && !together) {
      expiry(v, 'Road tax', r.expiryDate, 'the road tax');
    }

    // Unlike a policy, a newer warranty doesn't replace an older one: they
    // cover different things.
    final covers = warranties.where((w) => w.vehicleId == v.id);
    for (final w in covers) {
      if (w.status != WarrantyStatus.active) continue;
      warrantyEnds(v, warrantyName(w), w.expiryDate, from: w.provider);
    }
    for (final b in batteries) {
      final ends = b.warrantyExpiry;
      if (b.vehicleId != v.id || b.removalDate != null || ends == null) {
        continue;
      }
      final logged = covers.any(
        (w) =>
            w.warrantyType == WarrantyType.battery &&
            daysUntil(w.expiryDate, ends) == 0,
      );
      if (!logged) warrantyEnds(v, 'Battery warranty', ends);
    }

    final own = serviceVisits.where((s) => s.vehicleId == v.id);
    for (final visit in currentDues(own)) {
      final due = visit.nextDueDate;
      if (due == null) continue;
      final name = vehicleLabel(v);
      final what = visitTitle(visit);
      add(
        due,
        daysBefore: kServiceLeadDays,
        '$what due in $kServiceLeadDays days',
        '$name: ${inSentence(what)} due on ${fmtDate.format(due)}.',
      );
      add(due, '$what due today', '$name: ${inSentence(what)} due today.');
    }
  }

  out.sort((a, b) => a.at.compareTo(b.at));
  return out;
}
