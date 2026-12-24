import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mileward/data/database.dart';

void main() {
  group('Insurances table', () {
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

    test('insert and retrieve an insurance record', () async {
      final id = await db.insertInsurance(
        InsuranceCompanion.insert(
          vehicleId: vehicleId,
          insuranceType: InsuranceType.comprehensive,
          provider: const Value('Insurer A'),
          policyNumber: const Value('ETQ-001'),
          vehicleDetails: const Value('ABC 1234'),
          startDate: DateTime(2026, 6, 1),
          expiryDate: DateTime(2027, 5, 31),
          notes: const Value('Windscreen cover'),
        ),
      );
      expect(id, isPositive);

      final i = await db.insuranceById(id);
      expect(i, isNotNull);
      expect(i!.vehicleId, vehicleId);
      expect(i.insuranceType, InsuranceType.comprehensive);
      expect(i.provider, 'Insurer A');
      expect(i.policyNumber, 'ETQ-001');
      expect(i.vehicleDetails, 'ABC 1234');
      expect(i.startDate, DateTime(2026, 6, 1));
      expect(i.expiryDate, DateTime(2027, 5, 31));
      // Status defaults to active.
      expect(i.status, InsuranceStatus.active);
      expect(i.notes, 'Windscreen cover');
    });

    test('nullable fields stay null when omitted', () async {
      final id = await db.insertInsurance(
        InsuranceCompanion.insert(
          vehicleId: vehicleId,
          insuranceType: InsuranceType.roadTax,
          startDate: DateTime(2026, 6, 1),
          expiryDate: DateTime(2027, 5, 31),
        ),
      );
      final i = await db.insuranceById(id);
      expect(i!.provider, isNull);
      expect(i.policyNumber, isNull);
      expect(i.vehicleDetails, isNull);
      expect(i.notes, isNull);
    });

    test('rejects an invalid insurance type or status', () async {
      await expectLater(
        db.insertInsurance(
          InsuranceCompanion.insert(
            vehicleId: vehicleId,
            insuranceType: 'lifetime',
            startDate: DateTime(2026, 6, 1),
            expiryDate: DateTime(2027, 5, 31),
          ),
        ),
        throwsA(anything),
      );
      await expectLater(
        db.insertInsurance(
          InsuranceCompanion.insert(
            vehicleId: vehicleId,
            insuranceType: InsuranceType.thirdParty,
            startDate: DateTime(2026, 6, 1),
            expiryDate: DateTime(2027, 5, 31),
            status: const Value('lapsed'),
          ),
        ),
        throwsA(anything),
      );
      expect(await db.countInsurancesForVehicle(vehicleId), 0);
    });

    test('countInsurancesForVehicle counts all', () async {
      await db.insertInsurance(
        InsuranceCompanion.insert(
          vehicleId: vehicleId,
          insuranceType: InsuranceType.comprehensive,
          startDate: DateTime(2026, 6, 1),
          expiryDate: DateTime(2027, 5, 31),
        ),
      );
      await db.insertInsurance(
        InsuranceCompanion.insert(
          vehicleId: vehicleId,
          insuranceType: InsuranceType.thirdParty,
          startDate: DateTime(2025, 6, 1),
          expiryDate: DateTime(2026, 5, 31),
          status: const Value(InsuranceStatus.expired),
        ),
      );
      expect(await db.countInsurancesForVehicle(vehicleId), 2);
    });

    test('updateInsurance changes data', () async {
      final id = await db.insertInsurance(
        InsuranceCompanion.insert(
          vehicleId: vehicleId,
          insuranceType: InsuranceType.comprehensive,
          provider: const Value('Insurer A'),
          startDate: DateTime(2026, 6, 1),
          expiryDate: DateTime(2027, 5, 31),
        ),
      );
      await db.updateInsurance(
        id,
        InsuranceCompanion(
          provider: const Value('Insurer B'),
          policyNumber: const Value('ALZ-77'),
          status: const Value(InsuranceStatus.claimPending),
          expiryDate: Value(DateTime(2027, 6, 30)),
        ),
      );
      final i = await db.insuranceById(id);
      expect(i!.provider, 'Insurer B');
      expect(i.policyNumber, 'ALZ-77');
      expect(i.status, InsuranceStatus.claimPending);
      expect(i.expiryDate, DateTime(2027, 6, 30));
      // Untouched fields keep their values.
      expect(i.insuranceType, InsuranceType.comprehensive);
    });

    test('deleteInsurance removes the record', () async {
      final id = await db.insertInsurance(
        InsuranceCompanion.insert(
          vehicleId: vehicleId,
          insuranceType: InsuranceType.comprehensive,
          startDate: DateTime(2026, 6, 1),
          expiryDate: DateTime(2027, 5, 31),
        ),
      );
      await db.deleteInsurance(id);
      expect(await db.insuranceById(id), isNull);
      expect(await db.countInsurancesForVehicle(vehicleId), 0);
    });

    test('cascade delete on vehicle removes insurances', () async {
      await db.insertInsurance(
        InsuranceCompanion.insert(
          vehicleId: vehicleId,
          insuranceType: InsuranceType.comprehensive,
          startDate: DateTime(2026, 6, 1),
          expiryDate: DateTime(2027, 5, 31),
        ),
      );
      expect(await db.countInsurancesForVehicle(vehicleId), 1);
      await db.deleteVehicle(vehicleId);
      expect(await db.countInsurancesForVehicle(vehicleId), 0);
    });

    test('watchInsurances returns newest-first', () async {
      await db.insertInsurance(
        InsuranceCompanion.insert(
          vehicleId: vehicleId,
          insuranceType: InsuranceType.thirdParty,
          startDate: DateTime(2024, 6, 1),
          expiryDate: DateTime(2025, 5, 31),
        ),
      );
      await db.insertInsurance(
        InsuranceCompanion.insert(
          vehicleId: vehicleId,
          insuranceType: InsuranceType.comprehensive,
          startDate: DateTime(2026, 6, 1),
          expiryDate: DateTime(2027, 5, 31),
        ),
      );
      await db.insertInsurance(
        InsuranceCompanion.insert(
          vehicleId: vehicleId,
          insuranceType: InsuranceType.roadTax,
          startDate: DateTime(2025, 6, 1),
          expiryDate: DateTime(2026, 5, 31),
        ),
      );

      final result = await db.watchInsurances(vehicleId).first;
      expect(result, hasLength(3));
      expect(result[0].startDate, DateTime(2026, 6, 1));
      expect(result[1].startDate, DateTime(2025, 6, 1));
      expect(result[2].startDate, DateTime(2024, 6, 1));
    });
  });

  group('v5 database upgrades to v9', () {
    test('creates the insurances table', () async {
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
          raw.execute(
            "INSERT INTO vehicles (make, model, plate) VALUES ('Acme', 'Hatch', 'ABC1234');",
          );
          raw.execute('PRAGMA user_version = 5;');
        },
      );

      final db = AppDatabase(executor);
      final v = await db.select(db.vehicles).getSingle();
      final id = await db.insertInsurance(
        InsuranceCompanion.insert(
          vehicleId: v.id,
          insuranceType: InsuranceType.comprehensive,
          startDate: DateTime(2026, 6, 1),
          expiryDate: DateTime(2027, 5, 31),
        ),
      );
      final i = await db.insuranceById(id);
      expect(i, isNotNull);
      expect(i!.status, InsuranceStatus.active);

      await db.close();
    });
  });

  group('InsuranceType validator', () {
    test('isValid accepts valid types', () {
      for (final t in InsuranceType.all) {
        expect(InsuranceType.isValid(t), isTrue);
      }
      expect(InsuranceType.all, hasLength(4));
    });

    test('isValid rejects invalid types', () {
      expect(InsuranceType.isValid('lifetime'), isFalse);
      expect(InsuranceType.isValid('Comprehensive'), isFalse);
      expect(InsuranceType.isValid(''), isFalse);
    });
  });

  group('InsuranceStatus validator', () {
    test('isValid accepts valid statuses', () {
      for (final s in InsuranceStatus.all) {
        expect(InsuranceStatus.isValid(s), isTrue);
      }
      expect(InsuranceStatus.all, hasLength(4));
    });

    test('isValid rejects invalid statuses', () {
      expect(InsuranceStatus.isValid('lapsed'), isFalse);
      expect(InsuranceStatus.isValid('claimed'), isFalse);
      expect(InsuranceStatus.isValid(''), isFalse);
    });
  });
}
