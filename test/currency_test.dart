import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/design/currency.dart';
import 'package:mileward/features/fuel/fuel_form_logic.dart';
import 'package:mileward/features/fuel/receipt_parser.dart';
import 'package:mileward/features/more/currency.dart';
import 'package:mileward/features/more/more_screen.dart';
import 'package:mileward/features/service/service_form_logic.dart';

import 'helpers.dart';

final _rupiah = Currency.byCode('IDR')!;
const _ringgit = Currency.ringgit;

void main() {
  test('amounts are written the way each currency is', () {
    expect(_ringgit.text(0), 'RM 0.00');
    expect(_ringgit.text(1234567.891), 'RM 1,234,567.89');
    expect(_rupiah.text(1250000), 'Rp 1.250.000');
    expect(Currency.byCode('JPY')!.text(1250), '¥ 1,250');
    expect(_ringgit.perKm(0.154), '0.15');
    expect(_rupiah.perKm(812.4), '812');
    expect(Currency.byCode('JPY')!.perKm(12.44), '12.4');
  });

  test('amounts are read the way people type them', () {
    expect(_ringgit.parse('2.05'), 2.05);
    expect(_ringgit.parse('2,05'), 2.05);
    expect(_ringgit.parse('1,200'), 1200);
    expect(_ringgit.parse('1,200.50'), 1200.5);
    expect(_ringgit.parse('1,2,3'), isNull);
    expect(_ringgit.parse(''), isNull);
    // A thousand times out if a dot were read as decimals.
    expect(_rupiah.parse('10000'), 10000);
    expect(_rupiah.parse('10.000'), 10000);
    expect(_rupiah.parse('1,250,000'), 1250000);
    expect(_rupiah.parse('12.5'), isNull);
    expect(_rupiah.parse('-5'), isNull);
  });

  test('what a form shows is read back as the same amount', () {
    for (final c in Currency.all) {
      for (final v in [c.litre, 1250.0, 1250000.0, 2.05]) {
        expect(c.parse(c.edit(v)), v, reason: '${c.code} $v');
        expect(c.parse(c.editPrice(v)), v, reason: '${c.code} price $v');
      }
      expect(validatePrice(c.edit(c.litre), c), isNull, reason: c.code);
    }
    expect(_ringgit.parse(_ringgit.editPrice(2.0512)), 2.0512);
    expect(_ringgit.editPrice(2.1), '2.10');
    expect(Currency.byCode('EUR')!.editPrice(1.659), '1.659');
  });

  test('a price from another currency looks wrong', () {
    expect(validatePrice('10000', _rupiah), isNull);
    expect(validatePrice('10000', _ringgit), 'That looks too high');
    expect(validatePrice('2', _rupiah), 'That looks too low');
    expect(validatePrice('12.5', _rupiah), contains('whole amount'));
  });

  test('every code is there once, and regions lead to one currency', () {
    final codes = [for (final c in Currency.all) c.code];
    expect(codes.toSet(), hasLength(codes.length));
    expect(codes, hasLength(154));
    final regions = [for (final c in Currency.all) ...c.regions];
    expect(regions.toSet(), hasLength(regions.length));
  });

  test('the first guess is where the phone is, then its language', () {
    String guess(String? zone, String? language) =>
        Currency.guess(zone: zone, language: language).code;
    expect(guess('MY', 'GB'), 'MYR');
    expect(guess('ID', 'US'), 'IDR');
    expect(guess('US', 'US'), 'USD');
    // No country in the zone, or one without a currency.
    expect(guess(null, 'ID'), 'IDR');
    expect(guess('AQ', 'GB'), 'GBP');
    expect(guess(null, 'US'), 'MYR');
    expect(guess(null, null), 'MYR');
  });

  test('dinars keep their three decimals', () {
    final kuwait = Currency.byCode('KWD')!;
    expect(kuwait.text(3.4), 'KWD 3.400');
    expect(kuwait.editPrice(0.085), '0.085');
    // Not eighty-five.
    expect(kuwait.parse('0,085'), 0.085);
    expect(kuwait.parse('1,250'), 1250);
  });

  test('a cost of 1.250 is asked about, not saved as 1.25', () {
    final real = Currency.byCode('BRL')!;
    expect(validateCost('1.250', real), 'Write 1250 without the dot');
    expect(validateDiscount('1.250', real), 'Write 1250 without the dot');
    expect(validateCost('1250,50', real), isNull);
    // As a price per litre it is a real one.
    expect(validatePrice('1.659', Currency.byCode('EUR')!), isNull);
    expect(validateCost('1.250', _rupiah), isNull);
    expect(validateCost('1.250', Currency.byCode('KWD')!), isNull);
  });

  test('finds a currency by name, code, symbol or country', () {
    String first(String q) => Currency.search(q).first.$1.code;
    expect(first('rup'), 'INR');
    expect(first('rupiah'), 'IDR');
    expect(first('idr'), 'IDR');
    expect(first('Rp'), 'IDR');
    expect(first('indones'), 'IDR');
    expect(first('RM'), 'MYR');
    expect(first('€'), 'EUR');
    expect(first('usd'), 'USD');
    expect(first(' united  kingdom '), 'GBP');
    expect(first('us dollar'), 'USD');
    expect(Currency.search('germany').single, (
      Currency.byCode('EUR'),
      'Germany',
    ));
    // Without the accents.
    expect(first('cordoba'), 'NIO');
    expect(first('zloty'), 'PLN');
    expect(first('cote divoire'), 'XOF');
    expect(Currency.search('qqq'), isEmpty);
    expect(Currency.search(' '), hasLength(Currency.all.length));
  });

  testWidgets('the drawer searches as you type', (tester) async {
    Currency? picked;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async =>
                  picked = await pickCurrency(context, _ringgit),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Malaysian ringgit'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'nowhere');
    await tester.pumpAndSettle();
    expect(find.text('No currency found for “nowhere”.'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear'));
    await tester.pumpAndSettle();
    expect(find.text('Malaysian ringgit'), findsOneWidget);

    // The keyboard is up: the results must stay above it.
    tester.view.viewInsets = const FakeViewPadding(bottom: 600);
    addTearDown(tester.view.reset);
    await tester.enterText(find.byType(TextField), 'germany');
    await tester.pumpAndSettle();
    expect(find.text('EUR · Germany'), findsOneWidget);
    expect(tester.getBottomLeft(find.text('EUR · Germany')).dy, lessThan(400));
    await tester.tap(find.text('Euro'));
    await tester.pumpAndSettle();
    expect(picked?.code, 'EUR');
    expect(tester.takeException(), isNull);
  });

  test('reads a rupiah receipt', () {
    for (final (price, total) in [
      ('10.000', '200.000'),
      ('Rp. 10,000', 'Rp. 200,000'),
      ('10000', '200000'),
    ]) {
      final r = parseFuelReceipt(
        'PERTAMINA\nVolume : (L) 20,00\nHarga/Liter : $price\n'
        'Total Harga : $total\nTUNAI 250.000',
        now: DateTime(2026, 12, 23),
        money: _rupiah,
      );
      expect((r.liters, r.pricePerLiter, r.total), (20, 10000, 200000));
      expect(r.station, 'Pertamina');
    }
  });

  test('the choice is remembered', () async {
    final folder = Directory.systemTemp.createTempSync('currency');
    addTearDown(() => folder.deleteSync(recursive: true));
    ProviderContainer open() {
      final c = ProviderContainer(
        overrides: [
          currencyChoiceProvider.overrideWith(
            () => CurrencyChoice(() async => folder),
          ),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    final first = open();
    expect(await first.read(currencyChoiceProvider.future), isNull);
    expect(first.read(currencyProvider), _ringgit);
    await first.read(currencyChoiceProvider.notifier).choose(_rupiah);
    expect(await open().read(currencyChoiceProvider.future), _rupiah);
  });

  testWidgets('changing it says amounts are not converted, then shows them', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final v = await addHatch(tester, db);
    await tester.runAsync(
      () => db.insertServiceVisit(
        ServiceVisitsCompanion.insert(
          vehicleId: v,
          date: DateTime(2026, 3),
          cost: const Value(1250000),
        ),
      ),
    );
    await pumpApp(tester, db);

    Future<void> pick(String name) async {
      await tapVisible(
        tester,
        find.descendant(
          of: find.byType(MoreScreen),
          matching: find.text('Currency'),
        ),
      );
      await settle(tester);
      await tapVisible(tester, find.text(name));
      await settle(tester);
      await settle(tester);
    }

    await tester.tap(find.byTooltip('More'));
    await settle(tester);
    await pick('Indonesian rupiah');
    expect(find.textContaining('RM 50.00 will show as Rp 50.'), findsOneWidget);
    await tapVisible(tester, find.text('Cancel'));
    await settle(tester);
    final scope = ProviderScope.containerOf(
      tester.element(find.byType(MoreScreen)),
    );
    expect(scope.read(currencyProvider), _ringgit);

    await pick('Indonesian rupiah');
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Change'));
    await settle(tester);
    expect(scope.read(currencyProvider), _rupiah);

    await tester.binding.handlePopRoute();
    await settle(tester);
    await settle(tester);
    await tester.tap(find.byTooltip('History'));
    await settle(tester);
    expect(find.text('Rp 1.250.000', findRichText: true), findsWidgets);
    expect(find.textContaining('RM', findRichText: true), findsNothing);
    expect(tester.takeException(), isNull);
    await unmount(tester, db);
  });
}
