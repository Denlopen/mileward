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

    Future<List<DueItem>> items((DateTime?, int?)? service) async => dueItems(
      service: service,
      insurances: await db.select(db.insurances).get(),
      roadTaxes: await db.select(db.roadTaxes).get(),
      now: now,
    );

    test('nothing logged gives nothing due', () async {
      expect(await items(null), isEmpty);
      expect(await items((null, null)), isEmpty);
    });

    test('overdue first, then soon, then later by date', () async {
      await insurance(DateTime(2027, 6, 1), provider: 'Insurer A'); // later
      await roadTax(DateTime(2026, 12, 20)); // soon
      final r = await items((DateTime(2026, 11, 1), -300)); // overdue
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
      final r = await items(null);
      expect(r[0].title, 'Insurance expired');
      expect(r[0].detail, 'Expired 1 Dec 2026');
      expect(r[1].title, 'Road tax expires soon');
      expect(r[1].detail, 'Expires today');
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
      final r = await items(null);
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
        final r = await items((null, 500));
        expect(r.map((e) => e.kind), [DueKind.roadTax, DueKind.service]);
        expect(r[1].detail, '500 km left');
      },
    );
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
