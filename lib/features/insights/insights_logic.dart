/// Pure cost aggregation for the Insights screen. No widgets, easy to test.
///
/// Only money the user actually entered is counted. Records without a cost
/// are reported as "missing" instead of being estimated.
library;

import '../../data/database.dart';
import '../service/service_form_logic.dart' show computeNetCost;

enum CostCategory {
  fuel('Fuel'),
  service('Service & repairs'),
  insurance('Insurance'),
  roadTax('Road tax');

  const CostCategory(this.label);
  final String label;
}

/// One spending record. [amount] is null when the user left the cost blank.
class CostItem {
  const CostItem({
    required this.date,
    required this.category,
    required this.amount,
    this.serviceType,
  });

  final DateTime date;
  final CostCategory category;
  final double? amount;

  /// [ServiceVisitType] for service items; null otherwise.
  final String? serviceType;
}

/// When a road tax was paid. Only the expiry is stored, and Malaysian road
/// tax runs 12 months, so the payment is placed a year before expiry.
DateTime roadTaxPaidOn(RoadTax r) =>
    DateTime(r.expiryDate.year - 1, r.expiryDate.month, r.expiryDate.day);

List<CostItem> collectCosts({
  required List<FuelLog> fuelLogs,
  required List<ServiceVisit> serviceVisits,
  required List<Insurance> insurances,
  required List<RoadTax> roadTaxes,
}) => [
  for (final f in fuelLogs)
    CostItem(date: f.date, category: CostCategory.fuel, amount: f.totalCost),
  for (final s in serviceVisits)
    CostItem(
      date: s.date,
      category: CostCategory.service,
      amount: computeNetCost(s.cost, s.discount),
      serviceType: s.type ?? ServiceVisitType.general,
    ),
  for (final i in insurances)
    CostItem(
      date: i.startDate,
      category: CostCategory.insurance,
      amount: i.premium,
    ),
  for (final r in roadTaxes)
    CostItem(
      date: roadTaxPaidOn(r),
      category: CostCategory.roadTax,
      amount: r.amount,
    ),
];

/// Years that have at least one record with a cost, newest first.
List<int> yearsWithCosts(List<CostItem> items) {
  final years = {
    for (final i in items)
      if (i.amount != null) i.date.year,
  }.toList()..sort((a, b) => b.compareTo(a));
  return years;
}

/// Fuel cost per km by the full-tank method: each fill-up pays for the
/// distance driven since the previous one (ordered by odometer). With
/// [year], only fill-ups dated in that year count. Null without at least
/// one usable pair of fill-ups.
({double perKm, int distanceKm})? fuelCostPerKm(
  List<FuelLog> logs, {
  int? year,
}) {
  final sorted = [...logs]
    ..sort((a, b) {
      final c = a.odometerKm.compareTo(b.odometerKm);
      if (c != 0) return c;
      final d = a.date.compareTo(b.date);
      return d != 0 ? d : a.id.compareTo(b.id);
    });
  var distance = 0;
  var cost = 0.0;
  for (var i = 1; i < sorted.length; i++) {
    final log = sorted[i];
    if (year != null && log.date.year != year) continue;
    final d = log.odometerKm - sorted[i - 1].odometerKm;
    if (d <= 0) continue;
    distance += d;
    cost += log.totalCost;
  }
  if (distance == 0) return null;
  return (perKm: cost / distance, distanceKm: distance);
}

class InsightsSummary {
  const InsightsSummary({
    required this.total,
    required this.byCategory,
    required this.serviceByType,
    required this.byMonth,
    required this.byYear,
    required this.missingCostCount,
  });

  final double total;

  /// Categories with spend, in [CostCategory] order.
  final Map<CostCategory, double> byCategory;

  /// Service spend per [ServiceVisitType], largest first.
  final Map<String, double> serviceByType;

  /// 12 monthly totals (Jan..Dec) when a year is selected; empty otherwise.
  final List<double> byMonth;

  /// Totals per year, oldest first, for "All time"; empty otherwise.
  final Map<int, double> byYear;

  /// Records in range whose cost was left blank (not counted).
  final int missingCostCount;

  bool get isEmpty => total == 0;
}

/// Totals for [year], or for all time when [year] is null.
InsightsSummary summarize(List<CostItem> items, {int? year}) {
  final inRange = [
    for (final i in items)
      if (year == null || i.date.year == year) i,
  ];

  var total = 0.0;
  var missing = 0;
  final byCategory = <CostCategory, double>{};
  final serviceByType = <String, double>{};
  final byMonth = year == null ? <double>[] : List<double>.filled(12, 0);
  final byYear = <int, double>{};

  for (final i in inRange) {
    final a = i.amount;
    if (a == null) {
      missing++;
      continue;
    }
    total += a;
    byCategory[i.category] = (byCategory[i.category] ?? 0) + a;
    if (i.category == CostCategory.service) {
      final t = i.serviceType ?? ServiceVisitType.general;
      serviceByType[t] = (serviceByType[t] ?? 0) + a;
    }
    if (year != null) {
      byMonth[i.date.month - 1] += a;
    } else {
      byYear[i.date.year] = (byYear[i.date.year] ?? 0) + a;
    }
  }

  return InsightsSummary(
    total: total,
    byCategory: {
      for (final c in CostCategory.values)
        if ((byCategory[c] ?? 0) > 0) c: byCategory[c]!,
    },
    serviceByType: Map.fromEntries(
      serviceByType.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value)),
    ),
    byMonth: byMonth,
    byYear: Map.fromEntries(
      byYear.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    ),
    missingCostCount: missing,
  );
}
