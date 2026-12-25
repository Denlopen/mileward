/// Care score: how well a vehicle is looked after, from its own service
/// history and the due points entered with it only. Pure Dart, easy to test.
///
/// - 70 points: share of services done by the date and km the one before it
///   gave (whichever comes first), with [kCareGrace] of that gap as grace.
/// - 30 points: no service is overdue today (same grace).
///
/// Each kind of service counts on its own (see [serviceGroup]), and visits on
/// the same day as one. Without a due point there is no score.
library;

import '../../data/database.dart';
import '../service/service_due.dart';

const kCareGrace = 0.10;
const kCarePunctualityPoints = 70;
const kCareUpToDatePoints = 30;

sealed class CareScoreResult {
  const CareScoreResult();
}

/// A service has a due point, but its next visit isn't logged yet.
class CareNotEnoughHistory extends CareScoreResult {
  const CareNotEnoughHistory();
}

/// No visit says when the next one is due, so "on time" has no meaning.
class CareNoDueDates extends CareScoreResult {
  const CareNoDueDates();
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

  /// Services done by the time they were due, of [intervals].
  final int onTime;
  final int intervals;

  /// A service is overdue today.
  final bool overdue;

  String get label => switch (score) {
    >= 85 => 'Excellent',
    >= 70 => 'Good',
    >= 50 => 'Fair',
    _ => 'Needs attention',
  };
}

/// Whether being at [day] and [km] is past the due point of [from], and its
/// grace.
bool _late(ServiceVisit from, DateTime day, int? km) {
  if (from.nextDueDate case final due?) {
    final span = due.difference(from.date).inDays;
    final by = dayOf(due).add(Duration(days: (span * kCareGrace).round()));
    if (dayOf(day).isAfter(by)) return true;
  }
  final due = from.nextDueKm;
  if (due != null && km != null) {
    final span = due - (from.odometerKm ?? due);
    if (km > due + (span * kCareGrace).round()) return true;
  }
  return false;
}

CareScoreResult computeCareScore({
  required Vehicle vehicle,
  required List<ServiceVisit> visits,
  required DateTime now,
}) {
  if (!visits.any(hasDue)) return const CareNoDueDates();

  var onTime = 0;
  var intervals = 0;
  for (final list in visitsByService(visits).values) {
    // One per day, newest first; the first of a day is the one that counts.
    final days = <DateTime, ServiceVisit>{};
    for (final v in list) {
      days.putIfAbsent(dayOf(v.date), () => v);
    }
    final each = days.values.toList();
    for (var i = 1; i < each.length; i++) {
      final from = each[i], next = each[i - 1];
      if (!hasDue(from)) continue;
      intervals++;
      if (!_late(from, next.date, next.odometerKm)) onTime++;
    }
  }
  if (intervals == 0) return const CareNotEnoughHistory();

  final odometer = vehicle.odometerKm == 0 ? null : vehicle.odometerKm;
  final overdue = currentDues(visits).any((v) => _late(v, now, odometer));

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
