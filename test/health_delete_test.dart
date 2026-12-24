import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';

import 'helpers.dart';

/// Each Health record: how to add one, its edit route, the button label,
/// and how many rows of its table remain.
typedef _Kind = ({
  String route,
  String button,
  Future<int> Function(AppDatabase db, int v) add,
  Future<int> Function(AppDatabase db) count,
});

final _kinds = <_Kind>[
  (
    route: 'tyre',
    button: 'Delete tyre',
    add: (db, v) => db.insertTyre(
      TyresCompanion.insert(
        vehicleId: v,
        wheelPosition: const Value(WheelPosition.frontLeft),
        brand: 'Brand A',
        fittingDate: DateTime(2025),
      ),
    ),
    count: (db) async => (await db.select(db.tyres).get()).length,
  ),
  (
    route: 'battery',
    button: 'Delete battery',
    add: (db, v) => db.insertBattery(
      BatteriesCompanion.insert(
        vehicleId: v,
        brand: 'Brand D',
        installedDate: DateTime(2025),
      ),
    ),
    count: (db) async => (await db.select(db.batteries).get()).length,
  ),
  (
    route: 'warranty',
    button: 'Delete warranty',
    add: (db, v) => db.insertWarranty(
      WarrantiesCompanion.insert(
        vehicleId: v,
        warrantyType: 'Engine',
        startDate: DateTime(2025),
        expiryDate: DateTime(2030),
      ),
    ),
    count: (db) async => (await db.select(db.warranties).get()).length,
  ),
  (
    route: 'insurance',
    button: 'Delete insurance',
    add: (db, v) => db.insertInsurance(
      InsuranceCompanion.insert(
        vehicleId: v,
        insuranceType: InsuranceType.all.first,
        startDate: DateTime(2025),
        expiryDate: DateTime(2030),
      ),
    ),
    count: (db) async => (await db.select(db.insurances).get()).length,
  ),
  (
    route: 'road-tax',
    button: 'Delete road tax',
    add: (db, v) => db.insertRoadTax(
      RoadTaxCompanion.insert(
        vehicleId: v,
        roadTaxType: RoadTaxType.all.first,
        expiryDate: DateTime(2030),
      ),
    ),
    count: (db) async => (await db.select(db.roadTaxes).get()).length,
  ),
];

void main() {
  for (final k in _kinds) {
    testWidgets('${k.button}: Keep cancels, Delete removes it', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final v = await addHatch(tester, db);
      final id = (await tester.runAsync(() => k.add(db, v)))!;
      await pumpApp(tester, db);
      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .push('/${k.route}/$id/edit?vehicle=$v');
      await settle(tester);
      await settle(tester);

      await tapVisible(tester, find.text(k.button));
      await tapVisible(tester, find.text('Keep'));
      expect(find.text(k.button), findsOneWidget);
      expect((await tester.runAsync(() => k.count(db)))!, 1);

      await tapVisible(tester, find.text(k.button));
      await tapVisible(tester, find.widgetWithText(FilledButton, 'Delete'));
      expect((await tester.runAsync(() => k.count(db)))!, 0);
      expect(find.text(k.button), findsNothing);

      await unmount(tester, db);
    });
  }
}
