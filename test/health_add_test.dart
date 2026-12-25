import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';

import 'helpers.dart';

void main() {
  testWidgets('Health has one Add button whose sheet opens every form', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);
    await tester.tap(find.byIcon(Icons.favorite_outline_rounded));
    await settle(tester);

    expect(find.byTooltip('Log'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);

    // Each entry opens its own form (battery had no route before).
    for (final (entry, title) in [
      ('Tyre', 'Add tyre'),
      ('Battery', 'Add battery'),
      ('Warranty', 'Add warranty'),
      ('Insurance', 'Add insurance'),
      ('Road tax', 'Add road tax'),
    ]) {
      await openHealthAdd(tester, entry);
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text(title)),
        findsOneWidget,
        reason: entry,
      );
      await tester.pageBack();
      await settle(tester);
    }

    await unmount(tester, db);
  });

  testWidgets('with nothing fitted, Health has full-size Add buttons', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);
    await tester.tap(find.byTooltip('Health'));
    await settle(tester);

    for (final (what, title) in [
      ('front tyres', 'Add tyre'),
      ('rear tyres', 'Add tyre'),
      ('battery', 'Add battery'),
    ]) {
      final button = find.ancestor(
        of: find.bySemanticsLabel('Add $what'),
        matching: find.byWidgetPredicate((w) => w is FilledButton),
      );
      final size = tester.getSize(button.first);
      expect(size.height, greaterThanOrEqualTo(48), reason: what);
      expect(size.width, greaterThan(130), reason: what);
      await tester.tap(button.first);
      await settle(tester);
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text(title)),
        findsOneWidget,
        reason: what,
      );
      await tester.pageBack();
      await settle(tester);
    }

    await unmount(tester, db);
  });

  testWidgets('warranties are listed on Health and open for editing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final v = await addHatch(tester, db);
    await tester.runAsync(
      () => db.insertWarranty(
        WarrantiesCompanion.insert(
          vehicleId: v,
          warrantyType: WarrantyType.parts,
          provider: const Value('Acme'),
          description: const Value('Gearbox'),
          startDate: DateTime(2025, 1, 1),
          expiryDate: DateTime(2099, 1, 1),
        ),
      ),
    );
    await pumpApp(tester, db);
    await tester.tap(find.byIcon(Icons.favorite_outline_rounded));
    await settle(tester);

    expect(find.text('COVER'), findsOneWidget);
    expect(find.text('Gearbox'), findsOneWidget);
    expect(find.text('Parts · Acme'), findsOneWidget);
    expect(find.text('1 Jan 2099'), findsOneWidget);

    await tester.tap(find.text('Parts · Acme'));
    await settle(tester);
    expect(find.text('Edit warranty'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);

    // Adding one with the form's defaults saves and lists it.
    await openHealthAdd(tester, 'Warranty');
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Add warranty'));
    final rows = (await tester.runAsync(() => db.select(db.warranties).get()))!;
    expect(rows, hasLength(2));
    expect(rows.last.warrantyType, WarrantyType.manufacturer);
    expect(find.text('Manufacturer warranty'), findsOneWidget);

    await unmount(tester, db);
  });
}
