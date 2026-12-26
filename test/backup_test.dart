import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mileward/data/backup.dart';
import 'package:mileward/data/database.dart';
import 'package:mileward/data/vehicle_kind.dart';

import 'backup_fixtures.dart';

/// Export, then through a JSON string, as a real file would be.
Future<Object?> exportJson(AppDatabase db) async =>
    jsonDecode(jsonEncode(await exportBackup(db)));

void main() {
  late AppDatabase source;
  late AppDatabase target;

  setUp(() async {
    source = AppDatabase(NativeDatabase.memory());
    target = AppDatabase(NativeDatabase.memory());
    await seedEverything(source);
  });
  tearDown(() async {
    await source.close();
    await target.close();
  });

  test('file name is dated and sortable', () {
    expect(
      backupFileName(DateTime(2026, 3, 4, 9, 5)),
      'mileward-backup-2026-03-04-0905.json',
    );
  });

  test('export carries app, format and schema version', () async {
    final json = await exportJson(source) as Map<String, dynamic>;
    expect(json['app'], 'mileward');
    expect(json['format'], kBackupFormat);
    expect(json['schemaVersion'], source.schemaVersion);
    expect((json['tables'] as Map).keys, kBackupTables);
  });

  test('round trip restores every row and column exactly', () async {
    final counts = await restoreBackup(target, await exportJson(source));
    expect(await snapshot(target), await snapshot(source));
    expect(counts['vehicles'], 2);
    expect(counts.values.every((n) => n > 0), isTrue);
  });

  test('a backup from before kinds of vehicle restores as cars', () async {
    final json = await exportJson(source) as Map<String, dynamic>;
    json['schemaVersion'] = 11;
    for (final row in (json['tables'] as Map)['vehicles'] as List) {
      (row as Map).remove('vehicleType');
    }
    await restoreBackup(target, json);
    expect(await snapshot(target), await snapshot(source));
    final all = await target.select(target.vehicles).get();
    expect(all.map((v) => v.vehicleType), everyElement('car'));
  });

  test('an interval chosen before v13 comes back as a due point', () async {
    final json = await exportJson(source) as Map<String, dynamic>;
    json['schemaVersion'] = 12;
    for (final row in (json['tables'] as Map)['service_visits'] as List) {
      (row as Map)
        ..remove('nextDueKm')
        ..remove('nextDueDate');
    }
    await restoreBackup(target, json);
    // 5,000 km and 3 months after 47,000 km on 1 Oct 2026.
    final visit = await target.select(target.serviceVisits).getSingle();
    expect(visit.nextDueKm, 52000);
    expect(visit.nextDueDate, DateTime(2027, 1, 1));
  });

  test('a backup from before v14 restores without an odometer box', () async {
    final json = await exportJson(source) as Map<String, dynamic>;
    json['schemaVersion'] = 13;
    for (final row in (json['tables'] as Map)['vehicles'] as List) {
      (row as Map).remove('odometerBox');
    }
    await restoreBackup(target, json);
    final all = await target.select(target.vehicles).get();
    expect(all, hasLength(2));
    expect(all.map((v) => v.odometerBox), everyElement(isNull));
  });

  test('a motorcycle and its tyres survive a backup', () async {
    final id = await source.insertVehicle(
      VehiclesCompanion.insert(
        make: 'Acme',
        model: 'Scooter',
        plate: 'XYZ 15',
        vehicleType: Value(VehicleKind.motorcycle.name),
      ),
    );
    await source.insertTyre(
      TyresCompanion.insert(
        vehicleId: id,
        wheelPosition: const Value(WheelPosition.rear),
        brand: 'Brand A',
        fittingDate: DateTime(2026, 5),
      ),
    );
    await restoreBackup(target, await exportJson(source));
    final bike = (await target.vehicleById(id))!;
    expect(VehicleKind.of(bike.vehicleType), VehicleKind.motorcycle);
    final tyres = await target.watchTyres(id).first;
    expect(tyres.single.wheelPosition, WheelPosition.rear);
  });

  test('restore replaces existing data instead of adding to it', () async {
    await target.insertVehicle(
      VehiclesCompanion.insert(make: 'Acme', model: 'Coupe', plate: 'OLD 1'),
    );
    await restoreBackup(target, await exportJson(source));
    expect(await snapshot(target), await snapshot(source));
    final plates = (await target.select(target.vehicles).get()).map(
      (v) => v.plate,
    );
    expect(plates, isNot(contains('OLD 1')));
  });

  test('new records after a restore get fresh ids', () async {
    await restoreBackup(target, await exportJson(source));
    final id = await target.insertVehicle(
      VehiclesCompanion.insert(make: 'Kia', model: 'Picanto', plate: 'N 1'),
    );
    expect(id, greaterThan(2));
  });

  group('bad files are rejected and change nothing', () {
    late List<Object> before;
    setUp(() async {
      await target.insertVehicle(
        VehiclesCompanion.insert(make: 'Acme', model: 'Coupe', plate: 'OLD 1'),
      );
      before = await snapshot(target);
    });

    Future<void> expectRejected(Object? json, String message) async {
      await expectLater(
        restoreBackup(target, json),
        throwsA(
          isA<BackupException>().having(
            (e) => e.message,
            'message',
            contains(message),
          ),
        ),
      );
      expect(await snapshot(target), before);
    }

    test('not JSON object / another app', () async {
      await expectRejected([1, 2], 'not a Mileward backup');
      await expectRejected({'app': 'other'}, 'not a Mileward backup');
    });

    test('made by a newer app', () async {
      final json = await exportJson(source) as Map<String, dynamic>;
      json['schemaVersion'] = source.schemaVersion + 1;
      await expectRejected(json, 'newer version');
    });

    test('a missing table', () async {
      final json = await exportJson(source) as Map<String, dynamic>;
      (json['tables'] as Map).remove('fuel_logs');
      await expectRejected(json, 'damaged');
    });

    test('a row missing a required value', () async {
      final json = await exportJson(source) as Map<String, dynamic>;
      ((json['tables'] as Map)['vehicles'] as List).first.remove('plate');
      await expectRejected(json, 'damaged');
    });

    test('a record pointing at a vehicle not in the file', () async {
      final json = await exportJson(source) as Map<String, dynamic>;
      ((json['tables'] as Map)['fuel_logs'] as List).first['vehicleId'] = 99;
      await expectRejected(json, 'Nothing was changed');
    });
  });
}
