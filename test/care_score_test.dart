import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/features/insights/care_score.dart';

void main() {
  late AppDatabase db;
  late int id;

  /// Vehicle with a 6-month / 10,000 km interval at [odometer] km.
  Future<void> vehicle({
    int odometer = 0,
    int months = 6,
    int km = 10000,
  }) async {
    id = await db.insertVehicle(
      VehiclesCompanion.insert(
        make: 'Acme',
        model: 'Hatch',
        plate: 'ABC 1234',
        odometerKm: Value(odometer),
        serviceIntervalMonths: Value(months),
        serviceIntervalKm: Value(km),
      ),
    );
  }

  Future<void> visit(DateTime date, [int? odo]) => db.insertServiceVisit(
    ServiceVisitsCompanion.insert(
      vehicleId: id,
      date: date,
      odometerKm: Value(odo),
    ),
  );

  Future<CareScoreResult> score(DateTime now) async => computeCareScore(
    vehicle: (await db.vehicleById(id))!,
    visits: await db.select(db.serviceVisits).get(),
    now: now,
  );

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('needs two service days', () async {
    await vehicle();
    expect(
      (await score(DateTime(2026, 6, 1)) as CareNotEnoughHistory)
          .visitsNeeded,
      2,
    );
    await visit(DateTime(2026, 1, 1, 9));
    await visit(DateTime(2026, 1, 1, 15)); // same day counts once
    expect(
      (await score(DateTime(2026, 6, 1)) as CareNotEnoughHistory)
          .visitsNeeded,
      1,
    );
  });

  test('no interval gives no score', () async {
    await vehicle(months: 0, km: 0);
    await visit(DateTime(2026, 1, 1));
    await visit(DateTime(2026, 6, 1));
    expect(await score(DateTime(2026, 7, 1)), isA<CareNoInterval>());
  });

  test('on time and up to date scores 100', () async {
    await vehicle(odometer: 20000);
    await visit(DateTime(2026, 1, 1), 10000);
    await visit(DateTime(2026, 7, 1), 19000);
    final s = await score(DateTime(2026, 9, 1)) as CareScore;
    expect(s.score, 100);
    expect(s.label, 'Excellent');
    expect((s.onTime, s.intervals, s.overdue), (1, 1, false));
  });

  test('a service later than the month interval is late', () async {
    await vehicle();
    await visit(DateTime(2025, 1, 1));
    await visit(DateTime(2025, 9, 1)); // 8 months: late
    await visit(DateTime(2026, 2, 1)); // 5 months: on time
    final s = await score(DateTime(2026, 3, 1)) as CareScore;
    expect((s.onTime, s.intervals), (1, 2));
    expect(s.score, 35 + 30);
    expect(s.label, 'Fair');
  });

  test('the month interval allows 10% grace', () async {
    await vehicle();
    await visit(DateTime(2026, 1, 1));
    // Due 1 Jul; 6 months * 30 days * 10% = 18 days grace.
    await visit(DateTime(2026, 7, 19));
    expect((await score(DateTime(2026, 8, 1)) as CareScore).onTime, 1);
  });

  test('more km than the interval plus grace is late', () async {
    await vehicle(odometer: 22000);
    await visit(DateTime(2026, 1, 1), 10000);
    await visit(DateTime(2026, 3, 1), 21001); // limit 11,000 km
    final s = await score(DateTime(2026, 4, 1)) as CareScore;
    expect(s.onTime, 0);
    expect(s.overdue, isFalse);
    expect(s.score, 30);
    expect(s.label, 'Needs attention');
  });

  test('km within grace is on time; missing odometers skip the km check',
      () async {
    await vehicle(odometer: 21000);
    await visit(DateTime(2026, 1, 1), 10000);
    await visit(DateTime(2026, 3, 1), 20900);
    await visit(DateTime(2026, 5, 1)); // no reading
    final s = await score(DateTime(2026, 6, 1)) as CareScore;
    expect((s.onTime, s.intervals), (2, 2));
  });

  test('overdue today loses the up-to-date points', () async {
    await vehicle();
    await visit(DateTime(2026, 1, 1));
    await visit(DateTime(2026, 6, 1));
    // Due 1 Dec + 18 days grace.
    final onTime = await score(DateTime(2026, 12, 19)) as CareScore;
    expect(onTime.overdue, isFalse);
    final late = await score(DateTime(2026, 12, 20)) as CareScore;
    expect(late.overdue, isTrue);
    expect(late.score, 70);
    expect(late.label, 'Good');
  });

  test('overdue by km today', () async {
    await vehicle(odometer: 31001);
    await visit(DateTime(2026, 1, 1), 10000);
    await visit(DateTime(2026, 3, 1), 20000);
    final s = await score(DateTime(2026, 4, 1)) as CareScore;
    expect(s.overdue, isTrue);
  });
}
