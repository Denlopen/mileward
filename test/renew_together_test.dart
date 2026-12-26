import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';

import 'helpers.dart';

final _switch = find.byKey(const Key('insurance-with-road-tax'));
final _amount = find.byKey(const Key('insurance-road-tax-amount'));

Future<(List<Insurance>, List<RoadTax>)> _saved(
  WidgetTester tester,
  AppDatabase db,
) async {
  // Both go in one transaction, which must end before the database is read.
  for (var i = 0; i < 4; i++) {
    await settle(tester);
  }
  return (await tester.runAsync(
    () async => (
      await db.select(db.insurances).get(),
      await db.select(db.roadTaxes).get(),
    ),
  ))!;
}

Future<void> _open(WidgetTester tester, String path) async {
  GoRouter.of(tester.element(find.byType(Scaffold).first)).push(path);
  await settle(tester);
  await settle(tester);
}

void main() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final ends = DateTime(now.year, now.month, now.day + 10);

  Future<(AppDatabase, int)> start(
    WidgetTester tester, {
    DateTime? insurance,
    DateTime? roadTax,
  }) async {
    final db = AppDatabase(NativeDatabase.memory());
    final car = await addHatch(tester, db);
    await tester.runAsync(() async {
      if (insurance != null) {
        await db.insertInsurance(
          InsuranceCompanion.insert(
            vehicleId: car,
            insuranceType: InsuranceType.thirdParty,
            provider: const Value('Insurer A'),
            startDate: addMonths(insurance, -12),
            expiryDate: insurance,
          ),
        );
      }
      if (roadTax != null) {
        await db.insertRoadTax(
          RoadTaxCompanion.insert(
            vehicleId: car,
            roadTaxType: RoadTaxType.commercialVehicle,
            expiryDate: roadTax,
          ),
        );
      }
    });
    await pumpApp(tester, db);
    return (db, car);
  }

  testWidgets('the switch logs a road tax ending with the insurance', (
    tester,
  ) async {
    final (db, car) = await start(tester);
    await _open(tester, '/insurance/new?vehicle=$car');
    expect(_amount, findsNothing);
    await tapVisible(tester, _switch);
    await tester.enterText(
      find.byKey(const Key('insurance-premium')),
      '1250.50',
    );
    await tester.enterText(_amount, '90');
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Add both'));

    final (insurances, roadTaxes) = await _saved(tester, db);
    expect(insurances.single.premium, 1250.5);
    expect(roadTaxes.single.amount, 90);
    expect(roadTaxes.single.roadTaxType, RoadTaxType.privateVehicle);
    expect(roadTaxes.single.expiryDate, insurances.single.expiryDate);
    await unmount(tester, db);
  });

  testWidgets('left off, only the insurance is logged', (tester) async {
    final (db, car) = await start(tester);
    await _open(tester, '/insurance/new?vehicle=$car');
    await tapVisible(tester, _switch);
    await tester.enterText(_amount, '90');
    await tapVisible(tester, _switch);
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Add insurance'),
    );
    final (insurances, roadTaxes) = await _saved(tester, db);
    expect(insurances, hasLength(1));
    expect(roadTaxes, isEmpty);
    await unmount(tester, db);
  });

  testWidgets('a renewal has it on when both end on the same day', (
    tester,
  ) async {
    final (db, car) = await start(tester, insurance: ends, roadTax: ends);
    await _open(tester, '/insurance/new?vehicle=$car&renew=1');
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Renew both'));
    final (insurances, roadTaxes) = await _saved(tester, db);
    expect(insurances, hasLength(2));
    expect(insurances.last.expiryDate, addMonths(ends, 12));
    expect(roadTaxes.last.expiryDate, addMonths(ends, 12));
    expect(roadTaxes.last.roadTaxType, RoadTaxType.commercialVehicle);
    await unmount(tester, db);
  });

  testWidgets('a renewal has it off when they end on different days', (
    tester,
  ) async {
    final (db, car) = await start(
      tester,
      insurance: ends,
      roadTax: addMonths(ends, 3),
    );
    await _open(tester, '/insurance/new?vehicle=$car&renew=1');
    expect(tester.widget<SwitchListTile>(_switch).value, isFalse);
    await unmount(tester, db);
  });

  testWidgets('a road tax already logged is pointed out, and nothing saved', (
    tester,
  ) async {
    final (db, car) = await start(tester, roadTax: addMonths(today, 12));
    await _open(tester, '/insurance/new?vehicle=$car&both=1');
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Add both'));
    await settle(tester); // it looks up both first
    expect(find.textContaining('has road tax ending'), findsOneWidget);
    await tester.tap(find.text('Go back'));
    await settle(tester);
    final (insurances, roadTaxes) = await _saved(tester, db);
    expect(insurances, isEmpty);
    expect(roadTaxes, hasLength(1));
    await unmount(tester, db);
  });

  testWidgets('the road tax form leads to the form for both', (tester) async {
    // No insurance logged: the year runs on from the road tax.
    final (db, car) = await start(tester, roadTax: ends);
    await _open(tester, '/road-tax/new?vehicle=$car&renew=1');
    await tapVisible(tester, find.byKey(const Key('road-tax-with-insurance')));
    await settle(tester);
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Renew both'));
    final (insurances, roadTaxes) = await _saved(tester, db);
    expect(insurances.single.startDate, ends);
    expect(insurances.single.expiryDate, addMonths(ends, 12));
    expect(roadTaxes, hasLength(2));
    await unmount(tester, db);
  });
}
