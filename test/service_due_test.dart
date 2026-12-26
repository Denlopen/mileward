import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/features/service/service_due.dart';
import 'package:mileward/features/service/service_form_logic.dart';
import 'package:mileward/features/service/service_form_screen.dart';
import 'package:mileward/widgets/bento.dart';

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
    expect(find.text('3,000 km left'), findsOneWidget);
    expect(find.byType(ActionChip), findsNothing);

    // The distance instead, with no reading at the service.
    await tester.enterText(due, '3000');
    await tester.pump();
    expect(find.text('7,000 km overdue'), findsOneWidget);
    expect(find.text('3,000 km from now: 13,000 km'), findsOneWidget);

    // With one, it counts from the service.
    await tester.enterText(at, '9000');
    await tester.pump();
    final fix = find.text('3,000 km after the service: 12,000 km');
    await tapVisible(tester, fix);
    await tester.pump();
    expect(fix, findsNothing);
    expect(find.text('2,000 km left'), findsOneWidget);
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Add service visit'),
    );
    await settle(tester);

    final saved = (await tester.runAsync(
      () => db.watchServiceVisits(id).first,
    ))!.single;
    expect((saved.odometerKm, saved.nextDueKm), (9000, 12000));
    expect(find.text('2,000 km'), findsOneWidget);
    await unmount(tester, db);
  });
}
