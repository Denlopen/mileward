import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/features/health/tyres_screen.dart';
import 'package:mileward/widgets/bento.dart';
import 'package:mileward/widgets/card_expand.dart';
import 'package:mileward/widgets/spring_card.dart';

import 'helpers.dart';

Tyre _t(DateTime fitted) => Tyre(
  id: 1,
  vehicleId: 1,
  wheelPosition: WheelPosition.frontLeft,
  brand: 'A',
  fittingDate: fitted,
  createdAt: fitted,
);

void main() {
  final now = DateTime(2026, 12, 4);

  test('age figure reads New, months, then years', () {
    expect(tyreAgeFigure(DateTime(2026, 11, 20), now).value, 'New');
    expect(tyreAgeFigure(DateTime(2026, 5, 1), now), (
      value: '7',
      unit: 'mo, oldest',
    ));
    expect(tyreAgeFigure(DateTime(2023, 9, 1), now).value, '3.3');
  });

  test('verdict counts tyres to replace before tyres to check', () {
    expect(tyreVerdict(const [], now), 'No tyres tracked yet');
    expect(tyreVerdict([_t(DateTime(2025))], now), 'All fine');
    expect(tyreVerdict([_t(DateTime(2022))], now), '1 to check soon');
    expect(
      tyreVerdict([_t(DateTime(2022)), _t(DateTime(2019))], now),
      '1 to replace',
    );
  });

  test('a pair of two different tyres says which one needs something', () {
    Tyre t(String brand, int year, [String? model]) => Tyre(
      id: 1,
      vehicleId: 1,
      brand: brand,
      model: model,
      fittingDate: DateTime(year),
      createdAt: DateTime(year),
    );
    String note(Tyre left, Tyre right) => pairNote(left, right, now);

    expect(note(t('A', 2025, 'X'), t('A', 2024, 'X')), 'A X');
    expect(note(t('A', 2025, 'X'), t('A', 2024, 'Y')), 'A, mixed models');
    expect(note(t('A', 2025), t('B', 2024)), 'A, B');
    expect(note(t('A', 2025), t('B', 2022)), 'Check right soon · B');
    expect(note(t('A', 2019), t('B', 2025)), 'Replace left · A');
    expect(note(t('A', 2022), t('B', 2019)), 'Replace right, check left');
    expect(note(t('A', 2019), t('A', 2019)), 'Replace · A');
  });

  testWidgets('the car on the card stays on the car of the page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);
    await tester.tap(find.bySemanticsLabel(RegExp('^Tyres:')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));

    final picture = find.byType(RawImage);
    final onPage = find.descendant(
      of: find.byType(TyresScreen),
      matching: find.byType(SharedPart),
    );
    void together() {
      final route = ModalRoute.of(tester.element(find.byType(TyresScreen)));
      final card = (route! as SpringCardRoute).card;
      // As it lands the picture is there twice, in the same place.
      final face = tester.getRect(picture.first);
      final zoom = face.width / card.rect.width;
      final onCard =
          face.topLeft + card.part!.topLeft * zoom & card.part!.size * zoom;
      final car = tester.getRect(onPage);
      expect(car.left, closeTo(onCard.left, 0.5));
      expect(car.top, closeTo(onCard.top, 0.5));
      expect(car.width, closeTo(onCard.width, 0.5));
    }

    var seen = 0;
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (picture.evaluate().isEmpty) continue;
      together();
      seen++;
    }
    expect(seen, greaterThan(1));
    await settle(tester);

    await tester.pageBack();
    await tester.pump();
    seen = 0;
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (picture.evaluate().isEmpty || onPage.evaluate().isEmpty) continue;
      together();
      seen++;
    }
    expect(seen, greaterThan(1));
    await settle(tester);

    await unmount(tester, db);
  });

  testWidgets('a motorcycle has a front and a rear tyre', (tester) async {
    tester.view.physicalSize = const Size(420, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final id = (await tester.runAsync(
      () => db.insertVehicle(
        VehiclesCompanion.insert(
          make: 'Acme',
          model: 'Scooter',
          plate: 'XYZ 15',
          vehicleType: const Value('motorcycle'),
        ),
      ),
    ))!;
    await tester.runAsync(
      () => db.insertTyre(
        TyresCompanion.insert(
          vehicleId: id,
          wheelPosition: const Value(WheelPosition.front),
          brand: 'Brand A',
          fittingDate: DateTime(2020),
        ),
      ),
    );
    await pumpApp(tester, db);
    await tester.tap(find.bySemanticsLabel(RegExp('^Tyres:')));
    await settle(tester);

    Finder onPage(String text) => find.descendant(
      of: find.byType(TyresScreen),
      matching: find.text(text),
    );
    expect(onPage('1 of 2 tracked'), findsOneWidget);
    expect(onPage('Front tyre'), findsOneWidget);
    expect(onPage('Front left'), findsNothing);

    // The empty wheel opens the form on that wheel.
    await tester.tap(onPage('Rear tyre'));
    await settle(tester);
    await settle(tester);
    expect(find.text('All four'), findsNothing);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Brand'),
      'Brand C',
    );
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Add tyre'));
    final tyres = (await tester.runAsync(() => db.select(db.tyres).get()))!;
    expect(tyres.last.brand, 'Brand C');
    expect(tyres.last.wheelPosition, WheelPosition.rear);
    expect(onPage('2 of 2 tracked'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('the Home tyre card opens the Tyres page with every wheel', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final v = await addHatch(tester, db);
    await tester.runAsync(() async {
      await db.insertTyre(
        TyresCompanion.insert(
          vehicleId: v,
          wheelPosition: const Value(WheelPosition.frontLeft),
          brand: 'Brand A',
          model: const Value('Model 4'),
          fittingDate: DateTime(2020, 1, 1),
        ),
      );
      await db.insertTyre(
        TyresCompanion.insert(
          vehicleId: v,
          wheelPosition: const Value(WheelPosition.frontLeft),
          brand: 'Yokohama',
          fittingDate: DateTime(2016, 1, 1),
          replacementDate: Value(DateTime(2020, 1, 1)),
        ),
      );
    });
    await pumpApp(tester, db);

    await tester.tap(find.bySemanticsLabel(RegExp('^Tyres:')));
    await settle(tester);

    expect(find.byType(TyresScreen), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(TyresScreen),
        matching: find.text('1 of 4 tracked'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(TyresScreen),
        matching: find.text('1 to replace'),
      ),
      findsOneWidget,
    );
    for (final w in ['Front left', 'Front right', 'Rear left', 'Rear right']) {
      expect(
        find.descendant(of: find.byType(TyresScreen), matching: find.text(w)),
        findsOneWidget,
      );
    }
    expect(
      find.descendant(
        of: find.byType(TyresScreen),
        matching: find.text('Not tracked'),
      ),
      findsNWidgets(3),
    );
    expect(
      find.descendant(
        of: find.byType(TyresScreen),
        matching: find.text('PAST TYRES'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(TyresScreen),
        matching: find.text('Yokohama'),
      ),
      findsOneWidget,
    );

    // The page's button, and Add on each empty wheel for that wheel alone.
    expect(find.text('Add tyres'), findsOneWidget);
    await tester.tap(
      find
          .descendant(
            of: find.byType(TyresScreen),
            matching: find.widgetWithText(BentoListRow, 'Add'),
          )
          .first,
    );
    await settle(tester);
    // The form opens on top of the Tyres page.
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Add tyre')),
      findsOneWidget,
    );

    await unmount(tester, db);
  });
}
