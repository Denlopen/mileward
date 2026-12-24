import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';

import 'helpers.dart';

Future<List<RoadTax>> _roadTaxes(WidgetTester tester, AppDatabase db) async =>
    (await tester.runAsync(() => db.select(db.roadTaxes).get()))!;

void main() {
  testWidgets('add and edit a road tax from the Health tab', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final vehicleId = await db.insertVehicle(
      VehiclesCompanion.insert(
        make: 'Acme',
        model: 'Hatch',
        plate: 'ABC 1234',
        odometerKm: const Value(48210),
      ),
    );
    await pumpApp(tester, db);

    // Open the Health tab.
    await tester.tap(find.byIcon(Icons.favorite_outline_rounded));
    await tester.pumpAndSettle();

    // --- Add ---
    await openHealthAdd(tester, 'Road tax');
    expect(find.widgetWithText(AppBar, 'Add road tax'), findsOneWidget);

    // Select road tax type via segmented button (privateVehicle).
    await tester.tap(find.text('Private vehicle'));
    await tester.pumpAndSettle();
    await settle(tester);

    // Tap save (scrolled into view: the form is taller than the test view).
    await tapVisible(tester, find.byKey(const Key('road-tax-save')));

    // Verify the road tax is in the database.
    final rows = await _roadTaxes(tester, db);
    expect(rows, hasLength(1));
    expect(rows.single.vehicleId, vehicleId);
    expect(rows.single.roadTaxType, RoadTaxType.privateVehicle);

    // Back on Health, the new record is listed.
    final tile = find.textContaining('Private vehicle');
    await tester.scrollUntilVisible(tile, 200);
    expect(tile, findsOneWidget);
    expect(find.text('No road tax tracked yet'), findsNothing);
    expect(find.text('Expired'), findsNothing);

    await unmount(tester, db);
  });

  testWidgets('editing a road tax persists changes', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final vehicleId = await db.insertVehicle(
      VehiclesCompanion.insert(
        make: 'Acme',
        model: 'Hatch',
        plate: 'ABC 1234',
        odometerKm: const Value(48210),
      ),
    );
    final roadTaxId = await db.insertRoadTax(
      RoadTaxCompanion.insert(
        vehicleId: vehicleId,
        roadTaxType: RoadTaxType.privateVehicle,
        // Already expired: editing a past road tax must still save.
        expiryDate: DateTime(2025, 5, 31),
        receiptNumber: const Value('RT-OLD'),
      ),
    );

    await pumpApp(tester, db);
    await tester.tap(find.byIcon(Icons.favorite_outline_rounded));
    await tester.pumpAndSettle();
    await settle(tester);

    // Give stream providers time to resolve.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();

    // Tap the (expired, so red) road tax tile to edit.
    final tile = find.text('Road tax');
    await tester.scrollUntilVisible(tile, 200);
    expect(find.text('Expired'), findsOneWidget);
    await tester.tap(tile);
    await settle(tester);
    // The card opens the detail page; Edit opens the form.
    await tester.tap(find.widgetWithText(TextButton, 'Edit'));
    await settle(tester);
    expect(find.text('Edit road tax'), findsOneWidget);

    // Update the receipt number.
    await tester.enterText(
      find.byKey(const Key('road-tax-receipt')),
      'RT-UPDATED',
    );
    await tester.enterText(find.byKey(const Key('road-tax-amount')), '90.00');
    await tapVisible(tester, find.byKey(const Key('road-tax-save')));

    // Verify the update persisted.
    final updated = await db.roadTaxById(roadTaxId);
    expect(updated, isNotNull);
    expect(updated!.receiptNumber, 'RT-UPDATED');
    expect(updated.amount, 90.0);

    await unmount(tester, db);
  });
}
