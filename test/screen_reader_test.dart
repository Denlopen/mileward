import 'dart:ui' show SemanticsAction, Tristate;

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';

import 'helpers.dart';

/// Buttons a screen reader announces but can't press.
List<String> deadButtons() => [
  for (final SemanticsNode node in find.semantics.byPredicate((node) {
    final data = node.getSemanticsData();
    return data.flagsCollection.isButton &&
        data.flagsCollection.isEnabled != Tristate.isFalse &&
        !data.hasAction(SemanticsAction.tap);
  }).evaluate())
    '${node.getSemanticsData().label} ${node.getSemanticsData().tooltip}',
];

/// One of each, so every edit page has something to open.
Future<void> addRecords(AppDatabase db, int v) async {
  final now = DateTime.now();
  final ago = now.subtract(const Duration(days: 100));
  final soon = now.add(const Duration(days: 20));
  await db.insertFuelLog(
    FuelLogsCompanion.insert(
      vehicleId: v,
      date: ago,
      odometerKm: 47000,
      liters: 30,
      pricePerLiter: 2,
      totalCost: 60,
    ),
  );
  await db.insertServiceVisit(
    ServiceVisitsCompanion.insert(
      vehicleId: v,
      date: ago,
      type: const Value('oilChange'),
    ),
  );
  await db.insertWarranty(
    WarrantiesCompanion.insert(
      vehicleId: v,
      warrantyType: 'battery',
      startDate: ago,
      expiryDate: soon,
    ),
  );
  await db.insertInsurance(
    InsuranceCompanion.insert(
      vehicleId: v,
      insuranceType: 'comprehensive',
      startDate: ago,
      expiryDate: soon,
    ),
  );
  await db.insertRoadTax(
    RoadTaxCompanion.insert(
      vehicleId: v,
      roadTaxType: 'privateVehicle',
      expiryDate: soon,
    ),
  );
  await db.insertBattery(
    BatteriesCompanion.insert(vehicleId: v, brand: 'Cell', installedDate: ago),
  );
}

void main() {
  Future<AppDatabase> start(WidgetTester tester, {bool records = false}) async {
    tester.view.physicalSize = const Size(420, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final v = await addHatch(tester, db);
    await tester.runAsync(
      () => db.insertTyre(
        TyresCompanion.insert(
          vehicleId: v,
          wheelPosition: const Value(WheelPosition.frontLeft),
          brand: 'Brand',
          model: const Value('One'),
          fittingDate: DateTime.now(),
        ),
      ),
    );
    if (records) await tester.runAsync(() => addRecords(db, v));
    await pumpApp(tester, db);
    return db;
  }

  testWidgets('a screen reader can change tab and log something', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final db = await start(tester);
    tester.semantics.tap(find.semantics.byLabel(RegExp('^Fuel, tab')));
    await settle(tester);
    expect(
      find.semantics
          .byLabel(RegExp('^Fuel, tab'))
          .evaluate()
          .single
          .getSemanticsData()
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    tester.semantics.tap(
      find.semantics.byLabel('Log a fill-up, service or record'),
    );
    await settle(tester);
    expect(find.byType(BottomSheet), findsOneWidget);
    await unmount(tester, db);
    semantics.dispose();
  });

  testWidgets('a screen reader can copy a tyre', (tester) async {
    final semantics = tester.ensureSemantics();
    final db = await start(tester);
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .push('/tyre/new?vehicle=1');
    await settle(tester);
    await settle(tester);
    expect(find.widgetWithText(TextFormField, 'Brand'), findsOneWidget);
    tester.semantics.tap(find.semantics.byLabel(RegExp('^Copy Brand One')));
    await settle(tester);
    expect(find.widgetWithText(TextFormField, 'One'), findsOneWidget);
    await unmount(tester, db);
    semantics.dispose();
  });

  testWidgets('Home says what is wrong in full words', (tester) async {
    final semantics = tester.ensureSemantics();
    final db = await start(tester, records: true);
    expect(find.text('Battery warranty ends soon'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('^Tyres: none need attention')),
      findsOneWidget,
    );
    Future<void> addOld(String wheel) async {
      await tester.runAsync(
        () => db.insertTyre(
          TyresCompanion.insert(
            vehicleId: 1,
            wheelPosition: Value(wheel),
            brand: 'Brand',
            fittingDate: DateTime(2010),
          ),
        ),
      );
      await settle(tester);
    }

    await addOld(WheelPosition.frontRight);
    expect(
      find.bySemanticsLabel(RegExp('^Tyres: 1 needs attention')),
      findsOneWidget,
    );
    await addOld(WheelPosition.rearLeft);
    expect(
      find.bySemanticsLabel(RegExp('^Tyres: 2 need attention')),
      findsOneWidget,
    );
    await unmount(tester, db);
    semantics.dispose();
  });

  // What is pressed on the page, in order, then something the menu must offer.
  for (final (path, presses, offers) in [
    ('/dashboard', ['48,210 km'], 'Edit details'),
    ('/dashboard', ['48,210 km', 'Theme colour'], 'Apply'),
    ('/dashboard', ['Log a fill-up'], 'Service or repair'),
    ('/more', ['Units'], 'Miles and gallons'),
    ('/more', ['Currency'], 'Singapore dollar'),
    ('/more', ['Currency', 'Singapore dollar'], 'Cancel'),
    ('/fuel/new?vehicle=1', ['Scan a receipt'], 'Take a photo'),
    ('/fuel/new?vehicle=1', ['Scan the odometer'], 'Take a photo'),
    ('/fuel/new?vehicle=1', ['Date,'], 'Previous month'),
  ]) {
    testWidgets('a screen reader can use the menu at $path > $presses', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final db = await start(tester, records: true);
      final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
      if (path != '/dashboard') router.push(path);
      await settle(tester);
      await settle(tester);
      FinderBase<SemanticsNode> pressable(String label) =>
          find.semantics.byPredicate((node) {
            final data = node.getSemanticsData();
            return data.hasAction(SemanticsAction.tap) &&
                '${data.label} ${data.tooltip}'.contains(label);
          });
      for (final label in presses) {
        tester.semantics.tap(pressable(label).first);
        await settle(tester);
        await settle(tester);
      }
      expect(pressable(offers), findsAtLeast(1));
      expect(deadButtons(), isEmpty);
      await unmount(tester, db);
      semantics.dispose();
    });
  }

  for (final path in [
    '/dashboard',
    '/history',
    '/fuel',
    '/health',
    '/more',
    '/warning-lights',
    '/tyres?vehicle=1',
    '/insurance?vehicle=1',
    '/road-tax?vehicle=1',
    '/tyre/1/edit?vehicle=1',
    '/insights',
    '/backup-restore',
    '/about',
    '/fuel/new?vehicle=1',
    '/service/new?vehicle=1',
    '/insurance/new?vehicle=1',
    '/road-tax/new?vehicle=1',
    '/tyre/new?vehicle=1',
    '/battery/new?vehicle=1',
    '/warranty/new?vehicle=1',
    '/vehicles/new',
    '/vehicles/1/edit',
    '/fuel/1/edit?vehicle=1',
    '/service/1/edit?vehicle=1',
    '/service/1/due?vehicle=1',
    '/battery/1/edit?vehicle=1',
    '/warranty/1/edit?vehicle=1',
    '/insurance/1/edit?vehicle=1',
    '/insurance/new?vehicle=1&renew=1&both=1',
    '/road-tax/1/edit?vehicle=1',
    '/road-tax/new?vehicle=1&renew=1',
  ]) {
    testWidgets('every button on $path can be pressed by a screen reader', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final db = await start(tester, records: true);
      final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
      const tabs = ['/dashboard', '/history', '/fuel', '/health'];
      tabs.contains(path) ? router.go(path) : router.push(path);
      await settle(tester);
      await settle(tester);
      expect(find.textContaining('Page Not Found'), findsNothing);
      expect(deadButtons(), isEmpty);
      await unmount(tester, db);
      semantics.dispose();
    });
  }
}
