/// Backup and restore of the whole logbook as JSON. No widgets, no file
/// access: callers read and write the file, this turns data into JSON and
/// back.
///
/// Rows use drift's generated `toJson`/`fromJson`, so every column is
/// included without a hand-written mapping that could fall behind the
/// schema.
library;

import 'package:drift/drift.dart';

import 'database.dart';
import 'own_intervals.dart';
import 'vehicle_kind.dart';

const kBackupApp = 'mileward';

/// Bump when the JSON layout (not the database schema) changes.
const kBackupFormat = 1;

/// A backup file that cannot be restored. [message] is shown to the user.
class BackupException implements Exception {
  const BackupException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// e.g. `mileward-backup-2026-12-04-1530.json`.
String backupFileName(DateTime now) {
  String two(int n) => n.toString().padLeft(2, '0');
  return 'mileward-backup-${now.year}-${two(now.month)}-${two(now.day)}-'
      '${two(now.hour)}${two(now.minute)}.json';
}

/// Table keys in the order rows must be inserted (parents first).
const kBackupTables = [
  'vehicles',
  'fuel_logs',
  'service_visits',
  'tyres',
  'batteries',
  'warranties',
  'insurances',
  'road_taxes',
];

Future<Map<String, dynamic>> exportBackup(
  AppDatabase db, {
  DateTime? now,
  String? currency,
  String? units,
}) async {
  List<Map<String, dynamic>> rows<D extends DataClass>(List<D> list) => [
    for (final r in list) r.toJson(),
  ];
  return {
    'app': kBackupApp,
    'format': kBackupFormat,
    'schemaVersion': db.schemaVersion,
    // Its code. Not in older backups; older versions of the app ignore it.
    'currency': ?currency,
    // Only how to show them: records are always in km and litres.
    'units': ?units,
    'exportedAt': (now ?? DateTime.now()).toUtc().toIso8601String(),
    'tables': {
      'vehicles': rows(await db.select(db.vehicles).get()),
      'fuel_logs': rows(await db.select(db.fuelLogs).get()),
      'service_visits': rows(await db.select(db.serviceVisits).get()),
      'tyres': rows(await db.select(db.tyres).get()),
      'batteries': rows(await db.select(db.batteries).get()),
      'warranties': rows(await db.select(db.warranties).get()),
      'insurances': rows(await db.select(db.insurances).get()),
      'road_taxes': rows(await db.select(db.roadTaxes).get()),
    },
  };
}

/// Checks that [json] is a Mileward backup this app can read and returns
/// its tables. Throws [BackupException] otherwise. Rows are checked by
/// [restoreBackup].
Map<String, dynamic> checkBackup(AppDatabase db, Object? json) {
  if (json is! Map<String, dynamic> || json['app'] != kBackupApp) {
    throw const BackupException('This is not a Mileward backup file.');
  }
  final format = json['format'];
  final schema = json['schemaVersion'];
  if (format is! int || schema is! int) {
    throw const BackupException('This backup file is damaged.');
  }
  if (format > kBackupFormat || schema > db.schemaVersion) {
    throw const BackupException(
      'This backup was made by a newer version of Mileward. '
      'Update the app, then restore again.',
    );
  }
  final tables = json['tables'];
  if (tables is! Map<String, dynamic>) {
    throw const BackupException('This backup file is damaged.');
  }
  return tables;
}

/// Replaces everything in [db] with the backup in [json] and returns the
/// number of rows restored per table.
///
/// The file is fully checked and parsed before anything is touched, and
/// the replace runs in one transaction: on any error the existing data is
/// left exactly as it was and a [BackupException] is thrown.
Future<Map<String, int>> restoreBackup(AppDatabase db, Object? json) async {
  final tables = checkBackup(db, json);

  List<D> parse<D>(String key, D Function(Map<String, dynamic>) fromJson) {
    // Every table must be present: a missing one would silently wipe data.
    final list = tables[key];
    if (list is! List) {
      throw const BackupException('This backup file is damaged.');
    }
    return [for (final r in list) fromJson(r as Map<String, dynamic>)];
  }

  final List<Vehicle> vehicles;
  final List<FuelLog> fuelLogs;
  final List<ServiceVisit> serviceVisits;
  final List<Tyre> tyres;
  final List<Battery> batteries;
  final List<Warranty> warranties;
  final List<Insurance> insurances;
  final List<RoadTax> roadTaxes;
  try {
    // Backups from before there were kinds of vehicle only held cars.
    vehicles = parse(
      'vehicles',
      (row) => Vehicle.fromJson({'vehicleType': VehicleKind.car.name, ...row}),
    );
    fuelLogs = parse('fuel_logs', FuelLog.fromJson);
    serviceVisits = parse('service_visits', ServiceVisit.fromJson);
    tyres = parse('tyres', Tyre.fromJson);
    batteries = parse('batteries', Battery.fromJson);
    warranties = parse('warranties', Warranty.fromJson);
    insurances = parse('insurances', Insurance.fromJson);
    roadTaxes = parse('road_taxes', RoadTax.fromJson);
  } on BackupException {
    rethrow;
  } catch (_) {
    throw const BackupException('This backup file is damaged.');
  }

  try {
    await db.transaction(() async {
      // Children first; vehicles last (foreign keys are on).
      for (final t in <TableInfo>[
        db.roadTaxes,
        db.insurances,
        db.warranties,
        db.batteries,
        db.tyres,
        db.serviceVisits,
        db.fuelLogs,
        db.vehicles,
      ]) {
        await db.delete(t).go();
      }
      await db.batch((b) {
        b.insertAll(db.vehicles, vehicles);
        b.insertAll(db.fuelLogs, fuelLogs);
        b.insertAll(db.serviceVisits, serviceVisits);
        b.insertAll(db.tyres, tyres);
        b.insertAll(db.batteries, batteries);
        b.insertAll(db.warranties, warranties);
        b.insertAll(db.insurances, insurances);
        b.insertAll(db.roadTaxes, roadTaxes);
      });
      if ((json! as Map)['schemaVersion'] as int < 13) {
        await keepOwnIntervals(db);
      }
    });
  } catch (_) {
    // e.g. a record pointing at a vehicle that is not in the file.
    throw const BackupException(
      'This backup file is damaged. Nothing was changed.',
    );
  }

  return {
    'vehicles': vehicles.length,
    'fuel_logs': fuelLogs.length,
    'service_visits': serviceVisits.length,
    'tyres': tyres.length,
    'batteries': batteries.length,
    'warranties': warranties.length,
    'insurances': insurances.length,
    'road_taxes': roadTaxes.length,
  };
}
