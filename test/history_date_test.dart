import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/features/service/service_form_screen.dart';
import 'package:mileward/widgets/form_group.dart';

import 'helpers.dart';

void main() {
  testWidgets('a visit given a new date moves, and its form closes into it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final id = await addHatch(tester, db);
    await tester.runAsync(() async {
      for (final (type, day) in [
        (ServiceVisitType.oilChange, 20),
        (ServiceVisitType.brakePads, 10),
        (ServiceVisitType.coolant, 5),
      ]) {
        await db.insertServiceVisit(
          ServiceVisitsCompanion.insert(
            vehicleId: id,
            date: DateTime(2026, 3, day),
            type: Value(type),
          ),
        );
      }
    });
    await pumpApp(tester, db);
    await tester.tap(find.byTooltip('History'));
    await settle(tester);

    // The last one on the list becomes the newest.
    await tester.tap(find.text('Coolant'));
    await settle(tester);
    await settle(tester);
    await tapVisible(tester, find.byType(DateField).first);
    await tester.tap(
      find.descendant(
        of: find.byType(CalendarDatePicker),
        matching: find.text('28'),
      ),
    );
    await settle(tester);
    await tester.tap(find.text('Done'));
    await settle(tester);
    await tester.runAsync(
      () => Scrollable.ensureVisible(
        tester.element(find.text('Save changes')),
        alignment: 0.5,
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Save changes'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );

    // Where the picture of the row is, as the form is about to land.
    Rect? picture;
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (find.byType(ServiceFormScreen).evaluate().isEmpty) break;
      final pictures = find.byType(RawImage);
      if (pictures.evaluate().isNotEmpty) {
        picture = tester.getRect(pictures.first);
      }
    }
    await settle(tester);

    // The Last visit card names it too, above the list.
    double top(String title) => tester.getRect(find.text(title).last).top;
    expect(top('Coolant'), lessThan(top('Oil change')));
    expect(top('Oil change'), lessThan(top('Brake pads')));
    expect(find.text('28 Mar'), findsOneWidget);
    final row = tester.getRect(find.text('Coolant').last);
    expect(picture, isNotNull);
    expect(picture!.contains(row.center), isTrue);
    await unmount(tester, db);
  });

  testWidgets('every visit has its date on the left, with or without a '
      'reading', (tester) async {
    tester.view.physicalSize = const Size(412, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final id = await addHatch(tester, db);
    await tester.runAsync(() async {
      for (final (type, day, km) in [
        (ServiceVisitType.oilChange, 20, 45600),
        (ServiceVisitType.coolant, 5, null),
      ]) {
        await db.insertServiceVisit(
          ServiceVisitsCompanion.insert(
            vehicleId: id,
            date: DateTime(2026, 3, day),
            type: Value(type),
            odometerKm: Value(km),
          ),
        );
      }
    });
    await pumpApp(tester, db);
    await tester.tap(find.byTooltip('History'));
    await settle(tester);

    for (final (title, date) in [
      ('Oil change', '20 Mar'),
      ('Coolant', '5 Mar'),
    ]) {
      final name = tester.getRect(find.text(title).last);
      final day = tester.getRect(find.text(date));
      expect(day.right, lessThan(name.left), reason: title);
      expect((day.top - name.top).abs(), lessThan(6), reason: title);
    }
    final name = tester.getRect(find.text('Oil change').last);
    final reading = tester.getRect(find.text('45,600 km'));
    expect(reading.left, name.left);
    expect(reading.top, greaterThanOrEqualTo(name.bottom));
    await unmount(tester, db);
  });
}
