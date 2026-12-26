import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/backup.dart';
import 'package:mileward/data/database.dart';
import 'package:mileward/data/providers.dart';
import 'package:mileward/features/more/backup_screen.dart';

import 'backup_fixtures.dart';
import 'helpers.dart';

/// Stands in for the system file picker.
class FakeBackupFiles implements BackupFiles {
  FakeBackupFiles({this.toOpen, this.cancelSave = false});

  Uint8List? toOpen;
  bool cancelSave;
  String? savedName;
  Uint8List? savedBytes;
  String? sharedName;
  Uint8List? sharedBytes;
  bool failShare = false;

  @override
  Future<bool> save(String fileName, Uint8List bytes) async {
    if (cancelSave) return false;
    savedName = fileName;
    savedBytes = bytes;
    return true;
  }

  @override
  Future<void> share(String fileName, Uint8List bytes) async {
    if (failShare) throw Exception('no room');
    sharedName = fileName;
    sharedBytes = bytes;
  }

  @override
  Future<Uint8List?> open() async => toOpen;
}

Future<void> pumpBackup(
  WidgetTester tester,
  AppDatabase db,
  BackupFiles files,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        backupFilesProvider.overrideWithValue(files),
      ],
      child: const MaterialApp(home: BackupScreen()),
    ),
  );
  await settle(tester);
}

/// Drift works outside the fake clock; give it real time a few times.
Future<void> settleDb(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await settle(tester);
  }
}

Future<List<String>> plates(WidgetTester tester, AppDatabase db) async =>
    (await tester.runAsync(() => db.select(db.vehicles).get()))!
        .map((v) => v.plate)
        .toList();

Uint8List encode(Object json) =>
    Uint8List.fromList(utf8.encode(jsonEncode(json)));

void main() {
  testWidgets('export hands the full backup to the file picker', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() => seedEverything(db));
    final files = FakeBackupFiles();
    await pumpBackup(tester, db, files);

    await tester.tap(find.text('Export backup'));
    await settleDb(tester);

    expect(files.savedName, startsWith('mileward-backup-'));
    expect(files.savedName, endsWith('.json'));
    expect(find.text('Backup saved.'), findsOneWidget);

    // What was saved restores into an empty database.
    final other = AppDatabase(NativeDatabase.memory());
    final counts = (await tester.runAsync(
      () => restoreBackup(other, jsonDecode(utf8.decode(files.savedBytes!))),
    ))!;
    expect(counts['vehicles'], 2);
    await tester.runAsync(other.close);

    await unmount(tester, db);
  });

  testWidgets('share hands the full backup to the share sheet', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() => seedEverything(db));
    final files = FakeBackupFiles();
    await pumpBackup(tester, db, files);

    await tester.tap(find.text('Share backup'));
    await settleDb(tester);

    expect(files.sharedName, startsWith('mileward-backup-'));
    expect(files.sharedName, endsWith('.json'));
    expect(files.savedBytes, isNull);
    // The other app may still be dropped out of, so nothing is claimed.
    expect(find.byType(SnackBar), findsNothing);

    final other = AppDatabase(NativeDatabase.memory());
    final counts = (await tester.runAsync(
      () => restoreBackup(other, jsonDecode(utf8.decode(files.sharedBytes!))),
    ))!;
    expect(counts['vehicles'], 2);
    await tester.runAsync(other.close);

    files.failShare = true;
    await tester.tap(find.text('Share backup'));
    await settleDb(tester);
    expect(find.textContaining('Could not share the backup'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('cancelling the save shows nothing', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    await pumpBackup(tester, db, FakeBackupFiles(cancelSave: true));

    await tester.tap(find.text('Export backup'));
    await settleDb(tester);

    expect(find.text('Backup saved.'), findsNothing);
    await unmount(tester, db);
  });

  testWidgets('import asks first, then replaces all data', (tester) async {
    final source = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() => seedEverything(source));
    final backup = (await tester.runAsync(() => exportBackup(source)))!;
    await tester.runAsync(source.close);

    final db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(
      () => db.insertVehicle(
        VehiclesCompanion.insert(make: 'Acme', model: 'Coupe', plate: 'OLD 1'),
      ),
    );
    await pumpBackup(tester, db, FakeBackupFiles(toOpen: encode(backup)));

    // Cancel keeps the current data.
    await tester.tap(find.text('Import backup'));
    await settleDb(tester);
    expect(find.text('Replace all data?'), findsOneWidget);
    expect(
      find.textContaining('The backup has 2 vehicles and 7 other records.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await settleDb(tester);
    expect(await plates(tester, db), ['OLD 1']);

    // Replace swaps it for the backup.
    await tester.tap(find.text('Import backup'));
    await settleDb(tester);
    await tester.tap(find.text('Replace'));
    await settleDb(tester);
    expect(await plates(tester, db), ['ABC 1234', 'WXY 1']);
    expect(find.text('Restored 2 vehicles.'), findsOneWidget);

    await unmount(tester, db);
  });

  testWidgets('a file that is not a backup is refused, data untouched', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(
      () => db.insertVehicle(
        VehiclesCompanion.insert(make: 'Acme', model: 'Coupe', plate: 'OLD 1'),
      ),
    );
    final files = FakeBackupFiles(
      toOpen: Uint8List.fromList(utf8.encode('not json at all')),
    );
    await pumpBackup(tester, db, files);

    await tester.tap(find.text('Import backup'));
    await settleDb(tester);
    expect(find.text('This is not a Mileward backup file.'), findsOneWidget);
    expect(find.text('Replace all data?'), findsNothing);

    // Valid JSON from another app is refused before asking.
    files.toOpen = encode({'app': 'other', 'tables': {}});
    await tester.tap(find.text('Import backup'));
    await settleDb(tester);
    expect(find.text('Replace all data?'), findsNothing);
    expect(find.text('This is not a Mileward backup file.'), findsOneWidget);
    expect(await plates(tester, db), ['OLD 1']);

    await unmount(tester, db);
  });
}
