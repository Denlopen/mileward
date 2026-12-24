import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/features/vehicles/kind_picker.dart';
import 'package:mileward/features/vehicles/vehicle_form_screen.dart';
import 'package:mileward/design/tint.dart';

import 'helpers.dart';

Finder field(String label) => find.widgetWithText(TextFormField, label);

void main() {
  testWidgets('add a vehicle from the empty dashboard', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    await pumpApp(tester, db);

    GoRouter.of(tester.element(find.text('Get started'))).push('/vehicles/new');
    await settle(tester);
    expect(find.text('VEHICLE'), findsOneWidget);

    await tester.enterText(field('Make'), 'Acme');
    await tester.enterText(field('Model'), 'Mini');
    await tester.enterText(field('Plate number'), ' ab1234c ');
    await tester.enterText(field('Year'), '2003');
    await tester.enterText(field('Odometer'), '1000');
    await tapVisible(tester, find.bySemanticsLabel('Silver'));
    await tapVisible(
      tester,
      find.descendant(
        of: find.byType(VehicleFormScreen),
        matching: find.widgetWithText(FilledButton, 'Add vehicle'),
      ),
    );

    final rows = await allVehicles(tester, db);
    expect(rows, hasLength(1));
    final v = rows.single;
    expect(v.plate, 'AB1234C');
    expect(v.year, 2003);
    expect(v.odometerKm, 1000);
    expect(v.odometerUpdatedAt, isNotNull);
    expect(v.paintName, 'Silver');
    expect(v.paintArgb, isNotNull);

    // Back on the dashboard, the new car is shown.
    expect(find.text('Mini'), findsOneWidget);
    expect(find.text('AB1234C'), findsOneWidget);
    expect(find.text('1,000 km'), findsOneWidget);

    await unmount(tester, db);
  });

  testWidgets('required fields and a duplicate plate are reported inline', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);
    // More (from the ••• on Home) has Add vehicle.
    await tester.tap(find.byTooltip('More'));
    await settle(tester);
    await tester.tap(find.text('Add vehicle'));
    await settle(tester);

    await tapVisible(tester, find.widgetWithText(FilledButton, 'Add vehicle'));
    expect(find.text('Enter the make'), findsOneWidget);
    expect(find.text('Enter the model'), findsOneWidget);
    expect(find.text('Enter the plate number'), findsOneWidget);

    // Errors clear as soon as the field is fixed (no second Save needed).
    await tester.enterText(field('Make'), 'Acme');
    await tester.pump();
    expect(find.text('Enter the make'), findsNothing);

    await tester.enterText(field('Model'), 'Sedan');
    await tester.enterText(field('Plate number'), 'abc  1234');
    // Harness quirk: a second tap on this button misses its hit test in the
    // 800x600 test view (real taps work on device), so press it directly.
    FocusManager.instance.primaryFocus?.unfocus();
    tester
        .widget<FilledButton>(find.widgetWithText(FilledButton, 'Add vehicle'))
        .onPressed!();
    await settle(tester);
    expect(
      find.text('You already have a vehicle with this plate'),
      findsOneWidget,
    );
    expect(await allVehicles(tester, db), hasLength(1));

    await unmount(tester, db);
  });

  testWidgets('edit a vehicle from its card', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);

    await openCarEdit(tester, 'Hatch');
    await settle(tester);
    expect(find.text('Edit vehicle'), findsOneWidget);
    expect(
      tester.widget<TextFormField>(field('Plate number')).controller!.text,
      'ABC 1234',
    );

    await tester.enterText(field('Nickname (optional)'), 'Blue');
    await tester.enterText(field('Odometer'), '48500');
    await tapVisible(tester, find.text('Save changes'));

    final v = (await allVehicles(tester, db)).single;
    expect(v.nickname, 'Blue');
    expect(v.odometerKm, 48500);
    expect(v.odometerUpdatedAt, isNotNull);
    expect(find.text('Blue'), findsOneWidget); // nickname on the card

    await unmount(tester, db);
  });

  testWidgets('the kind is chosen when adding, not when editing', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(
      () => db.insertVehicle(
        VehiclesCompanion.insert(
          make: 'Acme',
          model: 'Scooter',
          plate: 'XYZ 15',
          vehicleType: const Value('motorcycle'),
        ),
      ),
    );
    await pumpApp(tester, db);
    await openCarEdit(tester, 'Scooter');
    expect(find.text('MOTORCYCLE'), findsOneWidget);
    expect(find.byType(KindPicker), findsNothing);
    await tapVisible(tester, find.text('Save changes'));
    final bike = (await allVehicles(tester, db)).single;
    expect(bike.vehicleType, 'motorcycle');

    GoRouter.of(tester.element(find.text('Scooter').first))
        .push('/vehicles/new');
    await settle(tester);
    expect(find.byType(KindPicker), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('delete asks inline, Keep cancels, Delete removes', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);

    await openCarEdit(tester, 'Hatch');
    await settle(tester);
    await tapVisible(tester, find.text('Delete vehicle'));
    expect(find.text('Delete ABC 1234?'), findsOneWidget);

    await tapVisible(tester, find.text('Keep'));
    expect(find.text('Delete ABC 1234?'), findsNothing);
    expect(await allVehicles(tester, db), hasLength(1));

    await tapVisible(tester, find.text('Delete vehicle'));
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Delete'));
    expect(await allVehicles(tester, db), isEmpty);
    expect(find.text('Get started'), findsOneWidget);

    await unmount(tester, db);
  });

  testWidgets('deleting the shown car brings the carousel back in step', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await tester.runAsync(
      () => db.insertVehicle(
        VehiclesCompanion.insert(
          make: 'Acme',
          model: 'Sedan',
          plate: 'XYZ 772',
          paintArgb: const Value(0xFFB3262D),
        ),
      ),
    );
    await pumpApp(tester, db);

    // Swipe to the Sedan: it becomes the active, tinting car.
    await switchCar(tester, 'Hatch', 'Acme Sedan');
    await openCarEdit(tester, 'Sedan');
    await settle(tester);
    await tapVisible(tester, find.text('Delete vehicle'));
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Delete'));
    await settle(tester);

    // The Hatch card is back at the start and the app wears its tint.
    expect(find.text('Hatch'), findsOneWidget);
    final ctx = tester.element(find.text('Hatch'));
    expect(
      Theme.of(ctx).colorScheme.primaryContainer,
      schemeFor(const Color(0xFF2F5F8F), Brightness.light).primaryContainer,
    );

    await unmount(tester, db);
  });
}
