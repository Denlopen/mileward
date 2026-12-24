import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/features/fuel/fuel_form_screen.dart';
import 'package:mileward/features/fuel/fuel_screen.dart';
import 'package:mileward/features/service/service_form_screen.dart';
import 'package:mileward/features/service/service_screen.dart';
import 'package:mileward/widgets/bento.dart';
import 'package:mileward/widgets/spring_card.dart';

import 'helpers.dart';

FuelLogsCompanion _fill(int vehicle) => FuelLogsCompanion.insert(
  vehicleId: vehicle,
  date: DateTime(2026, 11),
  odometerKm: 48000,
  liters: 30,
  pricePerLiter: 2.05,
  totalCost: 61.5,
);

ServiceVisitsCompanion _inspection(int vehicle) =>
    ServiceVisitsCompanion.insert(
      vehicleId: vehicle,
      date: DateTime(2026, 11, 28),
      type: const Value('inspection'),
    );

void main() {
  void home(
    String name,
    Future<void> Function(WidgetTester t, int vehicle) body, {
    Future<void> Function(AppDatabase db, int vehicle)? before,
  }) => testWidgets(name, (t) async {
    t.view.physicalSize = const Size(420, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final v = await addHatch(t, db);
    if (before != null) await t.runAsync(() => before(db, v));
    await pumpApp(t, db);
    await body(t, v);
    await unmount(t, db);
  });

  Rect fuelCard(WidgetTester t) => t.getRect(
    find
        .ancestor(
          of: find.text('Log fill-up'),
          matching: find.byType(BentoCard),
        )
        .first,
  );

  Rect openedFrom(WidgetTester t, Type page) =>
      (ModalRoute.of(t.element(find.byType(page)))! as SpringCardRoute)
          .card
          .rect;

  home('with no fill-ups only the button on the Fuel card opens the form', (
    t,
    v,
  ) async {
    final card = fuelCard(t);
    await t.tap(find.text('Fuel').first);
    await settle(t);
    expect(find.byType(FuelFormScreen), findsNothing);

    await t.tap(find.text('Log fill-up'));
    await settle(t);
    expect(openedFrom(t, FuelFormScreen), card);
  });

  home(
    'the Fuel card and its button open different pages the same way',
    before: (db, v) => db.insertFuelLog(_fill(v)),
    (t, v) async {
      final card = fuelCard(t);
      await t.tap(find.text('Log fill-up'));
      await settle(t);
      expect(openedFrom(t, FuelFormScreen), card);
      await t.binding.handlePopRoute();
      await settle(t);

      await t.tap(find.text('Fuel').first);
      await settle(t);
      expect(openedFrom(t, FuelScreen), card);
    },
  );

  home('Service with no visits opens the form', (t, v) async {
    await t.tap(find.widgetWithText(BentoListRow, 'Service'));
    await settle(t);
    expect(find.byType(ServiceFormScreen), findsOneWidget);
  });

  home(
    'Service with visits but no due date opens the history',
    before: (db, v) => db.insertServiceVisit(_inspection(v)),
    (t, v) async {
      expect(find.text('Last visit 28 Nov 2026'), findsOneWidget);
      await t.tap(find.widgetWithText(BentoListRow, 'Service'));
      await settle(t);
      expect(find.byType(ServiceFormScreen), findsNothing);
      expect(find.byType(ServiceScreen), findsOneWidget);
    },
  );

  home(
    'every page opened from a card has a title, and its action in one place',
    before: (db, v) async {
      await db.insertFuelLog(_fill(v));
      await db.insertServiceVisit(_inspection(v));
      await db.insertInsurance(
        InsuranceCompanion.insert(
          vehicleId: v,
          insuranceType: InsuranceType.comprehensive,
          startDate: DateTime(2026, 6),
          expiryDate: DateTime(2027, 5, 31),
        ),
      );
      await db.insertRoadTax(
        RoadTaxCompanion.insert(
          vehicleId: v,
          roadTaxType: RoadTaxType.privateVehicle,
          expiryDate: DateTime(2027, 5, 31),
        ),
      );
    },
    (t, v) async {
      for (final (path, title, label) in [
        ('/fuel/log', 'Fuel', 'Add fill-up'),
        ('/history/log', 'Service', 'Add service visit'),
        ('/insurance', 'Insurance', 'Renew insurance'),
        ('/road-tax', 'Road tax', 'Renew road tax'),
        ('/tyres', 'Tyres', 'Add tyres'),
      ]) {
        GoRouter.of(t.element(find.byType(Scaffold).first))
            .push('$path?vehicle=$v');
        await settle(t);
        await settle(t);
        expect(find.widgetWithText(PageAction, label), findsOneWidget);
        // The title bar holds the title and Back, nothing else.
        expect(find.widgetWithText(AppBar, title), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.byType(TextButton),
          ),
          findsNothing,
        );
        await t.binding.handlePopRoute();
        await settle(t);
      }
      // As tabs they have the round + instead.
      await t.tap(find.byTooltip('Fuel'));
      await settle(t);
      expect(find.byType(PageAction), findsNothing);
    },
  );
}
