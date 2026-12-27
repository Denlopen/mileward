import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/features/service/service_due.dart';
import 'package:mileward/features/service/service_form_logic.dart';
import 'package:mileward/design/units.dart';
import 'package:mileward/features/service/due_km_field.dart';
import 'package:mileward/features/service/service_form_screen.dart';
import 'package:mileward/widgets/bento.dart';
import 'package:mileward/widgets/form_group.dart';

import 'helpers.dart';

ServiceVisit _visit(
  int id,
  String? type,
  DateTime date, {
  int? km,
  DateTime? due,
  int? dueKm,
}) => ServiceVisit(
  id: id,
  vehicleId: 1,
  date: date,
  odometerKm: km,
  type: type,
  createdAt: date,
  nextDueDate: due,
  nextDueKm: dueKm,
);

Finder _field(String label) => find.widgetWithText(TextFormField, label);

void main() {
  const oil = ServiceVisitType.oilChange;
  const general = ServiceVisitType.general;
  const coolant = ServiceVisitType.coolant;

  group('which due point counts', () {
    List<int> ids(List<ServiceVisit> v) => [
      for (final e in currentDues(v)) e.id,
    ];

    test('the latest of each service, whatever order they were logged in', () {
      expect(
        ids([
          _visit(1, coolant, DateTime(2025), dueKm: 90000),
          _visit(2, oil, DateTime(2026, 5), dueKm: 55000),
          _visit(3, oil, DateTime(2026), dueKm: 50000),
          _visit(4, ServiceVisitType.battery, DateTime(2026, 6)),
        ]),
        [2, 1],
      );
    });

    test('a general service covers the oil, but not the coolant', () {
      expect(
        ids([
          _visit(1, oil, DateTime(2026), dueKm: 50000),
          _visit(2, coolant, DateTime(2026), dueKm: 90000),
          _visit(3, general, DateTime(2026, 6)),
        ]),
        [2],
      );
    });

    test('two on one day keep the due point', () {
      expect(
        ids([
          _visit(1, oil, DateTime(2026), dueKm: 50000),
          _visit(2, null, DateTime(2026, 1, 1, 9)),
        ]),
        [1],
      );
    });
  });

  test('the last gap is in months where it is whole, else in days', () {
    DueGap? gap(DateTime from, DateTime due) =>
        lastGap(oil, [_visit(1, general, from, due: due)]);
    expect(gap(DateTime(2026, 8, 31), DateTime(2027, 2, 28))!.months, 6);
    expect(gap(DateTime(2026), DateTime(2026, 4, 11))!.days, 100);
    final visits = [
      _visit(1, oil, DateTime(2025), km: 40000, dueKm: 47000),
      _visit(2, oil, DateTime(2026), km: 47000),
    ];
    expect(lastGap(oil, visits)!.km, 7000);
    expect(lastGap(oil, visits, except: 1), isNull);
    expect(lastGap(coolant, visits), isNull);
  });

  test('a due point must come after the visit', () {
    String? check({int? km, DateTime? date, int? nextKm, DateTime? next}) =>
        checkDue(km: km, date: date, nextKm: nextKm, nextDate: next);
    final day = DateTime(2026, 3);
    expect(check(date: day), isNull);
    expect(check(), isNull);
    expect(check(nextKm: 50000), contains('last service'));
    expect(check(date: day, km: 45000, nextKm: 45000), contains('not the gap'));
    expect(check(date: day, nextKm: 5000), isNull);
    expect(check(date: day, next: day), contains('after the service'));
    expect(check(date: day, next: DateTime(2026, 3, 2)), isNull);
  });

  testWidgets('the form offers the last gap, and Home counts each on its own', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final id = await addHatch(tester, db); // At 48,210 km.
    final today = DateUtils.dateOnly(DateTime.now());
    await tester.runAsync(() async {
      Future<void> add(String type, int km, int dueKm) => db.insertServiceVisit(
        ServiceVisitsCompanion.insert(
          vehicleId: id,
          date: addMonths(today, -5),
          odometerKm: Value(km),
          type: Value(type),
          nextDueKm: Value(dueKm),
          nextDueDate: type == oil
              ? Value(addMonths(addMonths(today, -5), 4))
              : const Value.absent(),
        ),
      );
      await add(oil, 41000, 48000);
      await add(coolant, 41000, 81000);
      await add(ServiceVisitType.brakePads, 41000, 71000);
      await add(ServiceVisitType.transmission, 41000, 91000);
    });
    await pumpApp(tester, db);
    expect(find.text('Oil change overdue'), findsOneWidget);
    expect(find.text('Coolant'), findsOneWidget);
    expect(find.text('32,790 km'), findsOneWidget);
    expect(find.text('1 more service'), findsOneWidget);

    await tester.tap(find.text('Log service'));
    await settle(tester);
    await settle(tester);
    expect(find.byType(ServiceFormScreen), findsOneWidget);
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Oil change'))
          .selected,
      isTrue,
    );
    // Without a reading there is nothing to count the distance from.
    expect(find.text('Same as last time: 4 months'), findsOneWidget);
    await tester.enterText(_field('Odometer (optional)'), '48210');
    await tester.pump();
    await tapVisible(
      tester,
      find.text('Same as last time: 7,000 km or 4 months'),
    );
    expect(find.textContaining('Same as last time'), findsNothing);
    // Only the line between the reading and the date: none left under it.
    expect(
      find.descendant(
        of: find.widgetWithText(FormGroup, 'Due date'),
        matching: find.byType(Divider),
      ),
      findsOneWidget,
    );
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Add service visit'),
    );
    await settle(tester);

    final saved = (await tester.runAsync(
      () => db.watchServiceVisits(id).first,
    ))!.first;
    expect((saved.type, saved.nextDueKm), (oil, 55210));
    expect(saved.nextDueDate, addMonths(today, 4));
    expect(find.text('Oil change overdue'), findsNothing);
    expect(find.text('Oil change due in'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('a distance typed as the due reading is caught, not counted', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final id = await addHatch(tester, db);
    Future<void> car(int km) => tester.runAsync(
      () => db.updateVehicle(id, VehiclesCompanion(odometerKm: Value(km))),
    );
    await car(10000);
    await pumpApp(tester, db);
    await tester.tap(find.widgetWithText(BentoListRow, 'Service'));
    await settle(tester);
    await settle(tester);
    final due = _field('Odometer when due (optional)');
    final at = _field('Odometer (optional)');

    // A reading ahead of the car: 10,000 km now, due at 13,000 km.
    await tester.enterText(due, '13000');
    await tester.pump();
    expect(find.text('3,000 km left, now at 10,000 km'), findsOneWidget);
    expect(find.byType(ActionChip), findsNothing);

    // The distance instead, with no reading at the service.
    await tester.enterText(due, '3000');
    await tester.pump();
    expect(find.text('7,000 km overdue, now at 10,000 km'), findsOneWidget);
    expect(find.text('3,000 km from now: 13,000 km'), findsOneWidget);

    // With one, it counts from the service.
    await tester.enterText(at, '9000');
    await tester.pump();
    final fix = find.text('3,000 km after the service: 12,000 km');
    await tapVisible(tester, fix);
    await tester.pump();
    expect(fix, findsNothing);
    expect(find.text('3,000 km left'), findsOneWidget);
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Add service visit'),
    );
    await settle(tester);

    final saved = (await tester.runAsync(
      () => db.watchServiceVisits(id).first,
    ))!.single;
    expect((saved.odometerKm, saved.nextDueKm), (9000, 12000));
    expect(find.text('3,000 km'), findsOneWidget);
    await unmount(tester, db);
  });

  group('1,000 km now and due at 3,000 km', () {
    Future<(AppDatabase, int)> open(WidgetTester tester, int car) async {
      tester.view.physicalSize = const Size(412, 2600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final db = AppDatabase(NativeDatabase.memory());
      final id = await addHatch(tester, db);
      await tester.runAsync(
        () => db.updateVehicle(id, VehiclesCompanion(odometerKm: Value(car))),
      );
      await pumpApp(tester, db);
      await tester.tap(find.widgetWithText(BentoListRow, 'Service'));
      await settle(tester);
      await settle(tester);
      await tester.enterText(_field('Odometer (optional)'), '1000');
      await tester.enterText(_field('Odometer when due (optional)'), '3000');
      await tester.pump();
      return (db, id);
    }

    Future<int> carKm(WidgetTester tester, AppDatabase db, int id) async =>
        (await tester.runAsync(() => db.vehicleById(id)))!.odometerKm;

    final add = find.widgetWithText(FilledButton, 'Add service visit');

    for (final car in [0, 500, 1000, 2500, 48210]) {
      testWidgets('is 2,000 km left with $car km saved', (tester) async {
        final (db, id) = await open(tester, car);
        expect(find.text('2,000 km left'), findsOneWidget);
        await tapVisible(tester, add);
        await settle(tester);
        if (car > 2000) {
          expect(
            find.textContaining('Saving sets the car to 1,000 km.'),
            findsOneWidget,
          );
          await tester.tap(find.text('Save anyway'));
          await settle(tester);
          await settle(tester);
        }
        expect(find.byType(ServiceFormScreen), findsNothing);
        expect(find.text('2,000 km'), findsOneWidget);
        expect(await carKm(tester, db, id), 1000);
        await unmount(tester, db);
      });
    }

    testWidgets('but an older service counts from the car, and says so', (
      tester,
    ) async {
      final (db, id) = await open(tester, 2500);
      tester
          .widget<DateField>(
            find.byWidgetPredicate((w) => w is DateField && w.label == 'Date'),
          )
          .onChanged(addMonths(DateUtils.dateOnly(DateTime.now()), -2));
      await tester.pump();
      expect(
        find.text('2,000 km after this visit, 500 km left'),
        findsOneWidget,
      );
      await tapVisible(tester, add);
      await settle(tester);
      expect(find.byType(ServiceFormScreen), findsNothing);
      expect(find.text('500 km'), findsOneWidget);
      expect(await carKm(tester, db, id), 2500);
      await unmount(tester, db);
    });
  });

  testWidgets('the due field gives the full distance and what is left', (
    tester,
  ) async {
    final due = TextEditingController(text: '163869');
    addTearDown(due.dispose);
    Future<void> show({int? at, required int now}) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DueKmField(
            key: UniqueKey(),
            controller: due,
            label: 'Due',
            units: Units.metric,
            readings: due,
            at: () => at,
            now: () => now,
            validator: (_) => null,
          ),
        ),
      ),
    );
    for (final (at, now, says) in [
      (161869, 162977, '2,000 km after this visit, 892 km left'),
      (161869, 163869, '2,000 km after this visit, due now'),
      (161869, 164000, '2,000 km after this visit, 131 km overdue'),
      (161869, 161869, '2,000 km left'),
      (null, 162977, '892 km left, now at 162,977 km'),
      (null, 163869, 'Due now'),
    ]) {
      await show(at: at, now: now);
      expect(find.text(says), findsOneWidget, reason: says);
    }
  });

  test('editing the rest of a visit leaves the car where it was', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final id = await db
        .into(db.vehicles)
        .insert(
          VehiclesCompanion.insert(
            make: 'Acme',
            model: 'Hatch',
            plate: 'ABC 1234',
          ),
        );
    ServiceVisitsCompanion visit(int km) => ServiceVisitsCompanion.insert(
      vehicleId: id,
      date: DateTime(2026),
      odometerKm: Value(km),
    );
    await db.insertServiceVisit(visit(2500));
    final last = await db.insertServiceVisit(visit(1000));
    await db.updateVehicle(
      id,
      const VehiclesCompanion(odometerKm: Value(1000)),
    );
    await db.updateServiceVisit(
      last,
      visit(1000).copyWith(nextDueKm: const Value(3000)),
    );
    expect((await db.vehicleById(id))!.odometerKm, 1000);
    await db.deleteServiceVisit(last);
    expect((await db.vehicleById(id))!.odometerKm, 2500);
  });
}
