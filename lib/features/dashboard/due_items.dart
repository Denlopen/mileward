/// What the dashboard's "Due next" lists, most urgent first. Pure Dart,
/// easy to test.
///
/// - Service: each one the owner gave a due point (see [currentDues]).
/// - Insurance: the current policy's expiry (see [currentInsurance]).
/// - Road tax: the latest record's expiry. Ending on the same day as the
///   insurance, the two are one item.
///
/// Overdue items come first, then ones due within [kExpiringSoonDays] days (or
/// [kDueSoonKm] km for a service), then the rest by date.
library;

import 'package:intl/intl.dart';

import '../health/cover_logic.dart';
import '../../design/dates.dart';

import 'dart:math';

import '../../data/database.dart';
import '../service/service_due.dart';
import '../service/service_form_logic.dart';

const kDueSoonKm = 1000;

enum DueKind { service, insurance, roadTax }

enum DueUrgency { overdue, soon, later }

class DueItem {
  const DueItem({
    required this.kind,
    required this.urgency,
    required this.title,
    required this.detail,
    this.date,
    this.kmLeft,
    this.note,
    this.visit,
    this.withRoadTax = false,
  });

  final DueKind kind;
  final DueUrgency urgency;
  final String title;
  final String detail;

  /// When it is due, if known (a km-only service has none).
  final DateTime? date;

  /// Service only: km until due (negative when over), if known.
  final int? kmLeft;

  /// Extra context, e.g. the insurer.
  final String? note;

  /// Service only: the visit that says when the next one is due.
  final ServiceVisit? visit;

  /// Insurance only: the road tax ends on the same day.
  final bool withRoadTax;

  /// Short name: Insurance, Road tax, both, or the service, such as Coolant.
  String get name => switch (kind) {
    DueKind.service => visit == null ? 'Service' : visitTitle(visit!),
    DueKind.insurance => withRoadTax ? 'Insurance and road tax' : 'Insurance',
    DueKind.roadTax => 'Road tax',
  };

  /// Whole days from [now] to [date] (negative when past), if dated.
  int? daysFrom(DateTime now) => date == null ? null : daysUntil(date!, now);

  @override
  String toString() => '$urgency $title — $detail';
}

final _km = NumberFormat.decimalPattern();

DueUrgency _byDays(int days) => days < 0
    ? DueUrgency.overdue
    : (days <= kExpiringSoonDays ? DueUrgency.soon : DueUrgency.later);

DueItem? _expiry(
  DueKind kind,
  String what,
  DateTime? expiry,
  String? extra,
  DateTime now, {
  bool withRoadTax = false,
}) {
  if (expiry == null) return null;
  final days = daysUntil(expiry, now);
  final urgency = _byDays(days);
  final s = withRoadTax ? '' : 's';
  final when = switch (days) {
    < 0 => 'Expired ${fmtDate.format(expiry)}',
    0 => 'Expire$s today',
    _ => 'Expire$s ${fmtDate.format(expiry)}',
  };
  return DueItem(
    kind: kind,
    urgency: urgency,
    title: switch (urgency) {
      DueUrgency.overdue => '$what expired',
      DueUrgency.soon => '$what expire$s soon',
      DueUrgency.later => what,
    },
    detail: [when, ?extra].join(' · '),
    date: expiry,
    note: extra,
    withRoadTax: withRoadTax,
  );
}

List<DueItem> dueItems({
  required List<ServiceVisit> visits,

  /// The vehicle's own reading; 0 when it isn't known.
  required int odometerKm,
  required List<Insurance> insurances,
  required List<RoadTax> roadTaxes,
  required DateTime now,
}) {
  final items = <DueItem>[];

  for (final visit in currentDues(visits)) {
    final date = visit.nextDueDate;
    final dueKm = visit.nextDueKm;
    final km = dueKm == null || odometerKm == 0 ? null : dueKm - odometerKm;
    if (date == null && km == null) continue;
    final days = date == null ? null : daysUntil(date, now);
    final overdue = (days != null && days < 0) || (km != null && km < 0);
    final soon =
        (days != null && days <= kExpiringSoonDays) ||
        (km != null && km <= kDueSoonKm);
    final urgency = overdue
        ? DueUrgency.overdue
        : (soon ? DueUrgency.soon : DueUrgency.later);
    final name = visitTitle(visit);
    items.add(
      DueItem(
        kind: DueKind.service,
        urgency: urgency,
        title: switch (urgency) {
          DueUrgency.overdue => '$name overdue',
          DueUrgency.soon => '$name due soon',
          DueUrgency.later => name,
        },
        detail: [
          if (date != null) fmtDate.format(date),
          if (km != null)
            km < 0 ? '${_km.format(-km)} km over' : '${_km.format(km)} km left',
        ].join(' · '),
        date: date,
        kmLeft: km,
        visit: visit,
      ),
    );
  }

  final insurance = currentInsurance(insurances);
  final roadTax = currentRoadTax(roadTaxes);
  final together =
      insurance != null &&
      roadTax != null &&
      daysUntil(insurance.expiryDate, roadTax.expiryDate) == 0;
  final ins = _expiry(
    DueKind.insurance,
    together ? 'Insurance and road tax' : 'Insurance',
    insurance?.expiryDate,
    insurance?.provider,
    now,
    withRoadTax: together,
  );
  if (ins != null) items.add(ins);

  final rt = _expiry(
    DueKind.roadTax,
    'Road tax',
    roadTax?.expiryDate,
    null,
    now,
  );
  if (rt != null && !together) items.add(rt);

  // Most urgent first; within a level, whatever comes first. Only to put
  // them in order, distance counts as days at the rate the two "soon" limits
  // share.
  double wait(DueItem it) {
    final date = it.date, km = it.kmLeft;
    return min(
      date == null ? double.infinity : daysUntil(date, now).toDouble(),
      km == null ? double.infinity : km * kExpiringSoonDays / kDueSoonKm,
    );
  }

  items.sort((a, b) {
    final u = a.urgency.index.compareTo(b.urgency.index);
    return u != 0 ? u : wait(a).compareTo(wait(b));
  });
  return items;
}
