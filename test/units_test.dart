import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/data/providers.dart';
import 'package:mileward/design/currency.dart';
import 'package:mileward/design/units.dart';
import 'package:mileward/features/fuel/fuel_form_logic.dart';
import 'package:mileward/features/fuel/fuel_form_screen.dart';
import 'package:mileward/features/fuel/odometer_check.dart';
import 'package:mileward/features/more/more_screen.dart';
import 'package:mileward/features/more/units.dart';
import 'package:mileward/features/vehicles/vehicle_form_screen.dart';
import 'package:mileward/widgets/units_scope.dart';

import 'helpers.dart';

const _us = Units.us;

/// Already chosen, without a file.
class _Chosen extends UnitsChoice {
  _Chosen(this.units);
  final Units units;

  @override
  Future<Units?> build() async => units;
}

Finder _field(String label) => find.widgetWithText(TextFormField, label);
String _text(WidgetTester t, String label) =>
    t.widget<TextFormField>(_field(label)).controller!.text;

/// A form on its own, over a page it can close to.
Future<void> _open(WidgetTester tester, AppDatabase db, Widget form) async {
  tester.view.physicalSize = const Size(420, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/form',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const SizedBox(),
        routes: [GoRoute(path: 'form', builder: (_, _) => form)],
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        unitsChoiceProvider.overrideWith(() => _Chosen(_us)),
      ],
      child: Consumer(
        builder: (_, ref, _) => UnitsScope(
          units: ref.watch(unitsProvider),
          child: ref.watch(unitsChoiceProvider).hasValue
              ? MaterialApp.router(routerConfig: router)
              : const SizedBox(),
        ),
      ),
    ),
  );
  await settle(tester);
  await settle(tester);
}

Future<void> _press(WidgetTester tester, String label) async {
  final button = find.widgetWithText(FilledButton, label);
  tester.widget<FilledButton>(button).onPressed!();
  await settle(tester);
  await settle(tester);
}

void main() {
  test('every distance typed in miles reads back as typed', () {
    for (var d = 0; d < 300000; d += 7) {
      for (final u in Units.values) {
        expect(u.fromKm(u.toKm(d)), d, reason: '$u $d');
      }
    }
  });

  test('a stored reading left alone stays exactly as it was', () {
    for (var km = 0; km < 300000; km += 7) {
      for (final u in Units.values) {
        expect(u.readKm('${u.fromKm(km)}', was: km), km, reason: '$u $km');
      }
    }
    expect(_us.readKm('30,000', was: 48210), 48280);
    expect(_us.readKm(''), isNull);
  });

  test('known conversions', () {
    expect(_us.distance(160934), '100,000 mi');
    expect(Units.metric.distance(48210), '48,210 km');
    expect(_us.volume(37.85411784), '10.00 gal');
    expect(Units.uk.volume(40), '40.00 L');
    // 8 L/100 km is 29.4 US mpg and 35.3 UK mpg.
    expect(_us.economy(8), '29.4');
    expect(Units.uk.economy(8), '35.3');
    expect(Units.metric.economy(8), '8.0');
    expect(_us.costPer(0.10), closeTo(0.1609, 0.0001));
    expect(_us.pricePerLitre(3.199), closeTo(0.8451, 0.0001));
  });

  test('checks speak the chosen units', () {
    expect(_us.checkOdometer('12.5'), contains('miles'));
    expect(_us.checkOdometer('1300000'), isNotNull); // over 2,000,000 km
    expect(_us.checkInterval('599'), contains('600 mi'));
    expect(_us.checkInterval('600'), isNull);
    expect(_us.checkInterval('0'), isNull);
    expect(validateOdometer('', _us), isNotNull);
    expect(validateVolume('', _us), 'Enter the gallons');
    expect(validateVolume('60', _us), isNotNull); // 227 L
    expect(validateVolume('60'), isNull);
    final dollars = Currency.byCode('USD')!;
    expect(validatePrice('3.199', dollars, _us), isNull);
    expect(
      odometerDoubt(16093, DateTime(2026, 2), [
        (date: DateTime(2026), km: 32187),
      ], units: _us),
      '10,000 mi is lower than the 20,000 mi from 1 Jan 2026.',
    );
  });

  test('service intervals are round in miles too', () {
    expect(_us.fromKm(_us.usualInterval(10000)), 6000);
    expect(_us.fromKm(_us.usualInterval(3000)), 2000);
    expect(Units.metric.usualInterval(10000), 10000);
  });

  test('the first guess', () {
    expect(Units.guess(zone: 'US', language: 'US'), Units.us);
    expect(Units.guess(zone: 'GB'), Units.uk);
    expect(Units.guess(zone: 'MY', language: 'GB'), Units.metric);
    expect(Units.guess(zone: 'MY', language: 'US'), Units.metric);
    // Many phones elsewhere are left on English (United States).
    expect(Units.guess(language: 'US'), Units.metric);
    expect(Units.guess(language: 'GB'), Units.uk);
    expect(Units.guess(), Units.metric);
  });

  test('the choice is remembered', () async {
    final folder = Directory.systemTemp.createTempSync('units');
    addTearDown(() => folder.deleteSync(recursive: true));
    ProviderContainer open() {
      final c = ProviderContainer(
        overrides: [
          unitsChoiceProvider.overrideWith(
            () => UnitsChoice(() async => folder),
          ),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    final first = open();
    expect(await first.read(unitsChoiceProvider.future), isNull);
    expect(first.read(unitsProvider), Units.metric);
    await first.read(unitsChoiceProvider.notifier).choose(Units.uk);
    expect(await open().read(unitsChoiceProvider.future), Units.uk);
  });

  testWidgets('a fill-up in miles and gallons is kept in km and litres', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final v = await addHatch(tester, db); // 48,210 km: 29,956 mi
    await _open(tester, db, FuelFormScreen(vehicleId: v));
    await tester.enterText(_field('Odometer'), '30000');
    await tester.enterText(_field('Gallons'), '10');
    await tester.enterText(_field('Price per gallon'), '3.199');
    await tester.pump();
    expect(_text(tester, 'Total paid'), '31.99');
    await _press(tester, 'Add fill-up');

    final log = (await tester.runAsync(
      () => db.select(db.fuelLogs).getSingle(),
    ))!;
    expect(log.odometerKm, 48280);
    expect(log.liters, closeTo(37.854, 0.001));
    expect(log.pricePerLiter, closeTo(0.8451, 0.0001));
    expect(log.totalCost, closeTo(31.99, 1e-9));
    await unmount(tester, db);
  });

  testWidgets('saving an old fill-up in other units changes nothing in it', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final v = await addHatch(tester, db);
    final id = (await tester.runAsync(
      () => db.insertFuelLog(
        FuelLogsCompanion.insert(
          vehicleId: v,
          date: DateTime(2026, 3),
          odometerKm: 48210,
          liters: 30.733,
          pricePerLiter: 2.0512,
          totalCost: 63.04,
        ),
      ),
    ))!;
    await _open(tester, db, FuelFormScreen(vehicleId: v, logId: id));
    expect(_text(tester, 'Odometer'), '29956');
    expect(_text(tester, 'Gallons'), '8.119');
    expect(_text(tester, 'Price per gallon'), '7.765');
    await _press(tester, 'Save changes');
    final log = (await tester.runAsync(
      () => db.select(db.fuelLogs).getSingle(),
    ))!;
    expect(
      (log.odometerKm, log.liters, log.pricePerLiter, log.totalCost),
      (48210, 30.733, 2.0512, 63.04),
    );
    await unmount(tester, db);
  });

  testWidgets('saving a vehicle in miles keeps its reading and interval', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final v = await addHatch(tester, db);
    await _open(tester, db, VehicleFormScreen(vehicleId: v));
    expect(_text(tester, 'Odometer'), '29956');
    expect(_text(tester, 'Service interval (mi)'), '6214');
    await _press(tester, 'Save changes');
    final car = (await allVehicles(tester, db)).single;
    expect((car.odometerKm, car.serviceIntervalKm), (48210, 10000));
    await unmount(tester, db);
  });

  testWidgets('switching in More shows the same records in the new units', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final v = await addHatch(tester, db);
    await tester.runAsync(() async {
      for (final (day, km) in [(1, 47710), (10, 48210)]) {
        await db.insertFuelLog(
          FuelLogsCompanion.insert(
            vehicleId: v,
            date: DateTime(2026, 3, day),
            odometerKm: km,
            liters: 40,
            pricePerLiter: 2,
            totalCost: 80,
          ),
        );
      }
      await db.insertServiceVisit(
        ServiceVisitsCompanion.insert(
          vehicleId: v,
          date: DateTime(2026, 3),
          odometerKm: const Value(48000),
        ),
      );
    });
    await pumpApp(tester, db);
    expect(find.text('48,210 km'), findsOneWidget);
    expect(find.textContaining('8.0 L/100 km'), findsOneWidget);

    await tester.tap(find.byTooltip('More'));
    await settle(tester);
    await tapVisible(
      tester,
      find.descendant(
        of: find.byType(MoreScreen),
        matching: find.text('Units'),
      ),
    );
    await settle(tester);
    await tapVisible(tester, find.text('Miles and gallons'));
    await settle(tester);
    expect(find.text('mi · gal'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    await settle(tester);

    expect(find.text('29,956 mi'), findsOneWidget);
    expect(find.textContaining('29.4 mpg'), findsOneWidget);
    for (final tab in ['Fuel', 'History']) {
      await tester.tap(find.byTooltip(tab));
      await settle(tester);
      expect(
        find.textContaining(RegExp(r'\d km|per km|\d L\b'), findRichText: true),
        findsNothing,
        reason: tab,
      );
    }
    final car = (await allVehicles(tester, db)).single;
    expect((car.odometerKm, car.serviceIntervalKm), (48210, 10000));
    expect(tester.takeException(), isNull);
    await unmount(tester, db);
  });
}
