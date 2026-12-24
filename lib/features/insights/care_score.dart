/// Care score: how well a vehicle is looked after, from its own service
/// history and service interval only. Pure Dart, easy to test.
///
/// - 70 points: share of gaps between services that stayed within the
///   vehicle's interval (months and/or km, whichever comes first), with
///   [kCareGrace] grace.
/// - 30 points: the next service is not overdue today (same grace).
///
/// Visits on the same day count as one service. With fewer than
/// [kCareMinVisits] services, or no interval set, there is no score.
library;

import '../../data/database.dart';

const kCareMinVisits = 2;
const kCareGrace = 0.10;
const kCarePunctualityPoints = 70;
const kCareUpToDatePoints = 30;

sealed class CareScoreResult {
  const CareScoreResult();
}

/// Not enough history: [visitsNeeded] more services must be logged.
class CareNotEnoughHistory extends CareScoreResult {
  const CareNotEnoughHistory(this.visitsNeeded);
  final int visitsNeeded;
}

/// Both service intervals are switched off, so "on time" has no meaning.
class CareNoInterval extends CareScoreResult {
  const CareNoInterval();
}

class CareScore extends CareScoreResult {
  const CareScore({
    required this.score,
    required this.onTime,
    required this.intervals,
    required this.overdue,
  });

  /// 0..100.
  final int score;

  /// Gaps between services that were within the interval, of [intervals].
  final int onTime;
  final int intervals;

  /// The next service is overdue today.
  final bool overdue;

  String get label => switch (score) {
    >= 85 => 'Excellent',
    >= 70 => 'Good',
    >= 50 => 'Fair',
    _ => 'Needs attention',
  };
}

/// One service day: the date and the highest odometer reading logged.
typedef _Service = ({DateTime day, int? odometerKm});

List<_Service> _serviceDays(List<ServiceVisit> visits) {
  final byDay = <DateTime, int?>{};
  for (final v in visits) {
    final day = DateTime(v.date.year, v.date.month, v.date.day);
    final km = v.odometerKm;
    final prev = byDay[day];
    byDay[day] = (prev == null || (km != null && km > prev)) ? km : prev;
  }
  final days = byDay.keys.toList()..sort();
  return [for (final d in days) (day: d, odometerKm: byDay[d])];
}

/// Latest moment a service after [from] still counts as on time.
DateTime _dueBy(DateTime from, int months) => addMonths(
  from,
  months,
).add(Duration(days: (months * 30 * kCareGrace).round()));

int _kmLimit(int intervalKm) => (intervalKm * (1 + kCareGrace)).round();

CareScoreResult computeCareScore({
  required Vehicle vehicle,
  required List<ServiceVisit> visits,
  required DateTime now,
}) {
  final months = vehicle.serviceIntervalMonths;
  final km = vehicle.serviceIntervalKm;
  if (months <= 0 && km <= 0) return const CareNoInterval();

  final services = _serviceDays(visits);
  if (services.length < kCareMinVisits) {
    return CareNotEnoughHistory(kCareMinVisits - services.length);
  }

  bool late(_Service from, DateTime toDay, int? toKm) {
    if (months > 0 && toDay.isAfter(_dueBy(from.day, months))) return true;
    final fromKm = from.odometerKm;
    if (km > 0 && fromKm != null && toKm != null) {
      if (toKm - fromKm > _kmLimit(km)) return true;
    }
    return false;
  }

  var onTime = 0;
  for (var i = 1; i < services.length; i++) {
    final s = services[i];
    if (!late(services[i - 1], s.day, s.odometerKm)) onTime++;
  }
  final intervals = services.length - 1;
  final overdue = late(services.last, now, vehicle.odometerKm);

  final score =
      (kCarePunctualityPoints * onTime / intervals).round() +
      (overdue ? 0 : kCareUpToDatePoints);
  return CareScore(
    score: score,
    onTime: onTime,
    intervals: intervals,
    overdue: overdue,
  );
}
