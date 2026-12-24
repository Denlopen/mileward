/// What the dashboard's "Due next" lists, most urgent first. Pure Dart,
/// easy to test.
///
/// - Service: the vehicle's next service by date and/or km.
/// - Insurance: the current policy's expiry (see [currentInsurance]).
/// - Road tax: the latest record's expiry.
///
/// Overdue items come first, then ones due within [kExpiringSoonDays] days (or
/// [kDueSoonKm] km for a service), then the rest by date.
library;

import 'package:intl/intl.dart';

import '../health/cover_logic.dart';
import '../../design/dates.dart';
import '../../data/database.dart';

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

  /// Short name: Service, Insurance or Road tax.
  String get name => switch (kind) {
    DueKind.service => 'Service',
    DueKind.insurance => 'Insurance',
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
  DateTime now,
) {
  if (expiry == null) return null;
  final days = daysUntil(expiry, now);
  final urgency = _byDays(days);
  final when = switch (days) {
    < 0 => 'Expired ${fmtDate.format(expiry)}',
    0 => 'Expires today',
    _ => 'Expires ${fmtDate.format(expiry)}',
  };
  return DueItem(
    kind: kind,
    urgency: urgency,
    title: switch (urgency) {
      DueUrgency.overdue => '$what expired',
      DueUrgency.soon => '$what expires soon',
      DueUrgency.later => what,
    },
    detail: [when, ?extra].join(' · '),
    date: expiry,
    note: extra,
  );
}

List<DueItem> dueItems({
  /// (date, km remaining) from [AppDatabase.computeNextServiceDue].
  required (DateTime?, int?)? service,
  required List<Insurance> insurances,
  required List<RoadTax> roadTaxes,
  required DateTime now,
}) {
  final items = <DueItem>[];

  final serviceDate = service?.$1;
  final km = service?.$2;
  if (serviceDate != null || km != null) {
    final days = serviceDate == null ? null : daysUntil(serviceDate, now);
    final overdue = (days != null && days < 0) || (km != null && km < 0);
    final soon =
        (days != null && days <= kExpiringSoonDays) ||
        (km != null && km <= kDueSoonKm);
    final urgency = overdue
        ? DueUrgency.overdue
        : (soon ? DueUrgency.soon : DueUrgency.later);
    items.add(
      DueItem(
        kind: DueKind.service,
        urgency: urgency,
        title: switch (urgency) {
          DueUrgency.overdue => 'Service overdue',
          DueUrgency.soon => 'Service due soon',
          DueUrgency.later => 'Next service',
        },
        detail: [
          if (serviceDate != null) fmtDate.format(serviceDate),
          if (km != null)
            km < 0 ? '${_km.format(-km)} km over' : '${_km.format(km)} km left',
        ].join(' · '),
        date: serviceDate,
        kmLeft: km,
      ),
    );
  }

  final insurance = currentInsurance(insurances);
  final ins = _expiry(
    DueKind.insurance,
    'Insurance',
    insurance?.expiryDate,
    insurance?.provider,
    now,
  );
  if (ins != null) items.add(ins);

  final roadTax = currentRoadTax(roadTaxes);
  final rt = _expiry(
    DueKind.roadTax,
    'Road tax',
    roadTax?.expiryDate,
    null,
    now,
  );
  if (rt != null) items.add(rt);

  // Most urgent first; within a level, soonest date first (no date last).
  items.sort((a, b) {
    final u = a.urgency.index.compareTo(b.urgency.index);
    if (u != 0) return u;
    final ad = a.date, bd = b.date;
    if (ad == null || bd == null) return ad == null ? (bd == null ? 0 : 1) : -1;
    return ad.compareTo(bd);
  });
  return items;
}
