import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/data/providers.dart';
import 'package:mileward/main.dart';

/// Pumps the app on top of [db]. Drift does its work outside the test's
/// fake-async clock, so give it real time, then pump frames.
/// (pumpAndSettle would wait on the loading spinner forever.)
Future<void> pumpApp(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const MilewardApp(),
    ),
  );
  await settle(tester);
}

Future<void> settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pump();
  // Long enough for Android's page-open (zoom) transition to finish;
  // pages ignore taps while it runs.
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 600));
}

/// Unmount the app and close the DB *inside* the test body, so drift's
/// stream-cleanup timer fires before the pending-timer check runs.
Future<void> unmount(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(Duration.zero);
  await tester.runAsync(db.close);
}

/// Scrolls [finder] into view (tests run at 800x600), then taps it.
/// Lazy lists don't build off-screen children, so scroll the form until
/// the target exists first.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find
          .descendant(of: find.byType(Form), matching: find.byType(Scrollable))
          .first,
    );
  }
  // A focused text field animates the scroll to keep its caret visible,
  // which races ensureVisible. Close the keyboard first, as a user would.
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump(const Duration(milliseconds: 300));
  // Centre the target: flush against the viewport edge, any small relayout
  // (an error line appearing) pushes it out from under the tap.
  await tester.runAsync(
    () => Scrollable.ensureVisible(tester.element(finder), alignment: 0.5),
  );
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(finder);
  await settle(tester);
}

/// On the Health tab: the Add button, then [what] in its sheet.
Future<void> openHealthAdd(WidgetTester tester, String what) async {
  await tester.tap(find.byTooltip('Log'));
  await settle(tester);
  await tester.tap(
    find.descendant(of: find.byType(BottomSheet), matching: find.text(what)),
  );
  await settle(tester);
}

Future<int> addHatch(WidgetTester tester, AppDatabase db) async {
  return (await tester.runAsync(
    () => db
        .into(db.vehicles)
        .insert(
          VehiclesCompanion.insert(
            make: 'Acme',
            model: 'Hatch',
            plate: 'ABC 1234',
            year: const Value(2021),
            odometerKm: const Value(48210),
            paintName: const Value('Ocean Blue'),
            paintArgb: const Value(0xFF2F5F8F),
          ),
        ),
  ))!;
}

Future<List<Vehicle>> allVehicles(WidgetTester tester, AppDatabase db) async =>
    (await tester.runAsync(() => db.select(db.vehicles).get()))!;

/// Opens the car menu from the Home title ([title] is the shown name).
Future<void> openCarMenu(WidgetTester tester, String title) async {
  await tester.tap(find.text(title));
  await settle(tester);
}

/// Home title → Edit details.
Future<void> openCarEdit(WidgetTester tester, String title) async {
  await openCarMenu(tester, title);
  await tester.tap(find.text('Edit details'));
  await settle(tester);
}

/// Home title → pick another car by its full name.
Future<void> switchCar(WidgetTester tester, String title, String to) async {
  await openCarMenu(tester, title);
  await tester.tap(find.text(to));
  await settle(tester);
}
