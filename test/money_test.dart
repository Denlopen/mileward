import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';

import 'helpers.dart';

void main() {
  testWidgets('History and Fuel show amounts in the shared format', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final v = await addHatch(tester, db);
    await tester.runAsync(() async {
      await db.insertServiceVisit(
        ServiceVisitsCompanion.insert(
          vehicleId: v,
          date: DateTime(2026, 3, 1),
          cost: const Value(1200),
          discount: const Value(50),
        ),
      );
      await db.insertFuelLog(
        FuelLogsCompanion.insert(
          vehicleId: v,
          date: DateTime(2026, 3, 2),
          odometerKm: 48300,
          liters: 600,
          pricePerLiter: 2.05,
          totalCost: 1230,
        ),
      );
    });
    await pumpApp(tester, db);

    await tester.tap(find.byTooltip('History'));
    await settle(tester);
    expect(find.text('RM 1,200.00'), findsWidgets);
    expect(find.text('RM 50.00 off'), findsOneWidget);
    expect(
      find.text('RM 1,150.00', findRichText: true),
      findsOneWidget,
      reason: 'paid, net',
    );

    await tester.tap(find.byIcon(Icons.local_gas_station_outlined));
    await settle(tester);
    expect(find.text('RM 1,230.00'), findsWidgets);

    await unmount(tester, db);
  });
}
