/// When each service is next due, from what the owner entered with its latest
/// visit. Nothing is assumed: no entry, no due date. Pure Dart, easy to test.
library;

import '../../data/database.dart';

/// Visits that restart each other's countdown. A general service covers the
/// oil, so those two are one; everything else counts on its own.
String serviceGroup(String? type) =>
    type == null || ServiceVisitType.regular.contains(type)
    ? ServiceVisitType.general
    : type;

bool hasDue(ServiceVisit v) => v.nextDueKm != null || v.nextDueDate != null;

DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// Newest first. Of two on one day, the one with a due point counts.
int _newestFirst(ServiceVisit a, ServiceVisit b) {
  final day = dayOf(b.date).compareTo(dayOf(a.date));
  if (day != 0) return day;
  if (hasDue(a) != hasDue(b)) return hasDue(a) ? -1 : 1;
  return b.id.compareTo(a.id);
}

/// Every visit under its [serviceGroup], newest first.
Map<String, List<ServiceVisit>> visitsByService(Iterable<ServiceVisit> visits) {
  final out = <String, List<ServiceVisit>>{};
  for (final v in [...visits]..sort(_newestFirst)) {
    (out[serviceGroup(v.type)] ??= []).add(v);
  }
  return out;
}

/// The latest visit of each service, when it says when the next one is due.
List<ServiceVisit> currentDues(Iterable<ServiceVisit> visits) => [
  for (final list in visitsByService(visits).values)
    if (hasDue(list.first)) list.first,
];

/// The visit to add a due point to when none has one: the latest regular
/// service, or else the latest of any kind.
ServiceVisit? visitToSet(Iterable<ServiceVisit> visits) {
  final by = visitsByService(visits);
  return by[ServiceVisitType.general]?.first ??
      ([...visits]..sort(_newestFirst)).firstOrNull;
}

/// How far apart two services were set, in whole months where it is.
typedef DueGap = ({int? km, int? months, int? days});

DueGap? _gapOf(ServiceVisit v) {
  final due = v.nextDueKm, at = v.odometerKm;
  final km = due != null && at != null && due > at ? due - at : null;
  int? months, days;
  if (v.nextDueDate case final next?) {
    final from = dayOf(v.date), to = dayOf(next);
    final m = (to.year - from.year) * 12 + to.month - from.month;
    if (m > 0 && addMonths(from, m) == to) {
      months = m;
    } else {
      // By the calendar: a clock change must not lose a day.
      final d = DateTime.utc(
        to.year,
        to.month,
        to.day,
      ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
      if (d > 0) days = d;
    }
  }
  return km == null && months == null && days == null
      ? null
      : (km: km, months: months, days: days);
}

/// The gap the owner last set for this kind of service, to offer again.
/// [except] is the visit being edited.
DueGap? lastGap(String type, Iterable<ServiceVisit> visits, {int? except}) {
  for (final v in visitsByService(visits)[serviceGroup(type)] ?? const []) {
    if (v.id == except) continue;
    if (_gapOf(v) case final gap?) return gap;
  }
  return null;
}
