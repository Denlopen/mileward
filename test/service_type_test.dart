import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/data/providers.dart';
import 'package:mileward/data/vehicle_kind.dart';
import 'package:mileward/features/service/service_form_logic.dart';
import 'package:mileward/features/service/service_form_screen.dart';

import 'helpers.dart';

void main() {
  test('every kind offers known types once, general last', () {
    for (final k in VehicleKind.values) {
      expect(k.services.toSet().length, k.services.length, reason: k.label);
      expect(ServiceVisitType.all, containsAll(k.services));
      expect(k.services.last, ServiceVisitType.general);
    }
    for (final t in ServiceVisitType.all) {
      expect(serviceVisitTypeLabel(t), isNot(t), reason: 'no label');
    }
  });

  test('an electric vehicle is not offered engine work', () {
    const engine = [
      ServiceVisitType.oilChange,
      ServiceVisitType.sparkPlug,
      ServiceVisitType.airFilter,
      ServiceVisitType.fuelFilter,
      ServiceVisitType.clutch,
      ServiceVisitType.valves,
    ];
    for (final k in VehicleKind.values) {
      final electric = k.servicesFor('electric');
      expect(electric.where(engine.contains), isEmpty, reason: k.label);
      expect(electric, contains(ServiceVisitType.brakePads));
      expect(k.servicesFor('hybrid'), k.services);
    }
  });

  test('a typed name finds the type that is already there', () {
    const own = ['Power steering'];
    expect(typeNamed(' battery ', own), ServiceVisitType.battery);
    expect(typeNamed('Service', own), ServiceVisitType.general);
    expect(typeNamed('power  STEERING', own), 'Power steering');
    expect(typeNamed('chain', own), 'Chain');
    expect(typeNamed('ABS sensor', own), 'ABS sensor');
    expect(typeNamed('  ', own), '');
  });

  test('a name in a sentence keeps its abbreviations', () {
    expect(inSentence('Oil change'), 'oil change');
    expect(inSentence('ABS sensor'), 'ABS sensor');
  });

  late AppDatabase db;
  late int id;

  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    db = AppDatabase(NativeDatabase.memory());
    id = await addHatch(tester, db);
  }

  Future<int> add(WidgetTester tester, String type, {int? due}) async =>
      (await tester.runAsync(
        () => db.insertServiceVisit(
          ServiceVisitsCompanion.insert(
            vehicleId: id,
            date: DateTime(2026, 3),
            type: Value(type),
            odometerKm: const Value(1000),
            nextDueKm: Value(due),
          ),
        ),
      ))!;

  Future<void> show(WidgetTester tester, {int? logId}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp.router(
          routerConfig: GoRouter(
            initialLocation: '/form',
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => const SizedBox.shrink(),
                routes: [
                  GoRoute(
                    path: 'form',
                    builder: (_, _) =>
                        ServiceFormScreen(vehicleId: id, logId: logId),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await settle(tester);
    await settle(tester);
  }

  Finder chip(String label) => find.widgetWithText(ChoiceChip, label);
  final field = find.widgetWithText(TextFormField, 'Your own type');
  Future<List<ServiceVisit>> saved(WidgetTester tester) async =>
      (await tester.runAsync(() => db.select(db.serviceVisits).get()))!;

  testWidgets('an own type must be named', (tester) async {
    await start(tester);
    await show(tester);
    expect(field, findsNothing);
    await tapVisible(tester, chip('Other'));
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Add service visit'),
    );
    expect(find.text('Enter what was done'), findsOneWidget);
    expect(await saved(tester), isEmpty);

    // Another chip puts the field away, and its error with it.
    await tapVisible(tester, chip('Battery'));
    expect(field, findsNothing);
    await unmount(tester, db);
  });

  testWidgets('editing a visit can give it an own type', (tester) async {
    await start(tester);
    final visit = await add(tester, ServiceVisitType.battery);
    await show(tester, logId: visit);
    await tapVisible(tester, chip('Other'));
    await tester.enterText(field, 'power steering');
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Save changes'));
    final row = (await saved(tester)).single;
    expect((row.id, row.type), (visit, 'Power steering'));
    await unmount(tester, db);
  });

  testWidgets('an own type is offered again, with its last gap', (
    tester,
  ) async {
    await start(tester);
    await add(tester, 'Power steering', due: 21000);
    await show(tester);
    expect(chip('Power steering'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, '30000');
    await tapVisible(tester, chip('Other'));
    expect(find.textContaining('Same as last time'), findsNothing);
    await tester.enterText(field, 'POWER steering');
    await tester.pump();
    expect(find.text('Same as last time: 20,000 km'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('an electric car hides engine work, but not on an old visit', (
    tester,
  ) async {
    await start(tester);
    await tester.runAsync(
      () => db.updateVehicle(
        id,
        const VehiclesCompanion(fuelType: Value('electric')),
      ),
    );
    final visit = await add(tester, ServiceVisitType.oilChange);
    await show(tester);
    expect(chip('Oil change'), findsNothing);
    expect(chip('Spark plug'), findsNothing);
    expect(chip('Brake pads'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());

    await show(tester, logId: visit);
    expect(tester.widget<ChoiceChip>(chip('Oil change')).selected, isTrue);
    await unmount(tester, db);
  });

  testWidgets('Log service on Home keeps an own type', (tester) async {
    await start(tester);
    await add(tester, 'Belts & hoses', due: 2000);
    await tester.runAsync(
      () => db.updateVehicle(
        id,
        const VehiclesCompanion(odometerKm: Value(5000)),
      ),
    );
    await pumpApp(tester, db);
    expect(find.textContaining('Belts & hoses'), findsWidgets);
    await tester.tap(find.text('Log service'));
    await settle(tester);
    await settle(tester);
    expect(tester.widget<ChoiceChip>(chip('Belts & hoses')).selected, isTrue);
    await unmount(tester, db);
  });
}
