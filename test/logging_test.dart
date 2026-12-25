import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/features/fuel/odometer_check.dart';
import 'package:mileward/features/health/cover_logic.dart';
import 'package:mileward/theme.dart';
import 'package:mileward/widgets/bento.dart';
import 'package:mileward/widgets/form_group.dart';
import 'package:mileward/widgets/glass_dialog.dart';

import 'package:mileward/design/currency.dart';
import 'package:mileward/features/more/currency.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'helpers.dart';

/// What each log form does with awkward but believable input.
void main() {
  _logTest('a fill-up without an odometer asks for it', (t, db, v) async {
    await _open(t, 'Fill-up');
    await t.enterText(_field('Litres'), '30');
    await t.enterText(_field('Price per litre'), '2.05');
    await _save(t, 'Add fill-up');

    expect(find.text('Enter the odometer reading'), findsOneWidget);
    expect(await _all(t, db.select(db.fuelLogs).get), isEmpty);

    await t.enterText(_field('Odometer'), '48500');
    await _save(t, 'Add fill-up');
    expect(await _all(t, db.select(db.fuelLogs).get), hasLength(1));
  });

  Future<void> fill(AppDatabase db, int v, DateTime day, double price) =>
      db.insertFuelLog(
        FuelLogsCompanion.insert(
          vehicleId: v,
          date: day,
          odometerKm: 48300,
          liters: 30,
          pricePerLiter: price,
          totalCost: 30 * price,
        ),
      );
  String shown(WidgetTester t, String label) =>
      t.widget<TextFormField>(_field(label)).controller!.text;

  _logTest('the fill-up total follows what is typed', (t, db, v) async {
    await _open(t, 'Fill-up');
    await t.enterText(_field('Litres'), '30');
    await t.enterText(_field('Price per litre'), '2.05');
    await t.pump();
    expect(shown(t, 'Total paid'), '61.50');
  });

  _logTest(
    'with only the total known, the litres are worked out',
    before: (db, v) => fill(db, v, DateTime(2026, 5, 2), 1.99),
    (t, db, v) async {
      await _open(t, 'Fill-up');
      await t.enterText(_field('Odometer'), '48900');
      await t.enterText(_field('Total paid'), '38.43');
      await t.pump();
      expect(shown(t, 'Litres'), '19.31');
      expect(find.text('From the total'), findsOneWidget);

      // A new price changes the litres, not what was paid.
      await t.enterText(_field('Price per litre'), '2.05');
      await t.pump();
      expect(shown(t, 'Litres'), '18.75');
      expect(shown(t, 'Total paid'), '38.43');
      await t.enterText(_field('Price per litre'), '1.99');
      await _save(t, 'Add fill-up');
      final saved = (await _all(t, db.select(db.fuelLogs).get)).last;
      expect((saved.liters, saved.pricePerLiter), (19.31, 1.99));
      // As typed, not 19.31 x 1.99 = 38.4269.
      expect(saved.totalCost, 38.43);

      // Saving an edit that leaves the amounts alone keeps it.
      await _edit(t, 'fuel', saved.id, v);
      expect(shown(t, 'Total paid'), '38.43');
      await _save(t, 'Save changes');
      expect((await _all(t, db.select(db.fuelLogs).get)).last.totalCost, 38.43);
    },
  );

  _logTest('typing the litres takes over from a typed total', (t, db, v) async {
    await _open(t, 'Fill-up');
    // Before the price: the litres wait for it.
    await t.enterText(_field('Total paid'), '20');
    await t.pump();
    expect(shown(t, 'Litres'), isEmpty);
    await t.enterText(_field('Price per litre'), '2.00');
    await t.pump();
    expect(shown(t, 'Litres'), '10.00');
    await t.enterText(_field('Litres'), '15');
    await t.pump();
    expect(shown(t, 'Total paid'), '30.00');
  });

  String priceShown(WidgetTester t) => shown(t, 'Price per litre');

  _logTest(
    'a new fill-up starts with the last price, and typing replaces it',
    before: (db, v) async {
      await fill(db, v, DateTime(2026, 5, 2), 2.15);
      // Logged later but older: not the last price.
      await fill(db, v, DateTime(2026, 1, 9), 2.05);
    },
    (t, db, v) async {
      await _open(t, 'Fill-up');
      expect(priceShown(t), '2.15');
      expect(find.text('Same as last time'), findsOneWidget);

      await t.tap(_field('Price per litre'));
      await t.pump();
      final field = t.widget<TextFormField>(_field('Price per litre'));
      expect(field.controller!.selection.textInside('2.15'), '2.15');

      await t.enterText(_field('Price per litre'), '2.60');
      await t.pump();
      expect(find.text('Same as last time'), findsNothing);
      await t.enterText(_field('Odometer'), '48900');
      await t.enterText(_field('Litres'), '30');
      await _save(t, 'Add fill-up');
      final saved = await _all(t, db.select(db.fuelLogs).get);
      expect(saved.last.pricePerLiter, 2.60);
    },
  );

  _logTest(
    'a fill-up in rupiah takes 10.000 as ten thousand',
    before: (db, v) => fill(db, v, DateTime(2026, 5, 2), 2.05),
    (t, db, v) async {
      final scope = ProviderScope.containerOf(
        t.element(find.byType(Scaffold).first),
      );
      await t.runAsync(
        () => scope
            .read(currencyChoiceProvider.notifier)
            .choose(Currency.byCode('IDR')!),
      );
      await settle(t);
      await _open(t, 'Fill-up');
      // 2.05 was ringgit, so it isn't carried over.
      expect(priceShown(t), isEmpty);
      await t.enterText(_field('Odometer'), '48900');
      await t.enterText(_field('Litres'), '20');
      await t.enterText(_field('Price per litre'), '10.000');
      await t.pump();
      expect(shown(t, 'Total paid'), '200000');
      await _save(t, 'Add fill-up');
      final saved = (await _all(t, db.select(db.fuelLogs).get)).last;
      expect((saved.pricePerLiter, saved.totalCost), (10000, 200000));

      // An old ringgit entry can still be opened and saved.
      final old = (await _all(t, db.select(db.fuelLogs).get)).first;
      await _edit(t, 'fuel', old.id, v);
      expect(priceShown(t), '2.05');
      await _save(t, 'Save changes');
      expect(
        (await _all(t, db.select(db.fuelLogs).get)).first.pricePerLiter,
        2.05,
      );
    },
  );

  _logTest('a first fill-up has no price to start with', (t, db, v) async {
    await _open(t, 'Fill-up');
    expect(priceShown(t), isEmpty);
    expect(find.text('What you pay per litre'), findsOneWidget);
  });

  _logTest('a battery capacity must be a whole number', (t, db, v) async {
    await _open(t, 'Battery');
    await t.enterText(_field('Brand'), 'Brand D');
    await t.enterText(_field('Capacity'), '60.5');
    await _save(t, 'Add battery');

    expect(find.text('Enter a whole number, e.g. 60'), findsOneWidget);
    expect(await _all(t, db.select(db.batteries).get), isEmpty);

    await t.enterText(_field('Capacity'), '60');
    await _save(t, 'Add battery');
    final saved = await _all(t, db.select(db.batteries).get);
    expect(saved.single.capacityAh, 60);
  });

  _logTest('an impossible tyre odometer is refused', (t, db, v) async {
    await _open(t, 'Tyre');
    await t.enterText(_field('Brand'), 'Brand A');
    await t.enterText(_field('Odometer at fitting (optional)'), '9' * 25);
    await _save(t, 'Add tyre');

    expect(find.text('Enter whole kilometres, e.g. 50000'), findsOneWidget);
    expect(await _all(t, db.select(db.tyres).get), isEmpty);
  });

  _logTest(
    'a fill-up moves the car odometer, so an overdue service shows',
    before: (db, v) => db.insertServiceVisit(
      ServiceVisitsCompanion.insert(
        vehicleId: v,
        date: DateTime.now().subtract(const Duration(days: 60)),
        odometerKm: const Value(48000),
        type: const Value(ServiceVisitType.oilChange),
      ),
    ),
    (t, db, v) async {
      await _open(t, 'Fill-up');
      await t.enterText(_field('Odometer'), '58100');
      await t.enterText(_field('Litres'), '30');
      await t.enterText(_field('Price per litre'), '2.05');
      await _save(t, 'Add fill-up');

      expect((await allVehicles(t, db)).single.odometerKm, 58100);
      final due = await t.runAsync(() => db.computeNextServiceDue(v));
      expect(due!.$2, -100);
    },
  );

  _logTest(
    'Add on a wheel or a pair starts with it chosen',
    before: (db, v) => _tyre(db, v, 'Brand A', DateTime(2024)),
    (t, db, v) async {
      List<String?> chosen() => [
        for (final c in t.widgetList<FilterChip>(find.byType(FilterChip)))
          if (c.selected) (c.label as Text).data,
      ];
      await t.tap(find.bySemanticsLabel(RegExp('^Tyres:')));
      await settle(t);
      await t.tap(find.text('Rear right'));
      await settle(t);
      await settle(t);
      expect(chosen(), ['Rear R']);

      for (var i = 0; i < 2; i++) {
        await t.binding.handlePopRoute();
        await settle(t);
      }
      await t.tap(find.byTooltip('Health'));
      await settle(t);
      await t.tap(find.text('Rear tyres'));
      await settle(t);
      await settle(t);
      expect(chosen(), containsAll(['Rear L', 'Rear R']));
      expect(chosen(), isNot(contains('Front R')));
    },
  );

  _logTest(
    'changing one tyre of a pair keeps the other, and Health shows both',
    before: (db, v) async {
      final fitted = DateTime.now().subtract(const Duration(days: 500));
      for (final wheel in [WheelPosition.frontLeft, WheelPosition.frontRight]) {
        await _tyre(db, v, 'Brand A', fitted, wheel: wheel);
      }
    },
    (t, db, v) async {
      await t.tap(find.byTooltip('Health'));
      await settle(t);
      expect(find.text('1.4 yr'), findsOneWidget);
      expect(find.text('Brand A'), findsOneWidget);

      await _open(t, 'Tyre');
      await t.tap(find.text('Front L'));
      await t.tap(find.text('Rear L'));
      await t.enterText(_field('Brand'), 'Yokohama');
      await _save(t, 'Add tyre');
      await settle(t);

      final on = [
        for (final x in await _all(t, db.select(db.tyres).get))
          if (x.replacementDate == null) (x.wheelPosition, x.brand),
      ];
      expect(
        on,
        unorderedEquals([
          (WheelPosition.frontLeft, 'Yokohama'),
          (WheelPosition.frontRight, 'Brand A'),
        ]),
      );
      expect(find.text('New L'), findsOneWidget);
      expect(find.text('1.4 yr R'), findsOneWidget);
      expect(find.text('Yokohama, Brand A'), findsOneWidget);
    },
  );

  _logTest(
    'an old tyre, already replaced, leaves the current one on the car',
    before: (db, v) => _tyre(db, v, 'Current', DateTime(2024)),
    (t, db, v) async {
      await _open(t, 'Tyre');
      await t.tap(find.text('Front L'));
      await t.tap(find.text('Front R'));
      await t.enterText(_field('Brand'), 'History');
      _setDate(t, 'Fitting date', DateTime(2019));
      _setDate(t, 'Replacement date', DateTime(2023));
      await settle(t);
      expect(find.textContaining('Replaces the tyre'), findsNothing);
      await _save(t, 'Add tyre');

      final tyres = await _all(t, db.select(db.tyres).get);
      expect(_brand(tyres, 'Current').replacementDate, isNull);
      expect(_brand(tyres, 'History').replacementDate, DateTime(2023));
    },
  );

  _logTest(
    'a tyre older than the one on the wheel goes to Past',
    before: (db, v) => _tyre(db, v, 'Current', DateTime(2024)),
    (t, db, v) async {
      await _open(t, 'Tyre');
      await t.tap(find.text('Front L'));
      await t.tap(find.text('Front R'));
      await t.enterText(_field('Brand'), 'Older');
      _setDate(t, 'Fitting date', DateTime(2020));
      await settle(t);
      expect(find.textContaining('so this one goes to Past'), findsOneWidget);
      await _save(t, 'Add tyre');

      final tyres = await _all(t, db.select(db.tyres).get);
      expect(_brand(tyres, 'Current').replacementDate, isNull);
      expect(_brand(tyres, 'Older').replacementDate, DateTime(2024));
    },
  );

  _logTest(
    'moving a tyre to a taken wheel swaps the two',
    before: (db, v) async {
      await _tyre(db, v, 'Left', DateTime(2024));
      await _tyre(
        db,
        v,
        'Right',
        DateTime(2025),
        wheel: WheelPosition.frontRight,
      );
    },
    (t, db, v) async {
      final right = _brand(await _all(t, db.select(db.tyres).get), 'Right');
      await _edit(t, 'tyre', right.id, v);
      await t.tap(find.text('Front L'));
      await settle(t);
      expect(
        find.text('Swaps with the tyre on Front L, which moves to Front R.'),
        findsOneWidget,
      );
      await _save(t, 'Save changes');

      final tyres = await _all(t, db.select(db.tyres).get);
      final left = _brand(tyres, 'Left');
      expect(left.wheelPosition, WheelPosition.frontRight);
      expect(left.replacementDate, isNull);
      expect(_brand(tyres, 'Right').wheelPosition, WheelPosition.frontLeft);
    },
  );

  _logTest(
    'a past tyre cannot come back beside the one that replaced it',
    before: (db, v) async {
      await _tyre(db, v, 'Past', DateTime(2020), replaced: DateTime(2024));
      await _tyre(db, v, 'Current', DateTime(2024));
    },
    (t, db, v) async {
      final past = _brand(await _all(t, db.select(db.tyres).get), 'Past');
      await _edit(t, 'tyre', past.id, v);
      _setDate(t, 'Replacement date', null);
      await settle(t);
      expect(find.textContaining('so this one goes to Past'), findsOneWidget);
      await _save(t, 'Save changes');

      final tyres = await _all(t, db.select(db.tyres).get);
      expect(_brand(tyres, 'Past').replacementDate, DateTime(2024));
      expect(_brand(tyres, 'Current').replacementDate, isNull);
    },
  );

  _logTest(
    'deleting a tyre puts the one it replaced back on',
    before: (db, v) async {
      await _tyre(db, v, 'Oldest', DateTime(2018), replaced: DateTime(2021));
      await _tyre(db, v, 'Before', DateTime(2021), replaced: DateTime(2025));
      await _tyre(db, v, 'Mistake', DateTime(2025));
    },
    (t, db, v) async {
      final gone = _brand(await _all(t, db.select(db.tyres).get), 'Mistake');
      await _edit(t, 'tyre', gone.id, v);
      await tapVisible(t, find.text('Delete tyre'));
      expect(
        find.textContaining('The Before it replaced goes back on Front L'),
        findsOneWidget,
      );
      await tapVisible(t, find.widgetWithText(FilledButton, 'Delete'));

      final tyres = await _all(t, db.select(db.tyres).get);
      expect(tyres, hasLength(2));
      expect(_brand(tyres, 'Before').replacementDate, isNull);
      expect(_brand(tyres, 'Oldest').replacementDate, DateTime(2021));
    },
  );

  _logTest(
    'deleting a past tyre leaves the others alone',
    before: (db, v) async {
      await _tyre(db, v, 'Oldest', DateTime(2018), replaced: DateTime(2021));
      await _tyre(db, v, 'Past', DateTime(2021), replaced: DateTime(2025));
      await _tyre(db, v, 'Current', DateTime(2025));
    },
    (t, db, v) async {
      final gone = _brand(await _all(t, db.select(db.tyres).get), 'Past');
      await _edit(t, 'tyre', gone.id, v);
      await tapVisible(t, find.text('Delete tyre'));
      await tapVisible(t, find.widgetWithText(FilledButton, 'Delete'));

      final tyres = await _all(t, db.select(db.tyres).get);
      expect(_brand(tyres, 'Oldest').replacementDate, DateTime(2021));
      expect(_brand(tyres, 'Current').replacementDate, isNull);
    },
  );

  _logTest(
    'a new battery takes over; deleting it brings the old one back',
    before: (db, v) => _battery(db, v, 'OldBatt', DateTime(2024)),
    (t, db, v) async {
      await _open(t, 'Battery');
      expect(find.textContaining('Replaces the OldBatt'), findsOneWidget);
      await t.enterText(_field('Brand'), 'NewBatt');
      _setDate(t, 'Installed date', DateTime(2026));
      await settle(t);
      await _save(t, 'Add battery');

      var rows = await _all(t, db.select(db.batteries).get);
      Battery named(String brand) => rows.singleWhere((b) => b.brand == brand);
      expect(named('OldBatt').removalDate, DateTime(2026));
      expect(named('NewBatt').removalDate, isNull);

      await _edit(t, 'battery', named('NewBatt').id, v);
      await tapVisible(t, find.text('Delete battery'));
      expect(
        find.textContaining('OldBatt it replaced is fitted again'),
        findsOneWidget,
      );
      await tapVisible(t, find.widgetWithText(FilledButton, 'Delete'));
      rows = await _all(t, db.select(db.batteries).get);
      expect(rows.single.brand, 'OldBatt');
      expect(rows.single.removalDate, isNull);
    },
  );

  _logTest(
    'a battery older than the one fitted goes to Past',
    before: (db, v) => _battery(db, v, 'Current', DateTime(2024)),
    (t, db, v) async {
      await _open(t, 'Battery');
      await t.enterText(_field('Brand'), 'Older');
      _setDate(t, 'Installed date', DateTime(2020));
      await settle(t);
      await _save(t, 'Add battery');

      final rows = await _all(t, db.select(db.batteries).get);
      expect(
        {for (final b in rows) b.brand: b.removalDate},
        {'Current': null, 'Older': DateTime(2024)},
      );
    },
  );

  _logTest(
    'records left hidden by earlier versions are listed in Past',
    before: (db, v) async {
      await _battery(db, v, 'HiddenBatt', DateTime(2020));
      await _battery(db, v, 'ShownBatt', DateTime(2024));
      await _tyre(db, v, 'HiddenTyre', DateTime(2020));
      await _tyre(db, v, 'ShownTyre', DateTime(2024));
    },
    (t, db, v) async {
      await t.tap(find.byTooltip('Health'));
      await settle(t);
      expect(find.textContaining('HiddenBatt'), findsOneWidget);
      expect(find.textContaining('HiddenTyre'), findsOneWidget);
      expect(find.text('fitted Jan 2020'), findsNWidgets(2));
    },
  );

  _logTest(
    'clearing a battery detail when editing really clears it',
    before: (db, v) => db.insertBattery(
      BatteriesCompanion.insert(
        vehicleId: v,
        brand: 'Brand D',
        capacityAh: const Value(60),
        installedDate: DateTime(2024),
        warrantyExpiry: Value(DateTime(2026)),
        removalDate: Value(DateTime(2025)),
      ),
    ),
    (t, db, v) async {
      final id = (await _all(t, db.select(db.batteries).get)).single.id;
      await _edit(t, 'battery', id, v);
      await t.enterText(_field('Capacity'), '');
      _setDate(t, 'Warranty expiry', null);
      _setDate(t, 'Removal date', null);
      await settle(t);
      await _save(t, 'Save changes');

      final b = (await _all(t, db.select(db.batteries).get)).single;
      expect(
        (b.capacityAh, b.warrantyExpiry, b.removalDate),
        (null, null, null),
      );
    },
  );

  _logTest('a tyre cannot be replaced before it was fitted', (t, db, v) async {
    await _open(t, 'Tyre');
    await t.enterText(_field('Brand'), 'Brand A');
    _setDate(t, 'Fitting date', DateTime(2024));
    _setDate(t, 'Replacement date', DateTime(2010));
    await settle(t);
    await _save(t, 'Add tyre');
    expect(
      find.text('Replacement date must be after fitting date.'),
      findsWidgets,
    );
    expect(await _all(t, db.select(db.tyres).get), isEmpty);
  });

  _logTest('a battery cannot come out before it went in', (t, db, v) async {
    await _open(t, 'Battery');
    await t.enterText(_field('Brand'), 'Brand D');
    _setDate(t, 'Installed date', DateTime(2024));
    _setDate(t, 'Removal date', DateTime(2010));
    await settle(t);
    await _save(t, 'Add battery');
    expect(
      find.text('Removal date must be after installed date.'),
      findsWidgets,
    );
    expect(await _all(t, db.select(db.batteries).get), isEmpty);
  });

  _logTest(
    'only an oil change or a general visit restarts the service countdown',
    before: (db, v) => db.insertServiceVisit(
      ServiceVisitsCompanion.insert(
        vehicleId: v,
        date: DateTime(2026, 7),
        odometerKm: const Value(39000),
        type: const Value(ServiceVisitType.oilChange),
      ),
    ),
    (t, db, v) async {
      Future<int?> left() async =>
          (await t.runAsync(() => db.computeNextServiceDue(v)))!.$2;
      Future<void> visit(String type) async {
        await _open(t, 'Service or repair');
        await t.enterText(_field('Odometer (optional)'), '48210');
        await tapVisible(t, find.widgetWithText(ChoiceChip, type));
        await _save(t, 'Add service visit');
      }

      expect(await left(), 790);
      await visit('Battery');
      expect(await left(), 790);
      await visit('General');
      expect(await left(), 10000);
    },
  );

  _logTest('an odometer typo is questioned, not blocked', (t, db, v) async {
    await _open(t, 'Fill-up');
    await t.enterText(_field('Odometer'), '4850');
    await t.enterText(_field('Litres'), '30');
    await t.enterText(_field('Price per litre'), '2.05');
    await _save(t, 'Add fill-up');
    await settle(t);
    expect(find.text('Check the odometer'), findsOneWidget);
    expect(find.textContaining('lower than the 48,210 km'), findsOneWidget);
    // On the same glass as the cards, blurring the form behind it.
    final dialog = find.byType(GlassDialog);
    expect(
      find.descendant(of: dialog, matching: find.byType(GlassRim)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.byType(BackdropFilter)),
      findsOneWidget,
    );
    final face = t.widget<Material>(
      find.descendant(of: dialog, matching: find.byType(Material)).first,
    );
    expect(face.color, MilewardColors.of(t.element(dialog)).glass);

    // System Back is the same as Go back.
    await t.binding.handlePopRoute();
    await settle(t);
    expect(dialog, findsNothing);
    expect(await _all(t, db.select(db.fuelLogs).get), isEmpty);
    await _save(t, 'Add fill-up');
    await settle(t);

    await t.tap(find.text('Go back'));
    await settle(t);
    expect(await _all(t, db.select(db.fuelLogs).get), isEmpty);

    await _save(t, 'Add fill-up');
    await settle(t);
    await t.tap(find.text('Save anyway'));
    await settle(t);
    expect(await _all(t, db.select(db.fuelLogs).get), hasLength(1));
  });

  for (final (what, button) in [
    ('Insurance', 'Add insurance'),
    ('Road tax', 'Add road tax'),
  ]) {
    _logTest('the same $what twice is questioned, not blocked', (
      t,
      db,
      v,
    ) async {
      Future<int> rows() async => what == 'Insurance'
          ? (await _all(t, db.select(db.insurances).get)).length
          : (await _all(t, db.select(db.roadTaxes).get)).length;

      await _open(t, what);
      await _save(t, button);
      await settle(t);
      expect(find.text('Already logged?'), findsNothing);
      expect(await rows(), 1);

      await _open(t, what);
      await _save(t, button);
      await settle(t);
      expect(find.text('Already logged?'), findsOneWidget);
      await t.tap(find.text('Go back'));
      await settle(t);
      expect(await rows(), 1);

      await _save(t, button);
      await settle(t);
      await t.tap(find.text('Save anyway'));
      await settle(t);
      expect(await rows(), 2);
    });
  }

  test('a yearly or half-yearly renewal is not a repeat', () {
    final ends = [DateTime(2026, 12, 23)];
    expect(sameTerm(DateTime(2027, 12, 23), ends), isNull);
    expect(sameTerm(DateTime(2027, 6, 23), ends), isNull);
    expect(sameTerm(DateTime(2026, 12, 30), ends), ends.single);
  });

  group('odometerDoubt', () {
    final readings = [
      (date: DateTime(2026, 11), km: 47000),
      (date: DateTime(2026, 12), km: 48000),
    ];
    String? doubt(int km, DateTime on) => odometerDoubt(km, on, readings);

    test('readings that fit pass', () {
      expect(doubt(48500, DateTime(2026, 12, 20)), isNull);
      expect(doubt(47500, DateTime(2026, 11, 15)), isNull);
      expect(doubt(46000, DateTime(2026, 10)), isNull);
      // Two entries on one day, logged in the other order.
      expect(doubt(47990, DateTime(2026, 12)), isNull);
      expect(odometerDoubt(48500, DateTime(2026), const []), isNull);
    });

    test('a digit missing, a digit too many, a wrong date', () {
      expect(doubt(4850, DateTime(2026, 12, 20)), contains('lower than'));
      expect(doubt(4850, DateTime(2026, 12)), contains('lower than'));
      expect(
        doubt(485000, DateTime(2026, 12, 20)),
        contains('437,000 km more than the 48,000 km from 1 Dec 2026'),
      );
      expect(doubt(48500, DateTime(2026, 11, 15)), contains('higher than'));
    });

    test('the car figure counts for later days only', () {
      final car = (date: DateTime(2026, 12, 23), km: 48210);
      expect(
        odometerDoubt(4850, DateTime(2026, 12, 23), const [], car: car),
        contains('lower than'),
      );
      expect(
        odometerDoubt(48600, DateTime(2026, 12, 10), const [], car: car),
        isNull,
      );
    });
  });

  group('car odometer', () {
    late AppDatabase db;
    late int car;
    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      car = await db.insertVehicle(
        VehiclesCompanion.insert(
          make: 'Acme',
          model: 'Hatch',
          plate: 'ABC 1234',
          odometerKm: const Value(48210),
        ),
      );
    });
    tearDown(() => db.close());

    Future<int> km() async => (await db.vehicleById(car))!.odometerKm;
    Future<int> fill(int km) => db.insertFuelLog(
      FuelLogsCompanion.insert(
        vehicleId: car,
        date: DateTime(2026, 12, 1),
        odometerKm: km,
        liters: 30,
        pricePerLiter: 2,
        totalCost: 60,
      ),
    );

    test('an older, lower reading leaves it alone', () async {
      await fill(47000);
      expect(await km(), 48210);
    });

    test(
      'visits and tyres move it too; ones without a reading do not',
      () async {
        await db.insertServiceVisit(
          ServiceVisitsCompanion.insert(
            vehicleId: car,
            date: DateTime(2026, 12, 1),
            odometerKm: const Value(48300),
          ),
        );
        expect(await km(), 48300);
        await db.insertServiceVisit(
          ServiceVisitsCompanion.insert(
            vehicleId: car,
            date: DateTime(2026, 12, 2),
          ),
        );
        expect(await km(), 48300);
        await db.insertTyre(
          TyresCompanion.insert(
            vehicleId: car,
            brand: 'Brand A',
            fittingDate: DateTime(2026, 12, 3),
            odometerKm: const Value(48400),
          ),
        );
        expect(await km(), 48400);
      },
    );

    test('correcting or deleting a typo brings it back down', () async {
      await fill(48300);
      final typo = await fill(485000);
      expect(await km(), 485000);
      await db.updateFuelLog(
        typo,
        const FuelLogsCompanion(odometerKm: Value(48500)),
      );
      expect(await km(), 48500);
      await db.deleteFuelLog(typo);
      expect(await km(), 48300);
    });
  });
}

/// One car on a tall phone, with the app running on an in-memory database.
void _logTest(
  String name,
  Future<void> Function(WidgetTester t, AppDatabase db, int vehicle) body, {
  Future<void> Function(AppDatabase db, int vehicle)? before,
}) => testWidgets(name, (t) async {
  t.view.physicalSize = const Size(420, 4000);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final db = AppDatabase(NativeDatabase.memory());
  final v = await addHatch(t, db);
  if (before != null) await t.runAsync(() => before(db, v));
  await pumpApp(t, db);
  await body(t, db, v);
  await unmount(t, db);
});

/// The + button, then [what]; some forms read the car's records first.
Future<void> _open(WidgetTester t, String what) async {
  await openHealthAdd(t, what);
  await settle(t);
}

/// Opens the edit form of one record.
Future<void> _edit(WidgetTester t, String route, int id, int vehicle) async {
  GoRouter.of(t.element(find.byType(Scaffold).first))
      .push('/$route/$id/edit?vehicle=$vehicle');
  await settle(t);
  await settle(t);
}

Future<void> _save(WidgetTester t, String label) =>
    tapVisible(t, find.widgetWithText(FilledButton, label));

Future<int> _tyre(
  AppDatabase db,
  int vehicle,
  String brand,
  DateTime fitted, {
  String wheel = WheelPosition.frontLeft,
  DateTime? replaced,
}) => db.insertTyre(
  TyresCompanion.insert(
    vehicleId: vehicle,
    wheelPosition: Value(wheel),
    brand: brand,
    fittingDate: fitted,
    replacementDate: Value(replaced),
  ),
);

Future<int> _battery(
  AppDatabase db,
  int vehicle,
  String brand,
  DateTime installed,
) => db.insertBattery(
  BatteriesCompanion.insert(
    vehicleId: vehicle,
    brand: brand,
    installedDate: installed,
  ),
);

Tyre _brand(List<Tyre> tyres, String brand) =>
    tyres.singleWhere((t) => t.brand == brand);

/// Sets a date as if picked in the calendar; null clears it.
void _setDate(WidgetTester t, String label, DateTime? to) {
  final field = t.widget<DateField>(
    find.byWidgetPredicate((w) => w is DateField && w.label == label),
  );
  to == null ? field.onCleared!() : field.onChanged(to);
}

Finder _field(String label) => find.widgetWithText(TextFormField, label);

Future<List<T>> _all<T>(WidgetTester t, Future<List<T>> Function() get) async =>
    (await t.runAsync(get))!;
