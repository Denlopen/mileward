import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mileward/data/database.dart';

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
  const vehiclesStub =
      'CREATE TABLE vehicles (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT);';

  test('v10 upgrades to v11: keeps rows, adds empty premium and amount',
      () async {
    final db = AppDatabase(NativeDatabase.memory(
      setup: (raw) {
        raw.execute(vehiclesStub);
        raw.execute(v9Insurances);
        raw.execute(v10RoadTaxes);
        raw.execute('INSERT INTO vehicles (id) VALUES (1);');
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
        raw.execute(vehiclesStub);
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
}
