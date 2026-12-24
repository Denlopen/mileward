import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/features/health/tyres_screen.dart';

import 'helpers.dart';

Future<List<Tyre>> _tyres(WidgetTester tester, AppDatabase db) async =>
    (await tester.runAsync(() => db.select(db.tyres).get()))!;

void main() {
  testWidgets('Health tab shows after adding a vehicle', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);

    await settle(tester);
    expect(find.byTooltip('Health'), findsOneWidget);

    await unmount(tester, db);
  });

  testWidgets('a new tyre saves with today as its fitting date', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);

    await openHealthAdd(tester, 'Tyre');
    await settle(tester); // the form loads the car's tyres first
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Brand'),
      'Brand A',
    );
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Add tyre'));

    final rows = await _tyres(tester, db);
    expect(rows, hasLength(1));
    final now = DateTime.now();
    expect(rows.single.fittingDate, DateTime(now.year, now.month, now.day));

    await unmount(tester, db);
  });

  testWidgets('editing a tyre updates it instead of adding another', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final v = await addHatch(tester, db);
    final id = (await tester.runAsync(
      () => db.insertTyre(
        TyresCompanion.insert(
          vehicleId: v,
          wheelPosition: const Value(WheelPosition.frontLeft),
          brand: 'Brand A',
          fittingDate: DateTime(2025, 6, 1),
        ),
      ),
    ))!;
    await pumpApp(tester, db);
    await tester.tap(find.byTooltip('Health'));
    await settle(tester);
    // Health's tyre entry opens the Tyres page; a wheel there edits it.
    await tester.tap(find.text('Front left'));
    await settle(tester);
    expect(find.byType(TyresScreen), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(TyresScreen),
        matching: find.text('Front left'),
      ),
    );
    await settle(tester);
    // The form also reads the car's other tyres before it shows.
    await settle(tester);
    expect(find.text('Edit tyre'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Brand'),
      'Brand B',
    );
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Save changes'));

    final rows = await _tyres(tester, db);
    expect(rows, hasLength(1));
    expect(rows.single.id, id);
    expect(rows.single.brand, 'Brand B');
    expect(rows.single.fittingDate, DateTime(2025, 6, 1));

    await unmount(tester, db);
  });

  testWidgets('one form fits a pair, copying the tyre already on the car', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final v = await addHatch(tester, db);
    final oldId = (await tester.runAsync(
      () => db.insertTyre(
        TyresCompanion.insert(
          vehicleId: v,
          wheelPosition: const Value(WheelPosition.frontLeft),
          brand: 'Brand A',
          model: const Value('Model 4'),
          size: const Value('185/55R15'),
          fittingDate: DateTime(2021, 1, 1),
        ),
      ),
    ))!;
    await pumpApp(tester, db);
    await openHealthAdd(tester, 'Tyre');
    await settle(tester);

    // Front left has a tyre, so front right is picked first.
    await tester.tap(find.text('Front pair'));
    await settle(tester);
    expect(find.textContaining('Replaces the tyre on Front L'), findsOneWidget);
    await tester.tap(find.text('Brand A Model 4'));
    await settle(tester);
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Add 2 tyres'));

    final rows = await _tyres(tester, db);
    expect(rows, hasLength(3));
    final old = rows.singleWhere((t) => t.id == oldId);
    final now = DateTime.now();
    expect(old.replacementDate, DateTime(now.year, now.month, now.day));
    final fresh = rows.where((t) => t.id != oldId).toList();
    expect(
      fresh.map((t) => t.wheelPosition),
      unorderedEquals([WheelPosition.frontLeft, WheelPosition.frontRight]),
    );
    for (final t in fresh) {
      expect(t.brand, 'Brand A');
      expect(t.model, 'Model 4');
      expect(t.size, '185/55R15');
      expect(t.replacementDate, isNull);
    }

    await unmount(tester, db);
  });
}
