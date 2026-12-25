/// Pure rules behind the Home cards. No widgets, easy to test.
library;

import 'dart:math' as math;

import '../../data/database.dart';
import '../health/cover_logic.dart';
import 'due_items.dart';

/// How a tyre or item is doing.
enum Wear { ok, caution, danger }

/// Tyres from [kTyreCautionYears] old want checking; from
/// [kTyreReplaceYears] they should be replaced whatever the tread says.
const kTyreCautionYears = 4.0;
const kTyreReplaceYears = 6.0;

double yearsSince(DateTime from, DateTime now) =>
    now.difference(from).inDays / 365.25;

Wear tyreWear(Tyre t, DateTime now) {
  final age = yearsSince(t.fittingDate, now);
  if (age >= kTyreReplaceYears) return Wear.danger;
  if (age >= kTyreCautionYears) return Wear.caution;
  return Wear.ok;
}

/// Fitted tyres by wheel position (`frontLeft`, ...); the newest fitting
/// wins if two share a position.
Map<String, Tyre> tyresByWheel(List<Tyre> tyres) {
  final out = <String, Tyre>{};
  for (final t in tyres) {
    final pos = t.wheelPosition;
    if (t.replacementDate != null || pos == null) continue;
    final had = out[pos];
    if (had == null || t.fittingDate.isAfter(had.fittingDate)) out[pos] = t;
  }
  return out;
}

/// Fuel cost per km for each fill-up after the first (full-tank method:
/// a fill-up pays for the distance since the previous one), oldest first,
/// at most [last] values.
List<double> costPerKmSeries(List<FuelLog> logs, {int last = 10}) {
  final sorted = [...logs]
    ..sort((a, b) => a.odometerKm.compareTo(b.odometerKm));
  final out = <double>[];
  for (var i = 1; i < sorted.length; i++) {
    final d = sorted[i].odometerKm - sorted[i - 1].odometerKm;
    if (d > 0) out.add(sorted[i].totalCost / d);
  }
  return out.length > last ? out.sublist(out.length - last) : out;
}

/// Litres per 100 km over all fill-ups (full-tank method), or null
/// without a usable pair.
double? litresPer100Km(List<FuelLog> logs) {
  final sorted = [...logs]
    ..sort((a, b) => a.odometerKm.compareTo(b.odometerKm));
  var km = 0;
  var litres = 0.0;
  for (var i = 1; i < sorted.length; i++) {
    final d = sorted[i].odometerKm - sorted[i - 1].odometerKm;
    if (d <= 0) continue;
    km += d;
    litres += sorted[i].liters;
  }
  return km == 0 ? null : litres / km * 100;
}

/// How far through its period [item] is (0 = just done, 1 = due now),
/// or null when there's nothing to measure against.
double? dueProgress(DueItem item, DateTime now) {
  final days = item.daysFrom(now);
  if (item.kind != DueKind.service) {
    // Insurance and road tax run for a year.
    return days == null ? null : (1 - days / 365).clamp(0, 1).toDouble();
  }
  final parts = <double>[];
  final visit = item.visit;
  if (visit == null) return null;
  final due = item.date;
  if (days != null && due != null) {
    final span = daysUntil(due, visit.date);
    if (span > 0) parts.add(1 - days / span);
  }
  final km = item.kmLeft, dueKm = visit.nextDueKm, from = visit.odometerKm;
  if (km != null && dueKm != null && from != null && dueKm > from) {
    parts.add(1 - km / (dueKm - from));
  }
  if (parts.isEmpty) return null;
  return parts.reduce(math.max).clamp(0, 1).toDouble();
}

/// Warranties worth a heads-up on Home: ending within [days] days or
/// ended within the last [days] days. Old expiries are history, not news.
List<Warranty> warrantyAlerts(
  List<Warranty> warranties,
  DateTime now, {
  int days = kExpiringSoonDays,
}) => [
  for (final w in warranties)
    if (w.status == WarrantyStatus.active &&
        daysUntil(w.expiryDate, now).abs() <= days)
      w,
];
