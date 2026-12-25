import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mileward/data/database.dart';

void main() {
  group('RoadTaxes table', () {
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

    test('insert and retrieve a road tax record', () async {
      final id = await db.insertRoadTax(
        RoadTaxCompanion.insert(
          vehicleId: vehicleId,
          roadTaxType: RoadTaxType.privateVehicle,
          expiryDate: DateTime(2027, 5, 31),
          receiptNumber: const Value('RT-2026-001'),
          notes: const Value('Renewed online'),
        ),
      );
      expect(id, isPositive);

      final r = await db.roadTaxById(id);
      expect(r, isNotNull);
      expect(r!.vehicleId, vehicleId);
      expect(r.roadTaxType, RoadTaxType.privateVehicle);
      expect(r.expiryDate, DateTime(2027, 5, 31));
      expect(r.receiptNumber, 'RT-2026-001');
      expect(r.notes, 'Renewed online');
    });

    test('nullable fields stay null when omitted', () async {
      final id = await db.insertRoadTax(
        RoadTaxCompanion.insert(
          vehicleId: vehicleId,
          roadTaxType: RoadTaxType.motorcycle,
          expiryDate: DateTime(2027, 5, 31),
        ),
      );
      final r = await db.roadTaxById(id);
      expect(r!.receiptNumber, isNull);
      expect(r.notes, isNull);
    });

    test('rejects an invalid road tax type', () async {
      await expectLater(
        db.insertRoadTax(
          RoadTaxCompanion.insert(
            vehicleId: vehicleId,
            roadTaxType: 'airship',
            expiryDate: DateTime(2027, 5, 31),
          ),
        ),
        throwsA(anything),
      );
      expect(await db.countRoadTaxesForVehicle(vehicleId), 0);
    });

    test('countRoadTaxesForVehicle counts all', () async {
      await db.insertRoadTax(
        RoadTaxCompanion.insert(
          vehicleId: vehicleId,
          roadTaxType: RoadTaxType.privateVehicle,
          expiryDate: DateTime(2027, 5, 31),
        ),
      );
      await db.insertRoadTax(
        RoadTaxCompanion.insert(
          vehicleId: vehicleId,
          roadTaxType: RoadTaxType.motorcycle,
          expiryDate: DateTime(2026, 5, 31),
        ),
      );
      expect(await db.countRoadTaxesForVehicle(vehicleId), 2);
    });

    test('updateRoadTax changes data', () async {
      final id = await db.insertRoadTax(
        RoadTaxCompanion.insert(
          vehicleId: vehicleId,
          roadTaxType: RoadTaxType.privateVehicle,
          expiryDate: DateTime(2027, 5, 31),
          receiptNumber: const Value('RT-OLD'),
        ),
      );
      await db.updateRoadTax(
        id,
        RoadTaxCompanion(
          roadTaxType: Value(RoadTaxType.commercialVehicle),
          expiryDate: Value(DateTime(2027, 6, 30)),
          receiptNumber: const Value('RT-NEW'),
        ),
      );
      final r = await db.roadTaxById(id);
      expect(r!.roadTaxType, RoadTaxType.commercialVehicle);
      expect(r.expiryDate, DateTime(2027, 6, 30));
      expect(r.receiptNumber, 'RT-NEW');
    });

    test('deleteRoadTax removes the record', () async {
      final id = await db.insertRoadTax(
        RoadTaxCompanion.insert(
          vehicleId: vehicleId,
          roadTaxType: RoadTaxType.privateVehicle,
          expiryDate: DateTime(2027, 5, 31),
        ),
      );
      await db.deleteRoadTax(id);
      expect(await db.roadTaxById(id), isNull);
      expect(await db.countRoadTaxesForVehicle(vehicleId), 0);
    });

    test('cascade delete on vehicle removes road taxes', () async {
      await db.insertRoadTax(
        RoadTaxCompanion.insert(
          vehicleId: vehicleId,
          roadTaxType: RoadTaxType.privateVehicle,
          expiryDate: DateTime(2027, 5, 31),
        ),
      );
      expect(await db.countRoadTaxesForVehicle(vehicleId), 1);
      await db.deleteVehicle(vehicleId);
      expect(await db.countRoadTaxesForVehicle(vehicleId), 0);
    });

    test('watchRoadTaxes returns newest-first', () async {
      await db.insertRoadTax(
        RoadTaxCompanion.insert(
          vehicleId: vehicleId,
          roadTaxType: RoadTaxType.motorcycle,
          expiryDate: DateTime(2025, 5, 31),
        ),
      );
      await db.insertRoadTax(
        RoadTaxCompanion.insert(
          vehicleId: vehicleId,
          roadTaxType: RoadTaxType.privateVehicle,
          expiryDate: DateTime(2027, 5, 31),
        ),
      );
      await db.insertRoadTax(
        RoadTaxCompanion.insert(
          vehicleId: vehicleId,
          roadTaxType: RoadTaxType.commercialVehicle,
          expiryDate: DateTime(2026, 5, 31),
        ),
      );

      final result = await db.watchRoadTaxes(vehicleId).first;
      expect(result, hasLength(3));
      expect(result[0].expiryDate, DateTime(2027, 5, 31));
      expect(result[1].expiryDate, DateTime(2026, 5, 31));
      expect(result[2].expiryDate, DateTime(2025, 5, 31));
    });
  });

  group('v10 database upgrades', () {
    test('creates the road_tax table', () async {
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
    CREATE TABLE service_visits (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      vehicle_id INTEGER NOT NULL REFERENCES vehicles (id) ON DELETE CASCADE,
      date INTEGER NOT NULL, odometer_km INTEGER NULL, type TEXT NULL,
      cost REAL NULL, discount REAL NULL, notes TEXT NULL,
      created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
    );
          ''');
          raw.execute('''
            CREATE TABLE insurances (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              vehicle_id INTEGER NOT NULL REFERENCES vehicles (id) ON DELETE CASCADE,
              insurance_type TEXT NOT NULL CHECK (insurance_type IN ('roadTax','comprehensive','thirdParty','fireAndTheft')),
              provider TEXT NULL, policy_number TEXT NULL, vehicle_details TEXT NULL,
              start_date INTEGER NOT NULL, expiry_date INTEGER NOT NULL,
              status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active','expired','cancelled','claimPending')),
              notes TEXT NULL,
              created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
            );
          ''');
          raw.execute(
            "INSERT INTO vehicles (make, model, plate) VALUES ('Acme', 'Hatch', 'ABC1234');",
          );
          raw.execute('PRAGMA user_version = 9;');
        },
      );

      final db = AppDatabase(executor);
      final v = await db.select(db.vehicles).getSingle();
      final id = await db.insertRoadTax(
        RoadTaxCompanion.insert(
          vehicleId: v.id,
          roadTaxType: RoadTaxType.privateVehicle,
          expiryDate: DateTime(2027, 5, 31),
          receiptNumber: const Value('RT-123'),
        ),
      );
      final r = await db.roadTaxById(id);
      expect(r, isNotNull);
      expect(r!.roadTaxType, RoadTaxType.privateVehicle);
      expect(r.receiptNumber, 'RT-123');

      await db.close();
    });
  });

  group('RoadTaxType validator', () {
    test('isValid accepts valid types', () {
      for (final t in RoadTaxType.all) {
        expect(RoadTaxType.isValid(t), isTrue);
      }
      expect(RoadTaxType.all, hasLength(3));
    });

    test('isValid rejects invalid types', () {
      expect(RoadTaxType.isValid('airship'), isFalse);
      expect(RoadTaxType.isValid('Commercial'), isFalse);
      expect(RoadTaxType.isValid(''), isFalse);
    });
  });
}
