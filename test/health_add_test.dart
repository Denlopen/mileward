import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/widgets/bento.dart';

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

  testWidgets('with nothing fitted, the whole Add entry on Health takes taps', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(700, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);
    await tester.tap(find.byTooltip('Health'));
    await settle(tester);

    for (final (what, title) in [
      ('Front tyres', 'Add tyre'),
      ('Rear tyres', 'Add tyre'),
      ('Battery', 'Add battery'),
    ]) {
      final button = find.ancestor(
        of: find.text(what),
        matching: find.byType(InkWell),
      );
      final size = tester.getSize(button.first);
      expect(size.height, greaterThanOrEqualTo(48), reason: what);
      // Out to the card's padding, however short the words are.
      final card = tester.getRect(
        find.ancestor(of: button.first, matching: find.byType(BentoCard)).first,
      );
      expect(
        tester.getRect(button.first).right,
        closeTo(card.right - 18, 1),
        reason: what,
      );
      // The empty right end, well clear of the words.
      await tester.tapAt(
        tester.getRect(button.first).centerRight - const Offset(6, 0),
      );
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

  testWidgets('every Add on Health looks the same', (tester) async {
    tester.view.physicalSize = const Size(420, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);
    await tester.tap(find.byTooltip('Health'));
    await settle(tester);

    final adds = tester
        .renderObjectList<RenderParagraph>(find.text('Add'))
        .map((p) => p.text.style)
        .toList();
    // Front, rear, battery, insurance, road tax, warranties.
    expect(adds, hasLength(6));
    expect(adds.toSet(), hasLength(1));

    await unmount(tester, db);
  });

  testWidgets('the tab bar floats clear of the gesture handle', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    tester.view.viewPadding = const FakeViewPadding(bottom: 24);
    tester.view.padding = const FakeViewPadding(bottom: 24);
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);

    final plus = tester.getRect(
      find.descendant(
        of: find.byTooltip('Log'),
        matching: find.byType(InkWell),
      ),
    );
    expect(plus.bottom, 900 - 24 - 8);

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
