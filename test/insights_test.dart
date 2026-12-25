import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/features/insights/insights_screen.dart';
import 'package:mileward/features/insights/insights_logic.dart';

import 'helpers.dart';

/// One vehicle with costs across 2025 and 2026.
///
/// 2026: fuel 65.60 + 61.50, service 180 (200 - 20 off) + 300,
///       insurance 1200, road tax 90  => 1897.10; 1 record without cost.
/// 2025: fuel 61.50; 1 insurance without premium.
Future<int> seedCosts(AppDatabase db) async {
  final v = await db.insertVehicle(
    VehiclesCompanion.insert(make: 'Acme', model: 'Hatch', plate: 'ABC 1234'),
  );
  Future<void> fuel(DateTime d, int odo, double l, double total) =>
      db.insertFuelLog(FuelLogsCompanion.insert(
        vehicleId: v,
        date: d,
        odometerKm: odo,
        liters: l,
        pricePerLiter: 2.05,
        totalCost: total,
      ));
  await fuel(DateTime(2025, 12, 20), 10000, 30, 61.50);
  await fuel(DateTime(2026, 1, 10), 10400, 32, 65.60);
  await fuel(DateTime(2026, 2, 5), 10800, 30, 61.50);

  await db.insertServiceVisit(ServiceVisitsCompanion.insert(
    vehicleId: v,
    date: DateTime(2026, 3, 1),
    nextDueDate: Value(DateTime(2026, 9, 1)),
    type: const Value(ServiceVisitType.oilChange),
    cost: const Value(200),
    discount: const Value(20),
  ));
  await db.insertServiceVisit(ServiceVisitsCompanion.insert(
    vehicleId: v,
    date: DateTime(2026, 3, 15),
    type: const Value(ServiceVisitType.brakePads),
    cost: const Value(300),
  ));
  await db.insertServiceVisit(ServiceVisitsCompanion.insert(
    vehicleId: v,
    date: DateTime(2026, 4, 1),
    type: const Value(ServiceVisitType.inspection),
  ));

  await db.insertInsurance(InsuranceCompanion.insert(
    vehicleId: v,
    insuranceType: InsuranceType.comprehensive,
    startDate: DateTime(2026, 1, 15),
    expiryDate: DateTime(2027, 1, 14),
    premium: const Value(1200),
  ));
  await db.insertInsurance(InsuranceCompanion.insert(
    vehicleId: v,
    insuranceType: InsuranceType.comprehensive,
    startDate: DateTime(2025, 1, 15),
    expiryDate: DateTime(2026, 1, 14),
  ));

  await db.insertRoadTax(RoadTaxCompanion.insert(
    vehicleId: v,
    roadTaxType: RoadTaxType.privateVehicle,
    expiryDate: DateTime(2027, 1, 15),
    amount: const Value(90),
  ));
  return v;
}

Future<List<CostItem>> loadCosts(AppDatabase db) async => collectCosts(
  fuelLogs: await db.select(db.fuelLogs).get(),
  serviceVisits: await db.select(db.serviceVisits).get(),
  insurances: await db.select(db.insurances).get(),
  roadTaxes: await db.select(db.roadTaxes).get(),
);

/// Phone width (overflow fails the test), tall enough to build every row.
void useTallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Future<void> openInsights(WidgetTester tester) async {
  await tester.tap(find.byTooltip('More'));
  await settle(tester);
  await tester.tap(find.text('Insights'));
  await settle(tester);
}

void main() {
  group('insights logic', () {
    late AppDatabase db;
    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      await seedCosts(db);
    });
    tearDown(() => db.close());

    test('road tax is dated a year before expiry', () async {
      final r = (await db.select(db.roadTaxes).get()).single;
      expect(roadTaxPaidOn(r), DateTime(2026, 1, 15));
    });

    test('years with costs, newest first', () async {
      expect(yearsWithCosts(await loadCosts(db)), [2026, 2025]);
    });

    test('a single year: totals, categories, months, missing', () async {
      final s = summarize(await loadCosts(db), year: 2026);
      expect(s.total, closeTo(1897.10, 1e-9));
      expect(s.byCategory.keys, [
        CostCategory.fuel,
        CostCategory.service,
        CostCategory.insurance,
        CostCategory.roadTax,
      ]);
      expect(s.byCategory[CostCategory.fuel], closeTo(127.10, 1e-9));
      expect(s.byCategory[CostCategory.service], 480);
      expect(s.byCategory[CostCategory.insurance], 1200);
      expect(s.byCategory[CostCategory.roadTax], 90);
      // Largest first; the visit without a cost is not a type with spend.
      expect(s.serviceByType, {
        ServiceVisitType.brakePads: 300,
        ServiceVisitType.oilChange: 180,
      });
      expect(s.byMonth, hasLength(12));
      expect(s.byMonth[0], closeTo(1355.60, 1e-9)); // fuel + insurance + tax
      expect(s.byMonth[1], 61.50);
      expect(s.byMonth[2], 480);
      expect(s.byMonth[3], 0);
      expect(s.byYear, isEmpty);
      expect(s.missingCostCount, 1);
    });

    test('all time: per-year totals and every missing cost', () async {
      final s = summarize(await loadCosts(db));
      expect(s.total, closeTo(1958.60, 1e-9));
      expect(s.byYear.keys, [2025, 2026]);
      expect(s.byYear[2025], 61.50);
      expect(s.byMonth, isEmpty);
      expect(s.missingCostCount, 2);
    });

    test('a year without records is empty', () async {
      final s = summarize(await loadCosts(db), year: 2024);
      expect(s.isEmpty, isTrue);
      expect(s.missingCostCount, 0);
    });

    test('fuel cost per km uses the full-tank method', () async {
      final logs = await db.select(db.fuelLogs).get();
      final all = fuelCostPerKm(logs)!;
      expect(all.distanceKm, 800);
      expect(all.perKm, closeTo(127.10 / 800, 1e-9));
      // 2025 has only the first fill-up: no distance to price.
      expect(fuelCostPerKm(logs, year: 2025), isNull);
      expect(fuelCostPerKm(logs.take(1).toList()), isNull);
    });
  });

  group('insights screen', () {
    testWidgets('shows totals and switches to a single year', (tester) async {
      useTallView(tester);
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await seedCosts(db);
        await db.insertServiceVisit(
          ServiceVisitsCompanion.insert(
            vehicleId: 1,
            date: DateTime(2025, 9, 1),
            type: const Value(ServiceVisitType.oilChange),
            cost: const Value(0),
            nextDueDate: Value(DateTime(2026, 3, 1)),
          ),
        );
      });
      await pumpApp(tester, db);
      await openInsights(tester);

      expect(find.text('Total spent, all time'), findsOneWidget);
      expect(find.text('RM 1,958.60'), findsOneWidget);
      expect(
        find.text('Fuel: RM 0.16 per km over 800 km'),
        findsOneWidget,
      );
      expect(
        find.text('2 records have no cost and are not counted.'),
        findsOneWidget,
      );
      expect(find.text('SPEND BY YEAR'), findsOneWidget);

      // Care score: the oil was changed again in time, but that one was due
      // on 1 Sep 2026.
      expect(find.text('Care score · today'), findsOneWidget);
      expect(find.byKey(const Key('care-score')), findsOneWidget);
      expect(find.text('70'), findsOneWidget);
      expect(find.text('1 of 1 services on time'), findsOneWidget);
      expect(find.text('A service is overdue'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, '2026'));
      await settle(tester);

      expect(find.text('Total spent in 2026'), findsOneWidget);
      // Home stays mounted underneath and shows the same total.
      expect(
        find.descendant(
          of: find.byType(InsightsScreen),
          matching: find.text('RM 1,897.10'),
        ),
        findsOneWidget,
      );
      expect(
        find.text('1 record has no cost and is not counted.'),
        findsOneWidget,
      );
      expect(find.text('SPEND BY MONTH'), findsOneWidget);
      expect(find.text('Brake pads'), findsOneWidget);
      expect(find.text('Oil change'), findsOneWidget);
      expect(find.text('RM 1,200.00'), findsOneWidget);

      await unmount(tester, db);
    });

    testWidgets('a vehicle without costs shows the empty state',
        (tester) async {
      useTallView(tester);
      final db = AppDatabase(NativeDatabase.memory());
      await addHatch(tester, db);
      await pumpApp(tester, db);
      await openInsights(tester);

      expect(find.text('No costs yet'), findsOneWidget);
      expect(find.byKey(const Key('insights-total')), findsNothing);

      await unmount(tester, db);
    });

    testWidgets('a service without a cost shows the care card, no totals',
        (tester) async {
      useTallView(tester);
      final db = AppDatabase(NativeDatabase.memory());
      final v = await addHatch(tester, db);
      await tester.runAsync(
        () => db.insertServiceVisit(
          ServiceVisitsCompanion.insert(vehicleId: v, date: DateTime(2026, 3, 1)),
        ),
      );
      await pumpApp(tester, db);
      await openInsights(tester);

      expect(find.text('No due dates yet'), findsOneWidget);
      expect(
        find.text(
          'Add when the next one is due to a service visit to see whether '
          'this vehicle is serviced on time.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('No costs yet.'), findsOneWidget);
      expect(find.byKey(const Key('insights-total')), findsNothing);

      await unmount(tester, db);
    });
  });
}
