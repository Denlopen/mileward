import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/data/odometer_box.dart';
import 'package:mileward/data/providers.dart';
import 'package:mileward/features/fuel/odometer_scan_screen.dart';
import 'package:mileward/features/fuel/photo_source.dart';
import 'package:mileward/main.dart';

import 'helpers.dart';

/// Text whose middle is at [x], [y] in the photo.
Map<String, Object> at(double x, double y, String text) => {
  'text': text,
  'sure': 0.95,
  'left': x - 0.1,
  'top': y - 0.03,
  'right': x + 0.1,
  'bottom': y + 0.03,
};

final _photo = find.byKey(const Key('odometer-photo'));
final _closeUp = find.byKey(const Key('odometer-close-up'));
final _use = find.widgetWithText(FilledButton, 'Use this reading');

String _shown(WidgetTester tester) => tester
    .widget<TextField>(
      find.descendant(
        of: find.byType(OdometerScanScreen),
        matching: find.byType(TextField),
      ),
    )
    .controller!
    .text;

String _onForm(WidgetTester tester, [String label = 'Odometer']) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.widgetWithText(TextFormField, label),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

/// The point at [x], [y] of the photo, in fractions.
Offset _spot(WidgetTester tester, double x, double y) {
  final r = tester.getRect(_photo);
  return Offset(r.left + x * r.width, r.top + y * r.height);
}

Future<void> _drag(WidgetTester tester, Offset from, Offset to) async {
  final finger = await tester.startGesture(from);
  await finger.moveTo(Offset.lerp(from, to, 0.5)!);
  await finger.moveTo(to);
  await finger.up();
  await tester.pump();
}

Future<void> _add(WidgetTester tester, String what) async {
  await tester.tap(find.byIcon(Icons.local_gas_station_outlined));
  await settle(tester);
  await openHealthAdd(tester, what);
}

void main() {
  /// Opens the scan of a dashboard showing [text], for a car at 48,210 km,
  /// from the form [open] opens or a new fill-up. [text] null is a photo that can't be read.
  void scanTest(
    String name,
    List<Map<String, Object>>? text,
    Future<void> Function(WidgetTester, AppDatabase, int car, File photo)
    body, {
    Rect? box,
    Future<void> Function(WidgetTester)? open,
  }) => testWidgets(name, (tester) async {
    const channel = MethodChannel('mileward/dashboard');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => text ?? (throw PlatformException(code: 'unreadable')),
    );
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    final photo = (await tester.runAsync(() async {
      final dir = await Directory.systemTemp.createTemp('mileward');
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawColor(Colors.black, BlendMode.src);
      final image = await recorder.endRecording().toImage(400, 300);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      return File('${dir.path}/d.png').writeAsBytes(png!.buffer.asUint8List());
    }))!;
    addTearDown(() => photo.parent.deleteSync(recursive: true));

    final db = AppDatabase(NativeDatabase.memory());
    final car = await addHatch(tester, db);
    if (box != null) {
      await tester.runAsync(() => db.saveOdometerBox(car, box));
    }
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          photoPickerProvider.overrideWithValue(
            ({required camera}) async => photo.path,
          ),
        ],
        child: const MilewardApp(),
      ),
    );
    await settle(tester);
    await (open ?? (t) => _add(t, 'Fill-up'))(tester);
    await settle(tester); // some forms load the car's records first
    // Where the photo's copy is looked for when it is deleted.
    const paths = MethodChannel('plugins.flutter.io/path_provider');
    messenger.setMockMethodCallHandler(paths, (_) async => '/nowhere');
    addTearDown(() => messenger.setMockMethodCallHandler(paths, null));
    // The size of a phone.
    tester.view.physicalSize = const Size(400, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pump();
    await tapVisible(tester, find.byKey(const Key('scan-odometer')));
    expect(find.textContaining('show ODO and not TRIP'), findsOneWidget);
    await tester.tap(find.text('Choose from photos'));
    await settle(tester);
    await settle(tester);
    expect(find.byType(OdometerScanScreen), findsOneWidget);
    // Opening the photo takes real time.
    for (var i = 0; i < 50 && _photo.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    expect(_photo, findsOneWidget);

    await body(tester, db, car, photo);
    await unmount(tester, db);
  });

  final dash = [at(0.5, 0.3, '120'), at(0.5, 0.8, '48650 km')];
  final around = Rect.fromLTRB(0.35, 0.74, 0.65, 0.86);

  Future<Rect?> kept(WidgetTester tester, AppDatabase db) async =>
      readOdometerBox((await allVehicles(tester, db)).single.odometerBox);

  scanTest('the first scan: tap the number, check it, use it', dash, (
    tester,
    db,
    car,
    photo,
  ) async {
    // Nothing is chosen for the user.
    expect(_shown(tester), isEmpty);
    expect(tester.widget<FilledButton>(_use).onPressed, isNull);
    expect(find.textContaining('Tap the odometer'), findsOneWidget);
    expect(_closeUp, findsNothing);

    await tester.tapAt(_spot(tester, 0.5, 0.8));
    await tester.pump();
    expect(_shown(tester), '48650');
    expect(_closeUp, findsOneWidget);
    expect(await kept(tester, db), isNull);

    await tester.tap(_use);
    await settle(tester);
    expect(find.byType(OdometerScanScreen), findsNothing);
    expect(_onForm(tester), '48650');
    final box = (await kept(tester, db))!;
    expect(box.contains(const Offset(0.5, 0.8)), isTrue);
    expect(box.contains(const Offset(0.5, 0.3)), isFalse);
    // The photo isn't kept, and the fill-up isn't saved yet.
    expect(photo.existsSync(), isFalse);
    expect(await tester.runAsync(() => db.select(db.fuelLogs).get()), isEmpty);
  });

  scanTest('a box can be drawn by hand', dash, (tester, db, car, photo) async {
    await _drag(tester, _spot(tester, 0.3, 0.7), _spot(tester, 0.7, 0.9));
    expect(_shown(tester), '48650');
    await tester.tap(_use);
    await settle(tester);
    final box = (await kept(tester, db))!;
    expect(box.left, closeTo(0.3, 0.01));
    expect(box.bottom, closeTo(0.9, 0.01));
  });

  scanTest('the next scan starts with the box and the number', dash, (
    tester,
    db,
    car,
    photo,
  ) async {
    expect(_shown(tester), '48650');
    expect(find.textContaining('Check every digit'), findsOneWidget);
    // Backing out changes nothing.
    await tester.pageBack();
    await settle(tester);
    expect(_onForm(tester), isEmpty);
    expect(photo.existsSync(), isFalse);
  }, box: around);

  scanTest('moving the box reads what is under it', dash, (
    tester,
    db,
    car,
    photo,
  ) async {
    expect(_shown(tester), isEmpty);
    expect(find.textContaining('No number found in the box'), findsOneWidget);
    // From the middle of the box: it moves and keeps its size.
    await _drag(tester, _spot(tester, 0.5, 0.56), _spot(tester, 0.5, 0.8));
    expect(_shown(tester), '48650');
    await tester.tap(_use);
    await settle(tester);
    final box = (await kept(tester, db))!;
    expect(box.width, closeTo(0.3, 0.01));
    expect(box.height, closeTo(0.12, 0.01));
    expect(box.center.dy, closeTo(0.8, 0.01));
  }, box: const Rect.fromLTRB(0.35, 0.5, 0.65, 0.62));

  scanTest('a corner makes the box larger', dash, (
    tester,
    db,
    car,
    photo,
  ) async {
    await _drag(tester, _spot(tester, 0.65, 0.86), _spot(tester, 0.85, 0.95));
    await tester.tap(_use);
    await settle(tester);
    final box = (await kept(tester, db))!;
    expect(box.left, closeTo(0.35, 0.01));
    expect(box.top, closeTo(0.74, 0.01));
    expect(box.right, closeTo(0.85, 0.01));
    expect(box.bottom, closeTo(0.95, 0.01));
  }, box: around);

  scanTest(
    'a number lower than the last reading is pointed out',
    [at(0.5, 0.8, '4865')],
    (tester, db, car, photo) async {
      expect(_shown(tester), '4865');
      expect(find.textContaining('4,865 km is lower than'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, '48650');
      await tester.pump();
      expect(find.textContaining('is lower than'), findsNothing);
      await tester.tap(_use);
      await settle(tester);
      expect(_onForm(tester), '48650');
    },
    box: around,
  );

  scanTest(
    'the full number is offered when a last digit was dropped',
    [at(0.5, 0.8, '486503')],
    (tester, db, car, photo) async {
      expect(_shown(tester), '48650');
      await tester.tap(find.text('Use 486503 instead'));
      await tester.pump();
      expect(_shown(tester), '486503');
      expect(find.text('Use 48650 instead'), findsOneWidget);
    },
    box: around,
  );

  scanTest('the photo stays put, and marks on the dial are not offered', dash, (
    tester,
    db,
    car,
    photo,
  ) async {
    final before = tester.getRect(_photo);
    await _drag(tester, _spot(tester, 0.2, 0.1), _spot(tester, 0.9, 0.95));
    expect(_shown(tester), '48650');
    expect(find.byType(ActionChip), findsNothing);
    expect(tester.getRect(_photo), before);
    await _drag(tester, _spot(tester, 0.02, 0.4), _spot(tester, 0.15, 0.6));
    expect(find.textContaining('No number found in the box'), findsOneWidget);
    expect(tester.getRect(_photo), before);
    expect(_shown(tester), isEmpty);
  });

  scanTest('a photo that cannot be read still lets you type', null, (
    tester,
    db,
    car,
    photo,
  ) async {
    expect(find.textContaining("Couldn't read this photo"), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '48700');
    await tester.pump();
    await tester.tap(_use);
    await settle(tester);
    expect(_onForm(tester), '48700');
    expect(await kept(tester, db), isNull);
  });

  for (final (what, label) in [
    ('Service or repair', 'Odometer (optional)'),
    ('Tyre', 'Odometer at fitting (optional)'),
  ]) {
    scanTest(
      '$what: the number goes in the form, the box is shared',
      dash,
      (tester, db, car, photo) async {
        expect(_shown(tester), '48650');
        // Another box, for the next scan from any form. Drawn from well clear
        // of the old one's corners, which would resize it.
        await _drag(tester, _spot(tester, 0.1, 0.5), _spot(tester, 0.8, 0.95));
        expect(_shown(tester), '48650');
        await tester.tap(_use);
        await settle(tester);
        expect(_onForm(tester, label), '48650');
        expect((await kept(tester, db))!.left, closeTo(0.1, 0.01));
      },
      box: around,
      open: (t) => _add(t, what),
    );
  }

  scanTest(
    'editing a vehicle: a number below its own is pointed out',
    [at(0.5, 0.8, '47000')],
    (tester, db, car, photo) async {
      expect(find.textContaining('lower than the 48,210 km'), findsOneWidget);
      await tester.tap(_use);
      await settle(tester);
      expect(_onForm(tester), '47000');
      // Not saved until the form is.
      expect((await allVehicles(tester, db)).single.odometerKm, 48210);
    },
    box: around,
    open: (t) => openCarEdit(t, 'Hatch'),
  );

  scanTest(
    'a new vehicle is saved with its number and box',
    dash,
    (tester, db, car, photo) async {
      // Another vehicle's box and readings are not used.
      expect(_shown(tester), isEmpty);
      await tester.tapAt(_spot(tester, 0.5, 0.8));
      await tester.pump();
      expect(_shown(tester), '48650');
      await tester.tap(_use);
      await settle(tester);
      expect(_onForm(tester), '48650');

      Finder field(String label) => find.widgetWithText(TextFormField, label);
      await tester.enterText(field('Make'), 'Acme');
      await tester.enterText(field('Model'), 'Sedan');
      await tester.enterText(field('Plate number'), 'XYZ 99');
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Add vehicle'),
      );
      final cars = await allVehicles(tester, db);
      expect(cars, hasLength(2));
      final added = cars.firstWhere((v) => v.model == 'Sedan');
      expect(added.odometerKm, 48650);
      expect(
        readOdometerBox(added.odometerBox)!.contains(const Offset(0.5, 0.8)),
        isTrue,
      );
      final other = cars.firstWhere((v) => v.model == 'Hatch');
      expect(readOdometerBox(other.odometerBox)!.top, closeTo(0.1, 0.001));
    },
    box: const Rect.fromLTRB(0.1, 0.1, 0.2, 0.2),
    open: (tester) async {
      await tester.tap(find.byTooltip('More'));
      await settle(tester);
      await tester.tap(find.text('Add vehicle'));
      await settle(tester);
    },
  );
}
