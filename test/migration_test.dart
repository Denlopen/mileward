import 'dart:ui' show Rect;

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/data/odometer_box.dart';

void main() {
  test('v1 database upgrades to v2 and keeps existing vehicles', () async {
    // A database exactly as schema v1 created it.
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
          created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
        );
      ''');
        raw.execute(
          "INSERT INTO vehicles (make, model, plate) VALUES ('Acme', 'Mini', 'AB1234C');",
        );
        raw.execute('PRAGMA user_version = 1;');
      },
    );

    final db = AppDatabase(executor);
    final rows = await db.select(db.vehicles).get();
    expect(rows, hasLength(1));
    expect(rows.single.plate, 'AB1234C');
    expect(rows.single.tintSource, TintSource.paint);
    expect(rows.single.paintArgb, isNull);
    // Everything logged before v12 was kept as a car.
    expect(rows.single.vehicleType, 'car');

    await db.updateAppearance(
      rows.single.id,
      tintSource: TintSource.custom,
      customTintArgb: 0xFFDCE9F5,
    );
    final after = await db.select(db.vehicles).getSingle();
    expect(after.customTintArgb, 0xFFDCE9F5);
    await db.close();
  });

  // Tables as schema v9/v10 created them (no premium / amount columns).
  const v9Insurances = """
    CREATE TABLE insurances (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      vehicle_id INTEGER NOT NULL REFERENCES vehicles (id) ON DELETE CASCADE,
      insurance_type TEXT NOT NULL, provider TEXT NULL,
      policy_number TEXT NULL, vehicle_details TEXT NULL,
      start_date INTEGER NOT NULL, expiry_date INTEGER NOT NULL,
      status TEXT NOT NULL DEFAULT 'active', notes TEXT NULL,
      created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
    );""";
  const v10RoadTaxes = """
    CREATE TABLE road_taxes (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      vehicle_id INTEGER NOT NULL REFERENCES vehicles (id) ON DELETE CASCADE,
      road_tax_type TEXT NOT NULL, expiry_date INTEGER NOT NULL,
      receipt_number TEXT NULL, notes TEXT NULL,
      created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
    );""";
  const v9Vehicles = '''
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
    );''';
  const v4Visits = '''
    CREATE TABLE service_visits (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      vehicle_id INTEGER NOT NULL REFERENCES vehicles (id) ON DELETE CASCADE,
      date INTEGER NOT NULL, odometer_km INTEGER NULL, type TEXT NULL,
      cost REAL NULL, discount REAL NULL, notes TEXT NULL,
      created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
    );''';

  test('v10 upgrades to v11: keeps rows, adds empty premium and amount',
      () async {
    final db = AppDatabase(NativeDatabase.memory(
      setup: (raw) {
        raw.execute(v9Vehicles);
        raw.execute(v4Visits);
        raw.execute(v9Insurances);
        raw.execute(v10RoadTaxes);
        raw.execute(
          "INSERT INTO vehicles (id, make, model, plate) VALUES (1, 'Acme', 'Hatch', 'A 1');",
        );
        raw.execute(
          "INSERT INTO insurances (vehicle_id, insurance_type, start_date, expiry_date) "
          "VALUES (1, 'comprehensive', 1767225600, 1798761600);",
        );
        raw.execute(
          "INSERT INTO road_taxes (vehicle_id, road_tax_type, expiry_date) "
          "VALUES (1, 'privateVehicle', 1798761600);",
        );
        raw.execute('PRAGMA user_version = 10;');
      },
    ));

    final ins = await db.select(db.insurances).getSingle();
    expect(ins.premium, isNull);
    final rt = await db.select(db.roadTaxes).getSingle();
    expect(rt.amount, isNull);

    await (db.update(db.insurances)).write(
      const InsuranceCompanion(premium: Value(1200.0)),
    );
    expect((await db.select(db.insurances).getSingle()).premium, 1200.0);
    await db.close();
  });

  test('v9 upgrades to v11: creates road_taxes with amount', () async {
    final db = AppDatabase(NativeDatabase.memory(
      setup: (raw) {
        raw.execute(v9Vehicles);
        raw.execute(v4Visits);
        raw.execute(v9Insurances);
        raw.execute('PRAGMA user_version = 9;');
      },
    ));

    expect(await db.select(db.insurances).get(), isEmpty);
    expect(await db.select(db.roadTaxes).get(), isEmpty);
    // Both new columns exist and are writable.
    await db.customStatement('SELECT premium FROM insurances');
    await db.customStatement('SELECT amount FROM road_taxes');
    await db.close();
  });

  test('v12 upgrades to v13: a chosen interval stays, a guess goes', () async {
    int at(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute(v9Vehicles);
          raw.execute(
            "ALTER TABLE vehicles ADD COLUMN vehicle_type TEXT NOT NULL DEFAULT 'car';",
          );
          raw.execute(v4Visits);
          for (final (id, kind, km, months) in [
            (1, 'car', 5000, 6), // Only the distance was changed.
            (2, 'car', 10000, 6),
            (3, 'motorcycle', 3000, 3),
            (4, 'car', 9656, 12), // The guess in miles.
            (5, 'car', 0, 0),
          ]) {
            raw.execute(
              'INSERT INTO vehicles (id, make, model, plate, vehicle_type, '
              "service_interval_km, service_interval_months) VALUES ($id, 'Acme', "
              "'Hatch', 'A $id', '$kind', $km, $months);",
            );
            raw.execute(
              'INSERT INTO service_visits (vehicle_id, date, odometer_km, type) '
              "VALUES ($id, ${at(DateTime(2026, 6, 1))}, 45000, 'oilChange'), "
              "($id, ${at(DateTime(2026, 7, 1))}, 46000, 'battery');",
            );
          }
          raw.execute('PRAGMA user_version = 12;');
        },
      ),
    );
    final visits = await db.select(db.serviceVisits).get();
    expect(
      [
        for (final v in visits)
          if (v.nextDueKm != null || v.nextDueDate != null)
            (v.vehicleId, v.type, v.nextDueKm, v.nextDueDate),
      ],
      [
        (1, 'oilChange', 50000, null),
        (4, 'oilChange', null, DateTime(2027, 6, 1)),
      ],
    );
    expect(visits, hasLength(10));
    await db.close();
  });

  test('v13 upgrades to v14: vehicles stay and can keep a box', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute(v9Vehicles);
          raw.execute(
            "ALTER TABLE vehicles ADD COLUMN vehicle_type TEXT NOT NULL DEFAULT 'car';",
          );
          raw.execute(v4Visits);
          raw.execute(
            'ALTER TABLE service_visits ADD COLUMN next_due_km INTEGER;',
          );
          raw.execute(
            'ALTER TABLE service_visits ADD COLUMN next_due_date INTEGER;',
          );
          raw.execute(
            'INSERT INTO vehicles (id, make, model, plate, odometer_km) '
            "VALUES (1, 'Acme', 'Hatch', 'A 1', 48210), "
            "(2, 'Acme', 'Sedan', 'A 2', 900);",
          );
          raw.execute('PRAGMA user_version = 13;');
        },
      ),
    );
    final before = await db.select(db.vehicles).get();
    expect(before.map((v) => (v.plate, v.odometerKm, v.odometerBox)), [
      ('A 1', 48210, null),
      ('A 2', 900, null),
    ]);

    const box = Rect.fromLTRB(0.25, 0.5, 0.6, 0.58);
    await db.saveOdometerBox(1, box);
    final after = await db.select(db.vehicles).get();
    expect(readOdometerBox(after.first.odometerBox), box);
    expect(after.first.odometerKm, 48210);
    expect(after.last, before.last);
    await db.close();
  });
}
