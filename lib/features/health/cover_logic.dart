/// Pure rules for insurance and road tax: which record is current, days
/// left, how far through its term, and the dates of a renewal.
library;

import '../../data/database.dart';

/// The policy that counts now: the latest expiry that isn't cancelled.
Insurance? currentInsurance(List<Insurance> all) {
  final live = [
    for (final i in all)
      if (i.status != InsuranceStatus.cancelled) i,
  ];
  if (live.isEmpty) return null;
  return live.reduce((a, b) => a.expiryDate.isAfter(b.expiryDate) ? a : b);
}

/// The road tax that counts now: the latest expiry.
RoadTax? currentRoadTax(List<RoadTax> all) {
  if (all.isEmpty) return null;
  return all.reduce((a, b) => a.expiryDate.isAfter(b.expiryDate) ? a : b);
}

/// Cover or a warranty ending within this many days counts as ending soon,
/// on every screen.
const kExpiringSoonDays = 30;

/// The expiry in [others] that [expiry] seems to repeat: two terms ending
/// within a month of each other are likely one entry logged twice. Null
/// when there is none.
DateTime? sameTerm(DateTime expiry, Iterable<DateTime> others) {
  for (final o in others) {
    if (daysUntil(o, expiry).abs() <= 30) return o;
  }
  return null;
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// Whole days from today to [expiry]; negative once it has passed.
int daysUntil(DateTime expiry, DateTime now) =>
    _day(expiry).difference(_day(now)).inDays;

/// Ended: the day after [date] has begun. On the expiry day itself the
/// cover still holds.
bool isPast(DateTime date, DateTime now) => daysUntil(date, now) < 0;

/// How far through [start]..[end] today is, 0 to 1.
double termProgress(DateTime start, DateTime end, DateTime now) {
  final total = _day(end).difference(_day(start)).inDays;
  if (total <= 0) return 1;
  final gone = _day(now).difference(_day(start)).inDays;
  return (gone / total).clamp(0.0, 1.0);
}

/// A renewal starts when the old cover ends, or today if it already has.
DateTime _renewalStart(DateTime oldExpiry, DateTime now) {
  final end = _day(oldExpiry);
  final today = _day(now);
  return end.isBefore(today) ? today : end;
}

/// The renewal's term: a year from [_renewalStart].
({DateTime start, DateTime expiry}) renewalTerm(
  DateTime oldExpiry,
  DateTime now,
) {
  final start = _renewalStart(oldExpiry, now);
  return (start: start, expiry: addMonths(start, 12));
}
