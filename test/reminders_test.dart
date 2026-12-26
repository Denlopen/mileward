import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/features/reminders/reminder_plan.dart';
import 'package:mileward/features/reminders/reminder_scheduler.dart';

class FakeSink implements ReminderSink {
  final calls = <List<PlannedReminder>>[];

  @override
  Future<void> replaceAll(List<PlannedReminder> reminders) async =>
      calls.add(reminders);
}

void main() {
  late AppDatabase db;
  late int hatch;
  final now = DateTime(2026, 12, 4, 10);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    hatch = await db.insertVehicle(
      VehiclesCompanion.insert(make: 'Acme', model: 'Hatch', plate: 'ABC 1234'),
    );
  });
  tearDown(() => db.close());

  Future<void> insurance(
    DateTime expiry, {
    String status = InsuranceStatus.active,
    String? provider,
  }) => db.insertInsurance(
    InsuranceCompanion.insert(
      vehicleId: hatch,
      insuranceType: InsuranceType.comprehensive,
      startDate: DateTime(expiry.year - 1, expiry.month, expiry.day),
      expiryDate: expiry,
      status: Value(status),
      provider: Value(provider),
    ),
  );

  Future<List<PlannedReminder>> plan() =>
      ReminderScheduler(db, FakeSink(), clock: () => now).plan();

  test('nothing to remind about gives no reminders', () async {
    expect(await plan(), isEmpty);
  });

  test('insurance: 30 days before and on the day, at 9:00', () async {
    await insurance(DateTime(2027, 1, 14), provider: 'Insurer A');
    final r = await plan();
    expect(r.map((e) => e.at), [
      DateTime(2026, 12, 15, 9),
      DateTime(2027, 1, 14, 9),
    ]);
    expect(r[0].title, 'Insurance expires in 30 days');
    expect(
      r[0].body,
      'Acme Hatch (ABC 1234): the Insurer A policy expires on 14 Jan 2027.',
    );
    expect(r[1].title, 'Insurance expires today');
  });

  test(
    'only the latest active policy counts (older ones were renewed)',
    () async {
      await insurance(DateTime(2026, 12, 20)); // renewed
      await insurance(DateTime(2027, 1, 14));
      await insurance(DateTime(2027, 6, 1), status: InsuranceStatus.cancelled);
      final r = await plan();
      expect(r.map((e) => e.at), [
        DateTime(2026, 12, 15, 9),
        DateTime(2027, 1, 14, 9),
      ]);
    },
  );

  test('insurance and road tax ending the same day share reminders', () async {
    Future<void> roadTax(DateTime expiry) => db.insertRoadTax(
      RoadTaxCompanion.insert(
        vehicleId: hatch,
        roadTaxType: RoadTaxType.privateVehicle,
        expiryDate: expiry,
      ),
    );
    await insurance(DateTime(2027, 1, 14), provider: 'Insurer A');
    await roadTax(DateTime(2027, 1, 14));
    final r = await plan();
    expect(r.map((e) => (e.title, e.body)), [
      (
        'Insurance and road tax expire in 30 days',
        'Acme Hatch (ABC 1234): the Insurer A policy and the road tax expire '
            'on 14 Jan 2027.',
      ),
      (
        'Insurance and road tax expire today',
        'Acme Hatch (ABC 1234): renew the Insurer A policy and the road tax '
            'today.',
      ),
    ]);
    // A day apart, each has its own.
    await roadTax(DateTime(2027, 1, 15));
    expect(await plan(), hasLength(4));
  });

  test('past moments are skipped, including earlier today', () async {
    await db.insertRoadTax(
      RoadTaxCompanion.insert(
        vehicleId: hatch,
        roadTaxType: RoadTaxType.privateVehicle,
        expiryDate: DateTime(2026, 12, 10), // 30-day point already passed
      ),
    );
    await insurance(DateTime(2026, 12, 4)); // 9:00 today, now is 10:00
    final r = await plan();
    expect(r, hasLength(1));
    expect(r.single.at, DateTime(2026, 12, 10, 9));
    expect(r.single.title, 'Road tax expires today');
  });

  test('service: 7 days before and on the due date', () async {
    await db.insertServiceVisit(
      ServiceVisitsCompanion.insert(
        vehicleId: hatch,
        date: DateTime(2026, 6, 15),
        type: const Value(ServiceVisitType.coolant),
        nextDueDate: Value(DateTime(2026, 12, 15)),
      ),
    );
    // Without a due date there is nothing to remind about.
    await db.insertServiceVisit(
      ServiceVisitsCompanion.insert(
        vehicleId: hatch,
        date: DateTime(2026, 6, 20),
      ),
    );
    final r = await plan();
    expect(r.map((e) => e.at), [
      DateTime(2026, 12, 8, 9),
      DateTime(2026, 12, 15, 9),
    ]);
    expect(r[0].title, 'Coolant due in 7 days');
    expect(r[1].body, 'Acme Hatch (ABC 1234): coolant due today.');
  });

  test('a nickname names the vehicle', () async {
    await db.updateVehicle(
      hatch,
      const VehiclesCompanion(nickname: Value('Blue')),
    );
    await insurance(DateTime(2027, 1, 14));
    expect((await plan()).first.body, startsWith('Blue (ABC 1234):'));
  });

  test('reminders are sorted across vehicles', () async {
    final city = await db.insertVehicle(
      VehiclesCompanion.insert(make: 'Acme', model: 'Sedan', plate: 'WXY 1'),
    );
    await insurance(DateTime(2027, 3, 1));
    await db.insertRoadTax(
      RoadTaxCompanion.insert(
        vehicleId: city,
        roadTaxType: RoadTaxType.privateVehicle,
        expiryDate: DateTime(2027, 2, 1),
      ),
    );
    final at = (await plan()).map((e) => e.at).toList();
    expect(at, [...at]..sort());
    expect(at, hasLength(4));
  });

  test('the scheduler replans on start and after a change', () async {
    final sink = FakeSink();
    final s = ReminderScheduler(
      db,
      sink,
      clock: () => now,
      debounce: const Duration(milliseconds: 10),
    );
    await s.start();
    expect(sink.calls, [isEmpty]);

    await insurance(DateTime(2027, 1, 14));
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(sink.calls.length, 2);
    expect(sink.calls.last, hasLength(2));

    await s.stop();
  });
}
