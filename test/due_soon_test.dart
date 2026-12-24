import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mileward/data/database.dart';

import 'helpers.dart';

void main() {
  testWidgets('dashboard shows an overdue service from the last visit', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final id = await addHatch(tester, db);
    // Last service at 47,000 km; car is at 48,210 with a 1,000 km interval.
    await tester.runAsync(
      () => db.insertServiceVisit(
        ServiceVisitsCompanion.insert(
          vehicleId: id,
          date: DateTime.now().subtract(const Duration(days: 20)),
          odometerKm: const Value(47000),
        ),
      ),
    );
    await tester.runAsync(
      () => db.updateVehicle(
        id,
        const VehiclesCompanion(serviceIntervalKm: Value(1000)),
      ),
    );
    await pumpApp(tester, db);

    expect(find.text('Service overdue'), findsOneWidget);
    expect(find.text('210 km over', findRichText: true), findsOneWidget);

    await unmount(tester, db);
  });

  testWidgets('dashboard shows the placeholder with no service visits', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);

    expect(find.text('Nothing due yet'), findsOneWidget);

    await unmount(tester, db);
  });
}
