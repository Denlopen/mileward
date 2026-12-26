import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/widgets/grouped.dart';
import 'package:mileward/data/database.dart';
import 'package:mileward/features/more/more_screen.dart';
import 'package:mileward/data/providers.dart';
import 'package:mileward/features/more/backup_screen.dart';
import 'package:mileward/features/more/settings_screen.dart';
import 'package:mileward/features/more/warning_lights_screen.dart';

import 'helpers.dart';

/// Lists are lazy: at the default 800x600 test view, tiles below the fold
/// are never built. Use a tall view so every menu entry exists.
void useTallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Future<void> pumpScreen(
  WidgetTester tester,
  AppDatabase db,
  Widget screen,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: MaterialApp(home: screen),
    ),
  );
  await settle(tester);
}

Future<void> openMoreTab(WidgetTester tester) async {
  // More opens from the ••• on Home.
  await tester.tap(find.byTooltip('More'));
  await settle(tester);
}

void main() {
  testWidgets('More screen lists vehicles and all menu entries', (
    tester,
  ) async {
    useTallView(tester);
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);
    await openMoreTab(tester);

    // Home stays mounted underneath, so look on the More page only.
    Finder onMore(String text) =>
        find.descendant(of: find.byType(MoreScreen), matching: find.text(text));
    expect(onMore('More'), findsOneWidget);
    expect(onMore('Acme Hatch'), findsOneWidget);
    expect(onMore('ABC 1234'), findsOneWidget);
    for (final label in [
      'Add vehicle',
      'Insights',
      'Warning-light guide',
      'Backup & restore',
      'About',
    ]) {
      expect(onMore(label), findsOneWidget, reason: label);
    }
    // The tabs aren't repeated as menu entries.
    for (final label in ['Fuel log', 'Service & repairs', 'Road tax']) {
      expect(onMore(label), findsNothing, reason: label);
    }

    await unmount(tester, db);
  });

  testWidgets('More screen asks for a vehicle when there are none', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    await pumpScreen(tester, db, const MoreScreen());

    expect(find.text('Add a vehicle first'), findsOneWidget);
    expect(find.text('Acme Hatch'), findsNothing);

    await unmount(tester, db);
  });

  testWidgets('Tapping a vehicle tile switches the active vehicle', (
    tester,
  ) async {
    useTallView(tester);
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await tester.runAsync(
      () => db
          .into(db.vehicles)
          .insert(
            VehiclesCompanion.insert(
              make: 'Acme',
              model: 'Saloon',
              plate: 'DEF 5678',
            ),
          ),
    );

    await pumpApp(tester, db);
    await openMoreTab(tester);

    final saloonTile = find.ancestor(
      of: find.text('Acme Saloon'),
      matching: find.byType(GroupedTile),
    );
    expect(
      find.descendant(
        of: saloonTile,
        matching: find.byIcon(Icons.check_rounded),
      ),
      findsNothing,
    );

    await tester.tap(find.text('Acme Saloon'));
    await settle(tester);

    expect(
      find.descendant(
        of: saloonTile,
        matching: find.byIcon(Icons.check_rounded),
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);

    await unmount(tester, db);
  });

  testWidgets('Warning-light guide lists the common lights', (tester) async {
    useTallView(tester);
    final db = AppDatabase(NativeDatabase.memory());
    await pumpScreen(tester, db, const WarningLightsScreen());

    expect(find.text('Warning lights'), findsOneWidget);
    for (final heading in [
      'STOP SAFELY',
      'GET IT CHECKED SOON',
      'GOOD TO KNOW',
    ]) {
      expect(find.text(heading), findsOneWidget, reason: heading);
    }
    for (final name in [
      'Check engine',
      'Oil pressure',
      'Battery / Charging',
      'Engine temperature',
      'Tyre pressure',
    ]) {
      expect(find.text(name), findsOneWidget, reason: name);
    }

    await unmount(tester, db);
  });

  testWidgets('a motorcycle is spared the lights only cars have', (
    tester,
  ) async {
    useTallView(tester);
    final db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(
      () => db.insertVehicle(
        VehiclesCompanion.insert(
          make: 'Acme',
          model: 'Scooter',
          plate: 'XYZ 15',
          vehicleType: const Value('motorcycle'),
        ),
      ),
    );
    await pumpScreen(tester, db, const WarningLightsScreen());
    expect(find.text('ABS'), findsOneWidget);
    expect(find.text('Oil pressure'), findsOneWidget);
    for (final name in ['Airbag', 'Seat belt', 'Brake system']) {
      expect(find.text(name), findsNothing, reason: name);
    }
    await unmount(tester, db);
  });

  testWidgets('Backup screen shows export and import actions', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    await pumpScreen(tester, db, const BackupScreen());

    expect(find.text('Backup & restore'), findsOneWidget);
    expect(find.text('Share backup'), findsOneWidget);
    expect(find.text('Export backup'), findsOneWidget);
    expect(find.text('Import backup'), findsOneWidget);

    await unmount(tester, db);
  });

  testWidgets('About screen shows version, license and privacy', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    await pumpScreen(tester, db, const SettingsScreen());

    expect(find.text('About'), findsOneWidget);
    expect(find.textContaining('(AGPL-3.0-or-later)'), findsOneWidget);
    expect(
      find.textContaining('Everything stays on this device'),
      findsOneWidget,
    );
    final version = RegExp(
      r'^version: ([\d.]+)',
      multiLine: true,
    ).firstMatch(File('pubspec.yaml').readAsStringSync())![1];
    expect(find.text('v$version'), findsOneWidget);
    expect(find.textContaining('open-source logbook'), findsOneWidget);

    await unmount(tester, db);
  });
}
