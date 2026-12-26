import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/features/dashboard/due_items.dart';

import 'package:mileward/features/health/cover_detail_screen.dart';

import 'helpers.dart';

void main() {
  group('due items', () {
    late AppDatabase db;
    late int v;
    final now = DateTime(2026, 12, 4, 10);

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      v = await db.insertVehicle(
        VehiclesCompanion.insert(make: 'Acme', model: 'Hatch', plate: 'A 1'),
      );
    });
    tearDown(() => db.close());

    Future<void> insurance(
      DateTime expiry, {
      String? provider,
      String? status,
    }) => db.insertInsurance(
      InsuranceCompanion.insert(
        vehicleId: v,
        insuranceType: InsuranceType.comprehensive,
        startDate: DateTime(expiry.year - 1, expiry.month, expiry.day),
        expiryDate: expiry,
        provider: Value(provider),
        status: Value(status ?? InsuranceStatus.active),
      ),
    );

    Future<void> roadTax(DateTime expiry) => db.insertRoadTax(
      RoadTaxCompanion.insert(
        vehicleId: v,
        roadTaxType: RoadTaxType.privateVehicle,
        expiryDate: expiry,
      ),
    );

    ServiceVisit visit(int id, String? type, {DateTime? due, int? km}) =>
        ServiceVisit(
          id: id,
          vehicleId: v,
          date: DateTime(2026, 5, id),
          type: type,
          createdAt: DateTime(2026),
          nextDueDate: due,
          nextDueKm: km,
        );

    // The car is at 50,000 km.
    Future<List<DueItem>> items([
      List<ServiceVisit> visits = const [],
      int odometerKm = 50000,
    ]) async => dueItems(
      visits: visits,
      odometerKm: odometerKm,
      insurances: await db.select(db.insurances).get(),
      roadTaxes: await db.select(db.roadTaxes).get(),
      now: now,
    );

    test('nothing logged gives nothing due', () async {
      expect(await items(), isEmpty);
      // A service without a due point gets no made-up one.
      expect(await items([visit(1, ServiceVisitType.oilChange)]), isEmpty);
    });

    test('each service is due at its own point', () async {
      final r = await items([
        visit(1, ServiceVisitType.oilChange, km: 55000),
        visit(2, ServiceVisitType.coolant, due: DateTime(2028, 5)),
        visit(3, ServiceVisitType.brakePads, km: 49000),
        visit(4, ServiceVisitType.tyres),
      ]);
      expect(r.map((e) => (e.title, e.kmLeft, e.date)), [
        ('Brake pads overdue', -1000, null),
        // Nearer than a date years away.
        ('Oil change', 5000, null),
        ('Coolant', null, DateTime(2028, 5)),
      ]);
    });

    test('km need a known odometer', () async {
      final oil = visit(1, ServiceVisitType.oilChange, km: 55000);
      expect(await items([oil], 0), isEmpty);
    });

    test('overdue first, then soon, then later by date', () async {
      await insurance(DateTime(2027, 6, 1), provider: 'Insurer A'); // later
      await roadTax(DateTime(2026, 12, 20)); // soon
      final r = await items([
        visit(1, null, due: DateTime(2026, 11, 1), km: 49700),
      ]); // overdue
      expect(r.map((e) => e.kind), [
        DueKind.service,
        DueKind.roadTax,
        DueKind.insurance,
      ]);
      expect(r[0].title, 'Service overdue');
      expect(r[0].detail, '1 Nov 2026 · 300 km over');
      expect(r[1].title, 'Road tax expires soon');
      expect(r[1].detail, 'Expires 20 Dec 2026');
      expect(r[2].title, 'Insurance');
      expect(r[2].detail, 'Expires 1 Jun 2027 · Insurer A');
    });

    test('expired and expiring today', () async {
      await insurance(DateTime(2026, 12, 1));
      await roadTax(DateTime(2026, 12, 4));
      final r = await items();
      expect(r[0].title, 'Insurance expired');
      expect(r[0].detail, 'Expired 1 Dec 2026');
      expect(r[1].title, 'Road tax expires soon');
      expect(r[1].detail, 'Expires today');
    });

    test('insurance and road tax ending the same day are one item', () async {
      await insurance(DateTime(2026, 12, 20), provider: 'Insurer A');
      await roadTax(DateTime(2026, 12, 20));
      final one = (await items()).single;
      expect(one.kind, DueKind.insurance);
      expect(one.name, 'Insurance and road tax');
      expect(one.title, 'Insurance and road tax expire soon');
      expect(one.detail, 'Expire 20 Dec 2026 · Insurer A');
      // A day apart, each is its own.
      await roadTax(DateTime(2026, 12, 21));
      expect((await items()).map((e) => e.name), ['Insurance', 'Road tax']);
    });

    test('only the latest active policy and latest road tax count', () async {
      await insurance(DateTime(2026, 12, 1)); // renewed below
      await insurance(DateTime(2027, 12, 1));
      await insurance(
        DateTime(2026, 12, 10),
        status: InsuranceStatus.cancelled,
      );
      await roadTax(DateTime(2025, 12, 1));
      await roadTax(DateTime(2026, 12, 31));
      final r = await items();
      expect(r, hasLength(2));
      expect(r.map((e) => e.date), [
        DateTime(2026, 12, 31),
        DateTime(2027, 12, 1),
      ]);
    });

    test(
      'a km-only service sorts after dated items at the same level',
      () async {
        await roadTax(DateTime(2026, 12, 15));
        final r = await items([visit(1, null, km: 50500)]);
        expect(r.map((e) => e.kind), [DueKind.roadTax, DueKind.service]);
        expect(r[1].detail, '500 km left');
      },
    );
  });

  testWidgets('dashboard shows insurance and road tax ending together as one', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final v = await addHatch(tester, db);
    final today = DateTime.now();
    final ends = DateTime(today.year, today.month, today.day + 200);
    await tester.runAsync(() async {
      await db.insertInsurance(
        InsuranceCompanion.insert(
          vehicleId: v,
          insuranceType: InsuranceType.comprehensive,
          startDate: today,
          expiryDate: ends,
        ),
      );
      await db.insertRoadTax(
        RoadTaxCompanion.insert(
          vehicleId: v,
          roadTaxType: RoadTaxType.privateVehicle,
          expiryDate: ends,
        ),
      );
    });
    await pumpApp(tester, db);
    expect(find.text('Insurance and road tax end in'), findsOneWidget);
    expect(find.text('Insurance'), findsNothing);
    expect(find.text('Road tax'), findsNothing);

    // The road tax is still a tap away.
    await tester.tap(find.text('Insurance and road tax end in'));
    await settle(tester);
    await tester.tap(find.text('Ends on the same day'));
    await settle(tester);
    expect(find.byType(RoadTaxScreen), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('dashboard lists service, insurance and road tax', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final v = await addHatch(tester, db);
    final today = DateTime.now();
    await tester.runAsync(() async {
      await db.insertInsurance(
        InsuranceCompanion.insert(
          vehicleId: v,
          insuranceType: InsuranceType.comprehensive,
          startDate: DateTime(today.year - 1, today.month, today.day - 10),
          expiryDate: DateTime(today.year, today.month, today.day - 10),
        ),
      );
      await db.insertRoadTax(
        RoadTaxCompanion.insert(
          vehicleId: v,
          roadTaxType: RoadTaxType.privateVehicle,
          expiryDate: DateTime(today.year + 1, today.month, 1),
        ),
      );
    });
    await pumpApp(tester, db);

    // The expired insurance is next up; road tax is also due.
    expect(find.text('Insurance expired'), findsOneWidget);
    expect(find.text('Road tax'), findsOneWidget);
    // Insurance leads the card, so it isn't repeated as a row under it.
    expect(find.text('Insurance'), findsNothing);
    expect(find.text('Service'), findsOneWidget);

    // Tapping the insurance card opens its page.
    await tester.tap(find.text('Insurance expired'));
    await settle(tester);
    expect(find.byType(InsuranceScreen), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(InsuranceScreen),
        matching: find.text('Expired'),
      ),
      findsOneWidget,
    );
    await tester.pageBack();
    await settle(tester);

    // So does a row under it, and not the lead item's page.
    await tester.tap(find.text('Road tax'));
    await settle(tester);
    expect(find.byType(RoadTaxScreen), findsOneWidget);
    expect(find.byType(InsuranceScreen), findsNothing);

    await unmount(tester, db);
  });
}
