import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/data/providers.dart';
import 'package:mileward/features/fuel/fuel_form_screen.dart';
import 'package:mileward/features/fuel/fuel_screen.dart';
import 'package:mileward/features/service/service_form_screen.dart';
import 'package:mileward/widgets/bento.dart';
import 'package:mileward/widgets/grouped.dart';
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

  Future<void> openSet(WidgetTester t) async {
    await t.tap(find.widgetWithText(BentoListRow, 'Service'));
    await settle(t);
    expect(find.text('Which service?'), findsOneWidget);
  }

  Future<void> pick(WidgetTester t, String service) async {
    await t.tap(find.widgetWithText(GroupedTile, service));
    await settle(t);
    await settle(t);
  }

  home(
    'Set asks which service, and sets that one, not the last one added',
    before: (db, v) async {
      await db.insertServiceVisit(
        ServiceVisitsCompanion.insert(
          vehicleId: v,
          date: DateTime(2026, 6, 1, 12),
          odometerKm: const Value(45000),
          type: const Value('coolant'),
          cost: const Value(80),
          notes: const Value('Flushed'),
        ),
      );
      await db.insertServiceVisit(_inspection(v));
      // At odds with the coolant's reading, which isn't being changed here.
      await db.insertServiceVisit(
        ServiceVisitsCompanion.insert(
          vehicleId: v,
          date: DateTime(2026, 7),
          odometerKm: const Value(44000),
          type: const Value('battery'),
        ),
      );
    },
    (t, v) async {
      expect(find.text('No due date'), findsOneWidget);
      expect(find.text('Set another due date'), findsNothing);
      await openSet(t);
      expect(find.text('Last done 28 Nov 2026'), findsOneWidget);
      await pick(t, 'Coolant');
      expect(find.text('Next coolant'), findsOneWidget);
      expect(
        find.textContaining('Last done 1 Jun 2026 at 45,000 km.'),
        findsOneWidget,
      );
      // Only the due point: the rest of the old visit stays out of the way.
      expect(find.text('TYPE'), findsNothing);
      expect(find.text('Delete service visit'), findsNothing);

      final save = find.widgetWithText(FilledButton, 'Save due date');
      final field = find.byType(TextFormField);
      await tapVisible(t, save);
      expect(find.text('Enter a reading or pick a date'), findsOneWidget);
      await t.enterText(field, '40000');
      await tapVisible(t, save);
      expect(find.textContaining('not the gap'), findsOneWidget);
      await t.enterText(field, '85000');
      await tapVisible(t, save);
      await settle(t);

      expect(find.text('Coolant due in'), findsOneWidget);
      expect(find.text('No due date'), findsNothing);
      final db = ProviderScope.containerOf(
        t.element(find.byType(BentoListRow).first),
      ).read(databaseProvider);
      final (saved, car) = (await t.runAsync(
        () async =>
            (await db.watchServiceVisits(v).first, await db.vehicleById(v)),
      ))!;
      expect(
        [for (final s in saved) (s.type, s.nextDueKm, s.odometerKm, s.cost)],
        [
          ('inspection', null, null, null),
          ('battery', null, 44000, null),
          ('coolant', 85000, 45000, 80),
        ],
      );
      expect(saved.last.notes, 'Flushed');
      expect(car!.odometerKm, 48210);

      // The rest can follow, until each one has its own.
      final another = find.widgetWithText(BentoListRow, 'Set another due date');
      for (final (service, km) in [
        ('Battery', '90000'),
        ('Inspection', '95000'),
      ]) {
        await tapVisible(t, another);
        await settle(t);
        expect(find.text('Which service?'), findsOneWidget);
        expect(find.widgetWithText(GroupedTile, 'Coolant'), findsNothing);
        await pick(t, service);
        await t.enterText(field, km);
        await tapVisible(t, save);
        await settle(t);
        await settle(t);
      }
      expect(another, findsNothing);
    },
  );

  home(
    'Set can also start a service that was never logged',
    before: (db, v) => db.insertServiceVisit(_inspection(v)),
    (t, v) async {
      await openSet(t);
      await pick(t, 'Another service');
      expect(find.byType(ServiceFormScreen), findsOneWidget);
      expect(find.text('Add service visit'), findsWidgets);
      expect(find.text('NEXT ONE DUE'), findsOneWidget);
    },
  );

  home(
    'a due reading needs a car that has one to count from',
    before: (db, v) async {
      await db.insertServiceVisit(_inspection(v));
      await db.updateVehicle(v, const VehiclesCompanion(odometerKm: Value(0)));
    },
    (t, v) async {
      await openSet(t);
      await pick(t, 'Inspection');
      await t.enterText(find.byType(TextFormField), '85000');
      await tapVisible(t, find.widgetWithText(FilledButton, 'Save due date'));
      expect(find.textContaining('Pick a date too'), findsOneWidget);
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

  home(
    'a warranty the owner already calls one is not named twice',
    (t, v) async {
      expect(find.text('Extended warranty ends soon'), findsOneWidget);
      expect(find.text('Gearbox warranty ends soon'), findsOneWidget);
      expect(find.text('Parts warranty ends soon'), findsOneWidget);
    },
    before: (db, v) async {
      final now = DateTime.now();
      for (final what in ['Extended warranty', 'Gearbox', null]) {
        await db.insertWarranty(
          WarrantiesCompanion.insert(
            vehicleId: v,
            warrantyType: WarrantyType.parts,
            description: Value(what),
            startDate: DateTime(now.year - 1, now.month, now.day),
            expiryDate: DateTime(now.year, now.month, now.day + 5),
          ),
        );
      }
    },
  );
}
