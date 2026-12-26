import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/data/providers.dart';
import 'package:mileward/features/fuel/fuel_form_screen.dart';
import 'package:mileward/features/tour/tab_hints.dart';
import 'package:mileward/features/tour/tour.dart';
import 'package:mileward/main.dart';
import 'package:mileward/widgets/quiet_tab_bar.dart';

import 'helpers.dart';

void main() {
  late Directory folder;
  setUp(() => folder = Directory.systemTemp.createTempSync('hints'));
  tearDown(() => folder.deleteSync(recursive: true));

  Future<void> start(
    WidgetTester tester,
    AppDatabase db, {
    bool tour = false,
    Size size = const Size(411, 890),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (!tour) File('${folder.path}/tour_seen').createSync();
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          databaseProvider.overrideWithValue(db),
          tourProvider.overrideWith(() => Tour(() async => folder)),
          tabHintsProvider.overrideWith(() => TabHints(() async => folder)),
        ],
        child: const MilewardApp(),
      ),
    );
    await settle(tester);
    await settle(tester);
  }

  Future<void> addRecords(WidgetTester tester, AppDatabase db, int car) =>
      tester.runAsync(() async {
        await db.insertServiceVisit(
          ServiceVisitsCompanion.insert(
            vehicleId: car,
            date: DateTime(2026, 3),
            odometerKm: const Value(48000),
          ),
        );
        await db.insertFuelLog(
          FuelLogsCompanion.insert(
            vehicleId: car,
            date: DateTime(2026, 3),
            odometerKm: 48000,
            liters: 40,
            pricePerLiter: 2,
            totalCost: 80,
          ),
        );
        await db
            .into(db.tyres)
            .insert(
              TyresCompanion.insert(
                vehicleId: car,
                wheelPosition: const Value(WheelPosition.frontLeft),
                brand: 'Brand A',
                fittingDate: DateTime(2026),
              ),
            );
      });

  Finder note(TabHint h) => find.text(h.text);
  void none() {
    for (final h in TabHint.values) {
      expect(note(h), findsNothing, reason: h.name);
    }
  }

  Future<void> open(WidgetTester tester, String tab) async {
    await tester.tap(find.byTooltip(tab));
    await settle(tester);
    await settle(tester);
  }

  const tabs = {
    'History': TabHint.history,
    'Fuel': TabHint.fuel,
    'Health': TabHint.health,
  };

  testWidgets('each tab has its hint once, and it leaves by itself', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    await addRecords(tester, db, await addHatch(tester, db));
    await start(tester, db);
    none();
    for (final MapEntry(key: tab, value: hint) in tabs.entries) {
      await open(tester, tab);
      expect(note(hint), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await settle(tester);
      expect(note(hint), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await settle(tester);
      none();
    }
    for (final tab in ['Home', ...tabs.keys]) {
      await open(tester, tab);
      none();
    }
    await start(tester, db);
    await open(tester, 'Fuel');
    none();
    await unmount(tester, db);
  });

  testWidgets('a touch sends it away, and the page under it still works', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    await addRecords(tester, db, await addHatch(tester, db));
    await start(tester, db);
    await open(tester, 'History');
    await tester.tap(note(TabHint.history));
    await settle(tester);
    none();

    await open(tester, 'Fuel');
    expect(note(TabHint.fuel), findsOneWidget);
    await tester.tap(find.text('Fill-up'));
    await settle(tester);
    await settle(tester);
    expect(find.byType(FuelFormScreen), findsOneWidget);
    expect(find.text('Save changes'), findsOneWidget);
    none();
    await unmount(tester, db);
  });

  testWidgets('passing through a tab keeps its hint for next time', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    await addRecords(tester, db, await addHatch(tester, db));
    await start(tester, db);
    await open(tester, 'History');
    expect(note(TabHint.history), findsOneWidget);
    await open(tester, 'Home');
    none();
    await open(tester, 'History');
    expect(note(TabHint.history), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('an empty tab has none until something is logged', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final car = await addHatch(tester, db);
    await start(tester, db);
    for (final tab in tabs.keys) {
      await open(tester, tab);
      none();
    }
    await addRecords(tester, db, car);
    await settle(tester);
    await settle(tester);
    expect(note(TabHint.health), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('Show the tour brings the hints back too', (tester) async {
    File('${folder.path}/hints_seen')
        .writeAsStringSync(TabHint.values.map((h) => h.name).join('\n'));
    final db = AppDatabase(NativeDatabase.memory());
    await addRecords(tester, db, await addHatch(tester, db));
    await start(tester, db);
    await open(tester, 'Fuel');
    none();
    await open(tester, 'Home');
    await tester.tap(find.byTooltip('More'));
    await settle(tester);
    await tester.tap(find.text('Show the tour'));
    await settle(tester);
    await settle(tester);
    none();
    for (final s in TourStop.values) {
      await tester.tap(find.text(s == TourStop.values.last ? 'Done' : 'Next'));
      await settle(tester);
    }
    await open(tester, 'Fuel');
    expect(note(TabHint.fuel), findsOneWidget);
    await unmount(tester, db);
  });

  for (final (how, stops) in const [('Skip', 0), ('Skip', 2), ('Back', 0)]) {
    testWidgets('$how after $stops stops leaves the hints out too', (
      tester,
    ) async {
      final db = AppDatabase(NativeDatabase.memory());
      await addRecords(tester, db, await addHatch(tester, db));
      await start(tester, db, tour: true);
      for (var i = 0; i < stops; i++) {
        await tester.tap(find.text('Next'));
        await settle(tester);
      }
      expect(find.text('Skip'), findsOneWidget);
      if (how == 'Skip') {
        await tester.tap(find.text('Skip'));
      } else {
        await tester.binding.handlePopRoute();
      }
      await settle(tester);
      expect(find.text('Skip'), findsNothing);
      for (final tab in tabs.keys) {
        await open(tester, tab);
        none();
      }
      // Nor on the next start.
      await start(tester, db);
      for (final tab in tabs.keys) {
        await open(tester, tab);
        none();
      }
      await unmount(tester, db);
    });
  }

  for (final (size, text) in const [
    (Size(411, 890), 1.0),
    (Size(411, 890), 1.3),
    (Size(360, 640), 1.0),
  ]) {
    testWidgets('sits clear of the tab bar: $size at $text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = text;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final db = AppDatabase(NativeDatabase.memory());
      await addRecords(tester, db, await addHatch(tester, db));
      await start(tester, db, size: size);
      for (final MapEntry(key: tab, value: hint) in tabs.entries) {
        await open(tester, tab);
        final at = tester.getRect(
          find
              .ancestor(of: note(hint), matching: find.byType(BackdropFilter))
              .first,
        );
        final bar = tester.getRect(
          find
              .descendant(
                of: find.byType(QuietTabBar),
                matching: find.byType(Material),
              )
              .first,
        );
        expect((Offset.zero & size).intersect(at), at);
        expect(bar.top - at.bottom, closeTo(12, 1), reason: tab);
      }
      expect(tester.takeException(), isNull);
      await unmount(tester, db);
    });
  }
}
