import 'package:flutter_test/flutter_test.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/features/insights/care_score.dart';

var _id = 0;

ServiceVisit _visit(
  DateTime date, {
  int? km,
  DateTime? due,
  int? dueKm,
  String type = ServiceVisitType.oilChange,
}) => ServiceVisit(
  id: ++_id,
  vehicleId: 1,
  date: date,
  odometerKm: km,
  type: type,
  createdAt: date,
  nextDueDate: due,
  nextDueKm: dueKm,
);

CareScoreResult _score(
  List<ServiceVisit> visits,
  DateTime now, {
  int odometer = 0,
}) => computeCareScore(
  vehicle: Vehicle(
    id: 1,
    make: 'Acme',
    model: 'Hatch',
    plate: 'ABC 1234',
    fuelType: 'petrol',
    odometerKm: odometer,
    tintSource: 'paint',
    serviceIntervalKm: 10000,
    serviceIntervalMonths: 6,
    vehicleType: 'car',
    createdAt: DateTime(2020),
  ),
  visits: visits,
  now: now,
);

void main() {
  test('no due points give no score, however many visits', () {
    expect(_score([], DateTime(2026)), isA<CareNoDueDates>());
    expect(
      _score([
        _visit(DateTime(2025)),
        _visit(DateTime(2026)),
      ], DateTime(2026, 2)),
      isA<CareNoDueDates>(),
    );
  });

  test('a due point needs the next visit of the same service', () {
    final oil = _visit(DateTime(2026), due: DateTime(2026, 7));
    expect(_score([oil], DateTime(2026, 2)), isA<CareNotEnoughHistory>());
    final battery = _visit(DateTime(2026, 3), type: ServiceVisitType.battery);
    expect(
      _score([oil, battery], DateTime(2026, 4)),
      isA<CareNotEnoughHistory>(),
    );
    // The same day is the same service.
    final again = _visit(DateTime(2026, 1, 1, 15));
    expect(
      _score([oil, again], DateTime(2026, 4)),
      isA<CareNotEnoughHistory>(),
    );
  });

  test('on time and up to date scores 100', () {
    final s = _score(
      [
        _visit(DateTime(2026), km: 10000, due: DateTime(2026, 7), dueKm: 20000),
        _visit(DateTime(2026, 7), km: 19000, dueKm: 29000),
      ],
      DateTime(2026, 9),
      odometer: 20000,
    ) as CareScore;
    expect((s.score, s.label), (100, 'Excellent'));
    expect((s.onTime, s.intervals, s.overdue), (1, 1, false));
  });

  test('each service is held to its own due date, with 10% grace', () {
    CareScore done(DateTime day) => _score([
      // 181 days apart: 18 days of grace.
      _visit(DateTime(2026), due: DateTime(2026, 7)),
      _visit(day),
      // Two years for the coolant, and still fine.
      _visit(
        DateTime(2025),
        type: ServiceVisitType.coolant,
        due: DateTime(2027),
      ),
    ], day) as CareScore;
    expect(done(DateTime(2026, 7, 19)).onTime, 1);
    final late = done(DateTime(2026, 7, 20));
    expect((late.onTime, late.score, late.label), (0, 30, 'Needs attention'));
  });

  test('km count too, and a missing reading skips them', () {
    CareScore at(int? km) => _score([
      _visit(DateTime(2026), km: 10000, dueKm: 20000),
      _visit(DateTime(2026, 3), km: km),
    ], DateTime(2026, 4)) as CareScore;
    expect(at(21000).onTime, 1);
    expect(at(21001).onTime, 0);
    expect(at(null).onTime, 1);
  });

  test('any overdue service loses the up-to-date points', () {
    final visits = [
      _visit(DateTime(2026), due: DateTime(2026, 7)),
      _visit(DateTime(2026, 6), km: 20000, dueKm: 30000),
      _visit(DateTime(2026), type: ServiceVisitType.brakePads, dueKm: 25000),
    ];
    final now = DateTime(2026, 8);
    expect(
      (_score(visits, now, odometer: 25000) as CareScore).overdue,
      isFalse,
    );
    final s = _score(visits, now, odometer: 25001) as CareScore;
    expect((s.overdue, s.score, s.label), (true, 70, 'Good'));
  });
}
