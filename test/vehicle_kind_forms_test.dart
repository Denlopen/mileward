import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/data/providers.dart';
import 'package:mileward/features/health/road_tax_form_screen.dart';
import 'package:mileward/features/service/service_form_screen.dart';

import 'helpers.dart';

void main() {
  late AppDatabase db;

  Future<int> addBike(WidgetTester tester) async {
    db = AppDatabase(NativeDatabase.memory());
    return (await tester.runAsync(
      () => db.insertVehicle(
        VehiclesCompanion.insert(
          make: 'Acme',
          model: 'Scooter',
          plate: 'XYZ 15',
          vehicleType: const Value('motorcycle'),
        ),
      ),
    ))!;
  }

  Future<void> show(WidgetTester tester, Widget screen) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(home: screen),
      ),
    );
    await settle(tester);
    await settle(tester);
  }

  bool chosen(WidgetTester tester, String label) => tester
      .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label))
      .selected;

  testWidgets('a motorcycle is offered its own kinds of service', (
    tester,
  ) async {
    final id = await addBike(tester);
    await show(tester, ServiceFormScreen(vehicleId: id));
    expect(find.text('Chain or belt'), findsOneWidget);
    expect(find.text('Spark plug'), findsOneWidget);
    expect(find.text('Transmission'), findsNothing);
    await unmount(tester, db);
  });

  testWidgets('a service type saved earlier stays on offer', (tester) async {
    final id = await addBike(tester);
    final visit = (await tester.runAsync(
      () => db
          .into(db.serviceVisits)
          .insert(
            ServiceVisitsCompanion.insert(
              vehicleId: id,
              date: DateTime(2026),
              type: const Value(ServiceVisitType.transmission),
            ),
          ),
    ))!;
    await show(tester, ServiceFormScreen(vehicleId: id, logId: visit));
    expect(chosen(tester, 'Transmission'), isTrue);
    await unmount(tester, db);
  });

  testWidgets('new road tax for a van starts as commercial', (tester) async {
    db = AppDatabase(NativeDatabase.memory());
    final id = (await tester.runAsync(
      () => db.insertVehicle(
        VehiclesCompanion.insert(
          make: 'Acme',
          model: 'Cargo',
          plate: 'ABC 15',
          vehicleType: const Value('van'),
        ),
      ),
    ))!;
    await show(tester, RoadTaxFormScreen(roadTaxId: null, vehicleId: id));
    expect(chosen(tester, 'Commercial vehicle'), isTrue);
    await unmount(tester, db);
  });

  testWidgets('new road tax for a motorcycle starts as motorcycle', (
    tester,
  ) async {
    final id = await addBike(tester);
    await show(tester, RoadTaxFormScreen(roadTaxId: null, vehicleId: id));
    expect(chosen(tester, 'Motorcycle'), isTrue);
    await unmount(tester, db);
  });
}
