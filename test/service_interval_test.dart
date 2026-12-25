import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mileward/data/database.dart';

void main() {
  test('addMonths clamps to the end of shorter months', () {
    expect(addMonths(DateTime(2026, 1, 31), 1), DateTime(2026, 2, 28));
    expect(addMonths(DateTime(2026, 8, 15), 6), DateTime(2027, 2, 15));
    expect(addMonths(DateTime(2026, 1, 15), -1), DateTime(2025, 12, 15));
  });

  test('v4 database upgrades to v5 with default intervals', () async {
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
          custom_tint_argb INTEGER NULL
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
        raw.execute(
          "INSERT INTO vehicles (make, model, plate) VALUES ('Acme', 'Hatch', 'ABC1234');",
        );
        raw.execute('PRAGMA user_version = 4;');
      },
    );

    final db = AppDatabase(executor);
    final v = await db.select(db.vehicles).getSingle();
    expect(v.plate, 'ABC1234');
    expect(v.serviceIntervalKm, 10000);
    expect(v.serviceIntervalMonths, 6);
    await db.close();
  });

  group('computeNextFuelEstimate', () {
    late AppDatabase db;
    late int id;

    Future<void> fill(DateTime date, int odo, double liters, double cost) =>
        db.insertFuelLog(
          FuelLogsCompanion.insert(
            vehicleId: id,
            date: date,
            odometerKm: odo,
            liters: liters,
            pricePerLiter: cost / liters,
            totalCost: cost,
          ),
        );

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      id = await db.insertVehicle(
        VehiclesCompanion.insert(
          make: 'Acme',
          model: 'Hatch',
          plate: 'ABC 1234',
          odometerKm: const Value(10100),
        ),
      );
    });
    tearDown(() => db.close());

    test('no logs gives (null, null)', () async {
      expect(await db.computeNextFuelEstimate(id), (null, null));
    });

    test('a single fill-up gives (null, null): nothing is assumed', () async {
      await fill(DateTime(2026, 11, 1), 10000, 40, 80);
      expect(await db.computeNextFuelEstimate(id), (null, null));
    });

    test('fill-ups at the same odometer give (null, null)', () async {
      await fill(DateTime(2026, 10, 1), 10000, 30, 60);
      await fill(DateTime(2026, 11, 1), 10000, 40, 80);
      expect(await db.computeNextFuelEstimate(id), (null, null));
    });

    test('two fill-ups: usual gap minus km driven, at measured cost', () async {
      await fill(DateTime(2026, 10, 1), 9500, 30, 60);
      await fill(DateTime(2026, 11, 1), 10000, 40, 80);
      final (cost, km) = await db.computeNextFuelEstimate(id);
      // Usual gap 500 km, driven 100 km since 10000.
      expect(km, 400);
      // RM80 paid for 500 km = RM0.16/km.
      expect(cost, closeTo(64, 1e-9));
    });

    test('the usual gap averages every fill-up interval', () async {
      await fill(DateTime(2026, 9, 1), 9000, 30, 60);
      await fill(DateTime(2026, 10, 1), 9400, 30, 60);
      await fill(DateTime(2026, 11, 1), 10000, 48, 96);
      final (cost, km) = await db.computeNextFuelEstimate(id);
      // Gaps 400 and 600 => 500; RM156 over 1000 km; driven 100.
      expect(km, 400);
      expect(cost, closeTo(400 * 0.156, 1e-9));
    });

    test('driving past the usual gap gives (null, null)', () async {
      await fill(DateTime(2026, 10, 1), 9000, 30, 60);
      await fill(DateTime(2026, 11, 1), 9200, 10, 20);
      // Usual gap 200 km, but 900 km driven since 9200.
      expect(await db.computeNextFuelEstimate(id), (null, null));
    });
  });
}
