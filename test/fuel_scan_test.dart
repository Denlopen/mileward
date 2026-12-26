import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/features/more/units.dart';
import 'package:mileward/design/units.dart';
import 'package:mileward/data/providers.dart';
import 'package:mileward/features/fuel/fuel_form_screen.dart';
import 'package:mileward/features/fuel/receipt_scanner.dart';
import 'package:mileward/main.dart';

import 'package:mileward/widgets/form_group.dart';

import 'helpers.dart';

/// Returns canned receipt text instead of opening the camera.
class FakeScanner implements ReceiptScanner {
  FakeScanner(this.text);
  final String? text;
  bool? usedCamera;

  @override
  Future<String?> scan({
    required bool camera,
    required bool Function(String text) enough,
  }) async {
    usedCamera = camera;
    return text;
  }
}

const _receipt = '''
PETRONAS
Date: 03/12/2026   Time: 14:22
Volume (L)        24.39
Price (RM/L)       2.05
TOTAL RM          50.00
''';

Future<void> pumpWithScanner(
  WidgetTester tester,
  AppDatabase db,
  ReceiptScanner scanner,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        receiptScannerProvider.overrideWithValue(scanner),
      ],
      child: const MilewardApp(),
    ),
  );
  await settle(tester);
}

Future<void> openNewFillUp(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.local_gas_station_outlined));
  await settle(tester);
  await openHealthAdd(tester, 'Fill-up');
}

Future<void> scanFromPhotos(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('fuel-scan-receipt')));
  await settle(tester);
  await tester.tap(find.text('Choose from photos'));
  await settle(tester);
}

/// The date a [DateField] labelled [label] currently shows.
DateTime? dateShown(WidgetTester tester, String label) => tester
    .widget<DateField>(
      find.byWidgetPredicate((w) => w is DateField && w.label == label),
    )
    .value;

String fieldText(WidgetTester tester, String label) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.widgetWithText(TextFormField, label),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

/// Home stays mounted behind the form and holds the same snackbar, so look
/// on the form itself.
Finder onForm(String text) =>
    find.descendant(of: find.byType(FuelFormScreen), matching: find.text(text));

void main() {
  for (final scale in [1.0, 1.5]) {
    testWidgets('the odometer camera is level with the unit, text x$scale', (
      tester,
    ) async {
      final db = AppDatabase(NativeDatabase.memory());
      await addHatch(tester, db);
      await pumpWithScanner(tester, db, FakeScanner(null));
      await openNewFillUp(tester);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final field = find.widgetWithText(TextFormField, 'Odometer');
      final camera = find.descendant(
        of: field,
        matching: find.byIcon(Icons.photo_camera_outlined),
      );
      await settle(tester);
      // Empty: level with the label, which is in the number's place.
      expect(
        tester.getCenter(camera).dy,
        closeTo(
          tester
              .getCenter(
                find.descendant(of: field, matching: find.text('Odometer')),
              )
              .dy,
          1.5,
        ),
      );
      await tester.enterText(field, '48650');
      await settle(tester);

      // The tinted circle, not just the glyph in it.
      final button = tester.getRect(
        find.descendant(
          of: find.byKey(const Key('scan-odometer')),
          matching: find.byType(Material),
        ),
      );
      final unit = tester.getRect(
        find.descendant(of: field, matching: find.text('km')),
      );
      expect(button.center.dy, closeTo(unit.center.dy, 1.5));
      expect(button.right, closeTo(tester.getRect(field).right, 0.5));
      expect(button.left - unit.right, greaterThan(8));

      // A tap just off the circle opens it too.
      await tester.tapAt(button.centerLeft - const Offset(6, 0));
      await settle(tester);
      expect(find.text('Choose from photos'), findsOneWidget);
      await unmount(tester, db);
    });
  }

  testWidgets('a new fill-up and a new service visit start on today', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpWithScanner(tester, db, FakeScanner(_receipt));
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    await openNewFillUp(tester);
    expect(dateShown(tester, 'Date'), today);
    await tester.pageBack();
    await settle(tester);

    await openHealthAdd(tester, 'Service or repair');
    await settle(tester);
    expect(dateShown(tester, 'Date'), today);

    await unmount(tester, db);
  });

  testWidgets('a scanned receipt fills the fill-up form, then saves', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final v = await addHatch(tester, db);
    final scanner = FakeScanner(_receipt);
    await pumpWithScanner(tester, db, scanner);
    await openNewFillUp(tester);
    await scanFromPhotos(tester);

    expect(scanner.usedCamera, isFalse);
    expect(dateShown(tester, 'Date'), DateTime(2026, 12, 3));
    expect(fieldText(tester, 'Litres'), '24.39');
    expect(fieldText(tester, 'Price per litre'), '2.05');
    expect(fieldText(tester, 'Station (optional)'), 'Petronas');
    expect(fieldText(tester, 'Total paid'), '50.00');
    expect(
      onForm(
        'Filled date, litres, price and station from the receipt. Check '
        'them, then add the odometer reading.',
      ),
      findsOneWidget,
    );

    // Nothing is saved until the user finishes and taps save.
    expect(
      (await tester.runAsync(() => db.select(db.fuelLogs).get()))!,
      isEmpty,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Odometer'),
      '48500',
    );
    // The snackbar sits over the button in the small test view; a user
    // would wait for it to fade.
    tester
        .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger).last)
        .removeCurrentSnackBar();
    await tester.pump();
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Add fill-up'));

    final rows = (await tester.runAsync(() => db.select(db.fuelLogs).get()))!;
    expect(rows, hasLength(1));
    expect(rows.single.vehicleId, v);
    expect(rows.single.liters, 24.39);
    expect(rows.single.pricePerLiter, 2.05);
    expect(rows.single.date, DateTime(2026, 12, 3));
    expect(rows.single.station, 'Petronas');

    await unmount(tester, db);
  });

  testWidgets('a scanned total is kept as printed', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    // 15.080 x 1.99 is 30.01, but the receipt says 30.00.
    await pumpWithScanner(
      tester,
      db,
      FakeScanner('15.080 L @ 1.99\nTOTAL RM 30.00'),
    );
    await openNewFillUp(tester);
    await scanFromPhotos(tester);
    expect(fieldText(tester, 'Litres'), '15.08');
    expect(fieldText(tester, 'Total paid'), '30.00');
    await unmount(tester, db);
  });

  testWidgets('a receipt in gallons fits either choice of units', (
    tester,
  ) async {
    const receipt = 'GALLONS 10.000\nPRICE/GAL 3.199\nTOTAL 31.99';
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpWithScanner(tester, db, FakeScanner(receipt));
    await openNewFillUp(tester);
    await scanFromPhotos(tester);
    expect(fieldText(tester, 'Litres'), '37.854');
    expect(fieldText(tester, 'Price per litre'), '0.845');
    expect(fieldText(tester, 'Total paid'), '31.99');

    await tester.binding.handlePopRoute();
    await settle(tester);
    ProviderScope.containerOf(tester.element(find.byType(Scaffold).first))
        .read(unitsChoiceProvider.notifier)
        .choose(Units.us);
    await settle(tester);
    await openNewFillUp(tester);
    await scanFromPhotos(tester);
    expect(fieldText(tester, 'Gallons'), '10.00');
    expect(fieldText(tester, 'Price per gallon'), '3.199');
    expect(fieldText(tester, 'Total paid'), '31.99');
    expect(find.textContaining('gallons, price'), findsWidgets);
    await unmount(tester, db);
  });

  testWidgets('an unreadable photo says so and fills nothing', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpWithScanner(tester, db, FakeScanner('a cat photo'));
    await openNewFillUp(tester);
    final dateBefore = dateShown(tester, 'Date');
    await scanFromPhotos(tester);

    expect(onForm("Couldn't find fuel details in that photo."), findsOneWidget);
    expect(dateShown(tester, 'Date'), dateBefore);
    expect(fieldText(tester, 'Litres'), isEmpty);

    await unmount(tester, db);
  });

  testWidgets('cancelling the photo changes nothing', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpWithScanner(tester, db, FakeScanner(null));
    await openNewFillUp(tester);
    await scanFromPhotos(tester);

    expect(find.byType(SnackBar), findsNothing);
    expect(fieldText(tester, 'Litres'), isEmpty);

    await unmount(tester, db);
  });
}
