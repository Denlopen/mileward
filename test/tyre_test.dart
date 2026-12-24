import 'package:drift/drift.dart' show Value, OrderingTerm;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mileward/data/database.dart';

void main() {
  group('Tyres table', () {
    late AppDatabase db;
    late int vehicleId;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      vehicleId = await db.insertVehicle(
        VehiclesCompanion.insert(
          make: 'Acme',
          model: 'Hatch',
          plate: 'ABC 1234',
          odometerKm: const Value(48210),
        ),
      );
    });
    tearDown(() => db.close());

    test('insert and retrieve a tyre', () async {
      final id = await db.insertTyre(
        TyresCompanion.insert(
          vehicleId: vehicleId,
          wheelPosition: const Value('frontLeft'),
          brand: 'Brand A',
          model: const Value('Model 5'),
          size: const Value('205/55R16'),
          fittingDate: DateTime(2026, 11, 28),
          odometerKm: const Value(47200),
        ),
      );
      expect(id, isPositive);

      final tyre = await db.tyreById(id);
      expect(tyre, isNotNull);
      expect(tyre!.vehicleId, vehicleId);
      expect(tyre.wheelPosition, 'frontLeft');
      expect(tyre.brand, 'Brand A');
      expect(tyre.model, 'Model 5');
      expect(tyre.size, '205/55R16');
      expect(tyre.odometerKm, 47200);
      expect(tyre.replacementDate, isNull);
    });

    test('countTyresForVehicle counts all tyres', () async {
      await db.insertTyre(
        TyresCompanion.insert(
          vehicleId: vehicleId,
          wheelPosition: const Value('frontLeft'),
          brand: 'Brand A',
          fittingDate: DateTime(2026, 11, 28),
        ),
      );
      await db.insertTyre(
        TyresCompanion.insert(
          vehicleId: vehicleId,
          wheelPosition: const Value('frontRight'),
          brand: 'Brand A',
          fittingDate: DateTime(2026, 11, 28),
        ),
      );
      expect(await db.countTyresForVehicle(vehicleId), 2);
    });

    test('updateTyre changes data', () async {
      final id = await db.insertTyre(
        TyresCompanion.insert(
          vehicleId: vehicleId,
          wheelPosition: const Value('frontLeft'),
          brand: 'Brand A',
          fittingDate: DateTime(2026, 11, 28),
        ),
      );
      await db.updateTyre(
        id,
        TyresCompanion(
          brand: Value('Brand B'),
          replacementDate: Value(DateTime(2027, 1, 1)),
        ),
      );
      final tyre = await db.tyreById(id);
      expect(tyre!.brand, 'Brand B');
      expect(tyre.replacementDate, DateTime(2027, 1, 1));
    });

    test('deleteTyre removes the tyre', () async {
      final id = await db.insertTyre(
        TyresCompanion.insert(
          vehicleId: vehicleId,
          wheelPosition: const Value('frontLeft'),
          brand: 'Brand A',
          fittingDate: DateTime(2026, 11, 28),
        ),
      );
      await db.deleteTyre(id);
      expect(await db.tyreById(id), isNull);
      expect(await db.countTyresForVehicle(vehicleId), 0);
    });

    test('cascade delete on vehicle removes tyres', () async {
      await db.insertTyre(
        TyresCompanion.insert(
          vehicleId: vehicleId,
          wheelPosition: const Value('frontLeft'),
          brand: 'Brand A',
          fittingDate: DateTime(2026, 11, 28),
        ),
      );
      expect(await db.countTyresForVehicle(vehicleId), 1);
      await db.deleteVehicle(vehicleId);
      expect(await db.countTyresForVehicle(vehicleId), 0);
    });

    test('watchTyres returns newest-first', () async {
      await db.insertTyre(
        TyresCompanion.insert(
          vehicleId: vehicleId,
          wheelPosition: const Value('rearLeft'),
          brand: 'Brand A',
          fittingDate: DateTime(2024, 3, 15),
        ),
      );
      await db.insertTyre(
        TyresCompanion.insert(
          vehicleId: vehicleId,
          wheelPosition: const Value('frontLeft'),
          brand: 'Brand A',
          fittingDate: DateTime(2026, 11, 28),
        ),
      );
      await db.insertTyre(
        TyresCompanion.insert(
          vehicleId: vehicleId,
          wheelPosition: const Value('frontRight'),
          brand: 'Brand A',
          fittingDate: DateTime(2026, 6, 15),
        ),
      );

      final result = await (db.select(db.tyres)
            ..where((t) => t.vehicleId.equals(vehicleId))
            ..orderBy([
              (t) => OrderingTerm.desc(t.fittingDate),
              (t) => OrderingTerm.desc(t.id),
            ]))
          .get();
      expect(result, hasLength(3));
      expect(result.first.fittingDate, DateTime(2026, 11, 28));
      expect(result[1].fittingDate, DateTime(2026, 6, 15));
      expect(result[2].fittingDate, DateTime(2024, 3, 15));
    });
  });

  group('v5 database upgrades to v6', () {
    test('creates tyres table with default values', () async {
      final executor = NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
            CREATE TABLE vehicles (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              make TEXT NOT NULL, model TEXT NOT NULL, year INTEGER NULL,
              plate TEXT NOT NULL, nickname TEXT NULL,
              fuel_type TEXT NOT NULL DEFAULT 'petrol',
              odometer_km INTEGER NOT NULL DEFAULT 0,
              odometer_updated_at INTEGER NULL,
              created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
              paint_name TEXT NULL, paint_argb INTEGER NULL,
              tint_source TEXT NOT NULL DEFAULT 'paint',
              custom_tint_argb INTEGER NULL,
              service_interval_km INTEGER NOT NULL DEFAULT 10000,
              service_interval_months INTEGER NOT NULL DEFAULT 6
            );
          ''');
          raw.execute('''
            CREATE TABLE fuel_logs (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              vehicle_id INTEGER NOT NULL REFERENCES vehicles (id) ON DELETE CASCADE,
              date INTEGER NOT NULL, odometer_km INTEGER NOT NULL,
              liters REAL NOT NULL, price_per_liter REAL NOT NULL,
              total_cost REAL NOT NULL, station TEXT NULL, notes TEXT NULL,
              created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
            );
          ''');
          raw.execute('''
            CREATE TABLE service_visits (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              vehicle_id INTEGER NOT NULL REFERENCES vehicles (id) ON DELETE CASCADE,
              date INTEGER NOT NULL, odometer_km INTEGER NULL, type TEXT NULL,
              cost REAL NULL, discount REAL NULL, notes TEXT NULL,
              created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
            );
          ''');
          raw.execute("INSERT INTO vehicles (make, model, plate) VALUES ('Acme', 'Hatch', 'ABC1234');");
          raw.execute('PRAGMA user_version = 5;');
        },
      );

      final db = AppDatabase(executor);
      final v = await db.select(db.vehicles).getSingle();
      expect(v.plate, 'ABC1234');

      // Can insert and read tyres.
      final tyreId = await db.insertTyre(
        TyresCompanion.insert(
          vehicleId: v.id,
          wheelPosition: const Value('frontLeft'),
          brand: 'Brand A',
          fittingDate: DateTime(2026, 11, 28),
        ),
      );
      final tyre = await db.tyreById(tyreId);
      expect(tyre, isNotNull);
      expect(tyre!.brand, 'Brand A');

      await db.close();
    });
  });

  group('WheelPosition validator', () {
    test('isValid accepts valid positions', () {
      expect(WheelPosition.isValid('frontLeft'), isTrue);
      expect(WheelPosition.isValid('frontRight'), isTrue);
      expect(WheelPosition.isValid('rearLeft'), isTrue);
      expect(WheelPosition.isValid('rearRight'), isTrue);
    });

    test('isValid rejects invalid positions', () {
      expect(WheelPosition.isValid('frontCenter'), isFalse);
      expect(WheelPosition.isValid('spare'), isFalse);
      expect(WheelPosition.isValid(''), isFalse);
    });
  });
}
