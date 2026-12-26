import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/backup.dart';
import 'package:mileward/data/database.dart';
import 'package:mileward/data/providers.dart';
import 'package:mileward/features/more/backup_screen.dart';
import 'package:mileward/features/more/currency.dart';
import 'package:mileward/design/units.dart';
import 'package:mileward/features/more/units.dart';
import 'package:mileward/features/reminders/reminder_scheduler.dart';
import 'package:mileward/features/setup/setup_screen.dart';
import 'package:mileward/features/setup/welcome_view.dart';
import 'package:mileward/main.dart';
import 'package:mileward/widgets/form_group.dart';
import 'package:mileward/widgets/quiet_tab_bar.dart';

import 'backup_fixtures.dart';
import 'helpers.dart';

class _Files implements BackupFiles {
  @override
  Future<void> share(String fileName, Uint8List bytes) async {}

  _Files(this.bytes);
  final Uint8List bytes;

  @override
  Future<bool> save(String fileName, Uint8List bytes) async => true;

  @override
  Future<Uint8List?> open() async => bytes;
}

Finder _field(String label) => find.widgetWithText(TextFormField, label);

void main() {
  late AppDatabase db;
  late int asked;

  Future<void> start(
    WidgetTester tester, {
    Size size = const Size(411, 890),
    double text = 1,
    BackupFiles? files,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    db = AppDatabase(NativeDatabase.memory());
    asked = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          askToNotifyProvider.overrideWithValue(() async => asked++),
          if (files != null) backupFilesProvider.overrideWithValue(files),
        ],
        child: const MilewardApp(),
      ),
    );
    await settle(tester);
  }

  Future<void> press(WidgetTester tester, String label) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tester.tap(find.text(label));
    await settle(tester);
    await settle(tester);
  }

  Future<void> enterCar(WidgetTester tester) async {
    await press(tester, 'Get started');
    await tester.enterText(_field('Make'), 'Acme');
    await tester.enterText(_field('Model'), 'Hatch');
    await tester.enterText(_field('Plate number'), 'abc  1234');
  }

  Future<void> setDate(WidgetTester tester, String label, DateTime d) async {
    tester
        .widget<DateField>(
          find.byWidgetPredicate((w) => w is DateField && w.label == label),
        )
        .onChanged(d);
    await tester.pump();
  }

  Future<List<T>> rows<T>(WidgetTester tester, Future<List<T>> Function() q) =>
      tester.runAsync(q).then((r) => r!);

  testWidgets('saves the car with its service, insurance and road tax', (
    tester,
  ) async {
    await start(tester);
    await enterCar(tester);
    await tester.tap(find.text('Hybrid'));
    await press(tester, 'Continue');
    await tester.tap(find.bySemanticsLabel('Blue'));
    await press(tester, 'Continue');

    final today = DateUtils.dateOnly(DateTime.now());
    final serviced = addMonths(today, -2);
    await tester.enterText(_field('Odometer now'), '48210');
    await setDate(tester, 'Date', serviced);
    await tester.enterText(_field('Odometer at that service'), '45000');
    // A gap instead of a reading is caught before moving on.
    await tester.enterText(_field('Odometer when due'), '7000');
    await press(tester, 'Continue');
    expect(find.textContaining('not the gap'), findsOneWidget);
    await press(tester, '7,000 km after the service: 52,000 km');
    expect(
      find.text('7,000 km after this visit, 3,790 km left'),
      findsOneWidget,
    );
    await setDate(tester, 'Due date', addMonths(today, 7));
    await press(tester, 'Continue');

    await setDate(tester, 'Insurance ends', addMonths(today, 5));
    await setDate(tester, 'Road tax ends', addMonths(today, 6));
    expect(await allVehicles(tester, db), isEmpty); // nothing before Finish
    await press(tester, 'Finish');

    final car = (await allVehicles(tester, db)).single;
    expect(car.plate, 'ABC 1234');
    expect(car.fuelType, 'hybrid');
    expect(car.odometerKm, 48210);
    expect(car.paintName, 'Blue');
    final visit = (await rows(tester, db.select(db.serviceVisits).get)).single;
    expect(visit.date, serviced);
    expect(visit.odometerKm, 45000);
    expect((visit.nextDueKm, visit.nextDueDate), (52000, addMonths(today, 7)));
    final cover = (await rows(tester, db.select(db.insurances).get)).single;
    expect(cover.expiryDate, addMonths(today, 5));
    expect(cover.startDate, addMonths(addMonths(today, 5), -12));
    final tax = (await rows(tester, db.select(db.roadTaxes).get)).single;
    expect(tax.expiryDate, addMonths(today, 6));

    expect(asked, 1);
    expect(find.byType(SetupScreen), findsNothing);
    expect(find.text('Hatch'), findsOneWidget);
    expect(find.text('Nothing due yet'), findsNothing);
    await unmount(tester, db);
  });

  testWidgets('a motorcycle starts with its own fuel and road tax', (
    tester,
  ) async {
    await start(tester);
    await press(tester, 'Get started');
    await tester.tap(find.text('Diesel'));
    await tester.pump();
    await tester.tap(find.text('Motorcycle'));
    await tester.pump();
    expect(find.text('Your motorcycle'), findsOneWidget);
    expect(find.text('Diesel'), findsNothing);
    await tester.enterText(_field('Make'), 'Acme');
    await tester.enterText(_field('Model'), 'Scooter');
    await tester.enterText(_field('Plate number'), 'XYZ 15');
    await press(tester, 'Continue');
    await press(tester, 'Continue');
    await press(tester, 'Continue');
    await setDate(tester, 'Road tax ends', addMonths(DateTime.now(), 6));
    await press(tester, 'Finish');

    final bike = (await allVehicles(tester, db)).single;
    expect(bike.vehicleType, 'motorcycle');
    expect(bike.fuelType, 'petrol');
    final tax = (await rows(tester, db.select(db.roadTaxes).get)).single;
    expect(tax.roadTaxType, RoadTaxType.motorcycle);
    await unmount(tester, db);
  });

  testWidgets('a pickup starts on diesel', (tester) async {
    await start(tester);
    await press(tester, 'Get started');
    await tester.tap(find.text('Pickup'));
    await tester.pump();
    expect(find.text('Your pickup'), findsOneWidget);
    await tester.enterText(_field('Make'), 'Acme');
    await tester.enterText(_field('Model'), 'Hauler');
    await tester.enterText(_field('Plate number'), 'ABC 15');
    for (final step in ['Continue', 'Continue', 'Continue', 'Finish']) {
      await press(tester, step);
    }
    final pickup = (await allVehicles(tester, db)).single;
    expect(pickup.vehicleType, 'pickup');
    expect(pickup.fuelType, 'diesel');
    await unmount(tester, db);
  });

  testWidgets('needs only the car, and then asks for nothing', (tester) async {
    await start(tester);
    await enterCar(tester);
    await press(tester, 'Continue');
    await press(tester, 'Continue');
    await press(tester, 'Continue');
    await press(tester, 'Finish');

    expect(await allVehicles(tester, db), hasLength(1));
    expect(await rows(tester, db.select(db.serviceVisits).get), isEmpty);
    expect(await rows(tester, db.select(db.insurances).get), isEmpty);
    expect(await rows(tester, db.select(db.roadTaxes).get), isEmpty);
    expect(asked, 0);
    expect(find.text('Hatch'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('takes the currency from the phone, without asking', (
    tester,
  ) async {
    const channel = MethodChannel('mileward/region');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => 'ID');
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    tester.platformDispatcher.localeTestValue = const Locale('en', 'GB');
    await start(tester);
    await enterCar(tester);
    expect(find.textContaining('rupiah'), findsNothing);
    final scope = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    await press(tester, 'Continue');
    await press(tester, 'Skip');
    await press(tester, 'Skip');
    await press(tester, 'Finish');
    expect(scope.read(currencyProvider).code, 'IDR');
    await unmount(tester, db);
  });

  testWidgets('a phone in the US is set up in miles and gallons', (
    tester,
  ) async {
    const channel = MethodChannel('mileward/region');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => 'US');
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await start(tester);
    await enterCar(tester);
    final scope = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    await press(tester, 'Continue');
    await press(tester, 'Continue');
    await tester.enterText(_field('Odometer now'), '30000');
    await press(tester, 'Continue');
    await press(tester, 'Finish');
    expect(scope.read(unitsProvider), Units.us);
    final car = (await allVehicles(tester, db)).single;
    expect(car.odometerKm, 48280);
    await unmount(tester, db);
  });

  testWidgets('stops at a missing car, and Back keeps what was typed', (
    tester,
  ) async {
    await start(tester);
    await press(tester, 'Get started');
    await press(tester, 'Continue');
    expect(find.text('Enter the make'), findsOneWidget);
    expect(find.text('Your car'), findsOneWidget);

    await tester.enterText(_field('Make'), 'Acme');
    await tester.enterText(_field('Model'), 'Hatch');
    await tester.enterText(_field('Plate number'), 'ABC 1234');
    await press(tester, 'Continue');
    expect(find.text('Colour'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Your car'), findsOneWidget);
    expect(
      tester.widget<TextFormField>(_field('Make')).controller!.text,
      'Acme',
    );

    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(SetupScreen), findsNothing);
    expect(await allVehicles(tester, db), isEmpty);
    await unmount(tester, db);
  });

  testWidgets('a back swipe goes back a step, not out of setup', (
    tester,
  ) async {
    await start(tester);
    await enterCar(tester);
    await press(tester, 'Continue');
    expect(find.text('Colour'), findsOneWidget);

    Future<void> gesture(String method, [double progress = 0]) =>
        tester.binding.defaultBinaryMessenger.handlePlatformMessage(
          'flutter/backgesture',
          const StandardMethodCodec().encodeMethodCall(
            MethodCall(
              method,
              method == 'commitBackGesture'
                  ? null
                  : <String, Object?>{
                      'touchOffset': <double>[5 + 200 * progress, 300],
                      'progress': progress,
                      'swipeEdge': 0,
                    },
            ),
          ),
          (_) {},
        );
    await gesture('startBackGesture');
    await tester.pump();
    await gesture('updateBackGestureProgress', 0.5);
    await tester.pump();
    await gesture('commitBackGesture');
    await settle(tester);
    await settle(tester);
    expect(find.byType(SetupScreen), findsOneWidget);
    expect(find.text('Your car'), findsOneWidget);
    expect(
      tester.widget<TextFormField>(_field('Make')).controller!.text,
      'Acme',
    );
    await unmount(tester, db);
  });

  testWidgets('refuses a service reading that cannot be right', (tester) async {
    await start(tester);
    await enterCar(tester);
    await press(tester, 'Continue');
    await press(tester, 'Continue');
    await tester.enterText(_field('Odometer now'), '48210');
    await tester.enterText(_field('Odometer at that service'), '50000');
    await press(tester, 'Continue');
    expect(find.text('Add the date of the service too'), findsOneWidget);

    await setDate(tester, 'Date', DateUtils.dateOnly(DateTime.now()));
    await press(tester, 'Continue');
    expect(find.text('That is more than the car has now'), findsOneWidget);

    await tester.enterText(_field('Odometer at that service'), '48000');
    await press(tester, 'Continue');
    expect(find.text('Renewals'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('skipping the car opens the app without one', (tester) async {
    await start(tester);
    await press(tester, 'Get started');
    await tester.enterText(_field('Make'), 'Acme');
    await press(tester, 'Skip');
    expect(find.byType(SetupScreen), findsNothing);
    expect(find.byType(WelcomeView), findsNothing);
    expect(find.byType(QuietTabBar), findsOneWidget);
    expect(find.text('Restore a backup'), findsOneWidget);
    expect(await allVehicles(tester, db), isEmpty);

    // And setup is still there when wanted.
    await press(tester, 'Add your vehicle');
    expect(find.byType(SetupScreen), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('the later steps can be skipped', (tester) async {
    await start(tester);
    await enterCar(tester);
    await press(tester, 'Continue');
    await press(tester, 'Skip');
    await press(tester, 'Skip');
    expect(find.text('Renewals'), findsOneWidget);
    await press(tester, 'Skip');
    expect(await allVehicles(tester, db), hasLength(1));
    expect(await rows(tester, db.select(db.serviceVisits).get), isEmpty);
    expect(await rows(tester, db.select(db.insurances).get), isEmpty);
    expect(await rows(tester, db.select(db.roadTaxes).get), isEmpty);
    expect(asked, 0);
    await unmount(tester, db);
  });

  testWidgets('Skip keeps what was entered, but not an impossible reading', (
    tester,
  ) async {
    await start(tester);
    await enterCar(tester);
    await press(tester, 'Continue');
    await press(tester, 'Continue');
    final today = DateUtils.dateOnly(DateTime.now());
    await tester.enterText(_field('Odometer now'), '48210');
    await setDate(tester, 'Date', today);
    await tester.enterText(_field('Odometer at that service'), '50000');
    await press(tester, 'Skip');
    await setDate(tester, 'Insurance ends', addMonths(today, 5));
    await press(tester, 'Skip');

    expect((await allVehicles(tester, db)).single.odometerKm, 48210);
    final visit = (await rows(tester, db.select(db.serviceVisits).get)).single;
    expect(visit.date, today);
    expect(visit.odometerKm, isNull);
    expect(await rows(tester, db.select(db.insurances).get), hasLength(1));
    expect(await rows(tester, db.select(db.roadTaxes).get), isEmpty);
    await unmount(tester, db);
  });

  test('a skipped setup is remembered', () async {
    final folder = await Directory.systemTemp.createTemp('mileward');
    addTearDown(() => folder.delete(recursive: true));
    ProviderContainer open() {
      final c = ProviderContainer(
        overrides: [
          welcomeSkippedProvider.overrideWith(
            () => WelcomeSkipped(() async => folder),
          ),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    final first = open();
    expect(await first.read(welcomeSkippedProvider.future), isFalse);
    await first.read(welcomeSkippedProvider.notifier).skip();
    expect(await open().read(welcomeSkippedProvider.future), isTrue);
  });

  testWidgets('a backup restores onto an empty app without a warning', (
    tester,
  ) async {
    final source = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() => seedEverything(source));
    final json = await tester.runAsync(
      () => exportBackup(source, currency: 'IDR', units: 'uk'),
    );
    await tester.runAsync(source.close);

    await start(
      tester,
      files: _Files(Uint8List.fromList(utf8.encode(jsonEncode(json)))),
    );
    await press(tester, 'Restore a backup');
    expect(find.textContaining('asked to confirm'), findsNothing);
    await press(tester, 'Import backup');
    await settle(tester);
    await settle(tester);
    expect(find.text('Replace all data?'), findsNothing);
    expect(await allVehicles(tester, db), hasLength(2));
    expect(find.byType(BackupScreen), findsNothing);
    final scope = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    expect(scope.read(currencyProvider).code, 'IDR');
    expect(scope.read(unitsProvider), Units.uk);
    await unmount(tester, db);
  });

  for (final (size, text) in const [
    (Size(360, 640), 1.0),
    (Size(411, 890), 1.3),
  ]) {
    testWidgets('fits $size at $text', (tester) async {
      await start(tester, size: size, text: text);
      // Both ways in are on screen without scrolling.
      for (final label in ['Get started', 'Restore a backup']) {
        final box = tester.getRect(find.text(label));
        expect(box.bottom, lessThanOrEqualTo(size.height), reason: label);
        expect(box.top, greaterThan(size.height / 2), reason: label);
      }
      await enterCar(tester);
      await press(tester, 'Continue');
      await press(tester, 'Continue');
      await press(tester, 'Continue');
      await press(tester, 'Finish');
      expect(await allVehicles(tester, db), hasLength(1));
      await unmount(tester, db);
    });
  }
}
