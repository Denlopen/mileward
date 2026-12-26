/// Which reminders to schedule, from the logbook. Pure Dart, easy to test.
///
/// - Insurance: the latest active policy per vehicle, 30 days before
///   expiry and on the expiry day. Older policies are assumed renewed.
/// - Road tax: the latest record per vehicle, same timing. Ending on the same
///   day as the insurance, the two share their reminders.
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
        '$name: ${what.toLowerCase()} due on ${fmtDate.format(due)}.',
      );
      add(due, '$what due today', '$name: ${what.toLowerCase()} due today.');
    }
  }

  out.sort((a, b) => a.at.compareTo(b.at));
  return out;
}
