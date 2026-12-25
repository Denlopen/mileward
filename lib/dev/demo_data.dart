import 'package:drift/drift.dart';

import '../data/database.dart';

/// Inserts two clearly made-up vehicles into an empty database.
/// Development only: enabled with --dart-define=MILEWARD_DEMO=true,
/// never in release builds (see main.dart).
Future<void> seedDemoData(AppDatabase db) async {
  final existing = await db.select(db.vehicles).get();
  if (existing.isNotEmpty) return;
  final hatchId = await db
      .into(db.vehicles)
      .insert(
        VehiclesCompanion.insert(
          make: 'Acme',
          model: 'Hatch',
          plate: 'ABC 1234',
          year: const Value(2021),
          odometerKm: const Value(48210),
          paintName: const Value('Ocean Blue'),
          paintArgb: const Value(0xFF2F5F8F),
        ),
      );
  final sedanId = await db
      .into(db.vehicles)
      .insert(
        VehiclesCompanion.insert(
          make: 'Acme',
          model: 'Sedan',
          plate: 'XYZ 772',
          year: const Value(2019),
          odometerKm: const Value(61034),
          paintName: const Value('Red'),
          paintArgb: const Value(0xFFB3262D),
        ),
      );

  // Demo fuel logs for Acme Hatch.
  await db.insertFuelLog(
    FuelLogsCompanion.insert(
      vehicleId: hatchId,
      date: DateTime(2026, 11, 5),
      odometerKm: 46500,
      liters: 38.4,
      pricePerLiter: 2.05,
      totalCost: 78.72,
      station: const Value('Station A'),
      notes: const Value('Full tank after road trip'),
    ),
  );
  await db.insertFuelLog(
    FuelLogsCompanion.insert(
      vehicleId: hatchId,
      date: DateTime(2026, 11, 22),
      odometerKm: 47050,
      liters: 35.2,
      pricePerLiter: 2.05,
      totalCost: 72.16,
      station: const Value('Station B'),
    ),
  );
  await db.insertFuelLog(
    FuelLogsCompanion.insert(
      vehicleId: hatchId,
      date: DateTime(2026, 12, 3),
      odometerKm: 47610,
      liters: 36.8,
      pricePerLiter: 2.05,
      totalCost: 75.44,
      station: const Value('Station A'),
    ),
  );
  await db.insertFuelLog(
    FuelLogsCompanion.insert(
      vehicleId: hatchId,
      date: DateTime(2026, 12, 17),
      odometerKm: 48210,
      liters: 38.1,
      pricePerLiter: 2.05,
      totalCost: 78.11,
      station: const Value('Station A'),
    ),
  );

  // Demo fuel logs for Acme Sedan.
  await db.insertFuelLog(
    FuelLogsCompanion.insert(
      vehicleId: sedanId,
      date: DateTime(2026, 11, 10),
      odometerKm: 59800,
      liters: 42.1,
      pricePerLiter: 2.05,
      totalCost: 86.305,
      station: const Value('Station C'),
    ),
  );
  await db.insertFuelLog(
    FuelLogsCompanion.insert(
      vehicleId: sedanId,
      date: DateTime(2026, 12, 1),
      odometerKm: 61034,
      liters: 40.5,
      pricePerLiter: 2.05,
      totalCost: 83.025,
      station: const Value('Station A'),
    ),
  );

  // Demo service visits for Acme Hatch.
  await db.insertServiceVisit(
    ServiceVisitsCompanion.insert(
      vehicleId: hatchId,
      date: DateTime(2026, 10, 15),
      odometerKm: const Value(45600),
      type: const Value('oilChange'),
      cost: const Value(85.00),
      notes: const Value('Oil and filter'),
      nextDueKm: const Value(52600),
      nextDueDate: Value(DateTime(2027, 4, 15)),
    ),
  );
  await db.insertServiceVisit(
    ServiceVisitsCompanion.insert(
      vehicleId: hatchId,
      date: DateTime(2026, 11, 28),
      odometerKm: const Value(47200),
      type: const Value('tyres'),
      cost: const Value(960.00),
      discount: const Value(50.00),
      notes: const Value('Front tyres replaced at service centre'),
    ),
  );

  // Demo service visit for Acme Sedan.
  await db.insertServiceVisit(
    ServiceVisitsCompanion.insert(
      vehicleId: sedanId,
      date: DateTime(2026, 6, 10),
      odometerKm: const Value(55000),
      type: const Value('inspection'),
      cost: const Value(120.00),
      notes: const Value('Passed'),
    ),
  );

  // Demo tyres for Acme Hatch — front set replaced, rear still original.
  await db.insertTyre(
    TyresCompanion.insert(
      vehicleId: hatchId,
      wheelPosition: const Value('frontLeft'),
      brand: 'Brand A',
      model: const Value('Model 5'),
      size: const Value('205/55R16'),
      fittingDate: DateTime(2026, 11, 28),
      odometerKm: const Value(47200),
    ),
  );
  await db.insertTyre(
    TyresCompanion.insert(
      vehicleId: hatchId,
      wheelPosition: const Value('frontRight'),
      brand: 'Brand A',
      model: const Value('Model 5'),
      size: const Value('205/55R16'),
      fittingDate: DateTime(2026, 11, 28),
      odometerKm: const Value(47200),
    ),
  );
  await db.insertTyre(
    TyresCompanion.insert(
      vehicleId: hatchId,
      wheelPosition: const Value('rearLeft'),
      brand: 'Brand A',
      model: const Value('Model 4'),
      size: const Value('205/55R16'),
      fittingDate: DateTime(2024, 3, 15),
      odometerKm: const Value(28000),
    ),
  );
  await db.insertTyre(
    TyresCompanion.insert(
      vehicleId: hatchId,
      wheelPosition: const Value('rearRight'),
      brand: 'Brand A',
      model: const Value('Model 4'),
      size: const Value('205/55R16'),
      fittingDate: DateTime(2024, 3, 15),
      odometerKm: const Value(28000),
    ),
  );

  // Demo insurance for Acme Hatch — current comprehensive policy, and
  // last year's third-party policy (expired).
  await db.insertInsurance(
    InsuranceCompanion.insert(
      vehicleId: hatchId,
      insuranceType: InsuranceType.comprehensive,
      provider: const Value('Insurer A'),
      policyNumber: const Value('P-2026-118204'),
      vehicleDetails: const Value('ABC 1234'),
      startDate: DateTime(2026, 6, 1),
      expiryDate: DateTime(2027, 5, 31),
      status: const Value(InsuranceStatus.active),
      notes: const Value('Includes windscreen cover'),
    ),
  );
  await db.insertInsurance(
    InsuranceCompanion.insert(
      vehicleId: hatchId,
      insuranceType: InsuranceType.thirdParty,
      provider: const Value('Insurer C'),
      policyNumber: const Value('P-2025-55712'),
      vehicleDetails: const Value('ABC 1234'),
      startDate: DateTime(2025, 6, 1),
      expiryDate: DateTime(2026, 5, 31),
      status: const Value(InsuranceStatus.expired),
    ),
  );

  // Demo road tax for Acme Hatch — valid, expiring in ~6 months.
  await db.insertRoadTax(
    RoadTaxCompanion.insert(
      vehicleId: hatchId,
      roadTaxType: RoadTaxType.privateVehicle,
      expiryDate: DateTime(2027, 6, 1),
      receiptNumber: const Value('RT-2026-884321'),
      notes: const Value('Renewed online'),
    ),
  );

  // Demo battery and warranty for Acme Hatch.
  await db.insertBattery(
    BatteriesCompanion.insert(
      vehicleId: hatchId,
      brand: 'Brand C',
      installedDate: DateTime(2025, 9, 12),
      warrantyExpiry: Value(DateTime(2027, 3, 12)),
    ),
  );
  await db.insertWarranty(
    WarrantiesCompanion.insert(
      vehicleId: hatchId,
      warrantyType: 'manufacturer',
      startDate: DateTime(2021, 4, 1),
      expiryDate: DateTime(2027, 4, 1),
    ),
  );

  // Demo tyres for Acme Sedan — all four still active.
  await db.insertTyre(
    TyresCompanion.insert(
      vehicleId: sedanId,
      wheelPosition: const Value('frontLeft'),
      brand: 'Brand B',
      model: const Value('Model T'),
      size: const Value('205/55R16'),
      fittingDate: DateTime(2025, 8, 20),
      odometerKm: const Value(52000),
    ),
  );
  await db.insertTyre(
    TyresCompanion.insert(
      vehicleId: sedanId,
      wheelPosition: const Value('frontRight'),
      brand: 'Brand B',
      model: const Value('Model T'),
      size: const Value('205/55R16'),
      fittingDate: DateTime(2025, 8, 20),
      odometerKm: const Value(52000),
    ),
  );
  await db.insertTyre(
    TyresCompanion.insert(
      vehicleId: sedanId,
      wheelPosition: const Value('rearLeft'),
      brand: 'Brand B',
      model: const Value('Model T'),
      size: const Value('205/55R16'),
      fittingDate: DateTime(2025, 8, 20),
      odometerKm: const Value(52000),
    ),
  );
  await db.insertTyre(
    TyresCompanion.insert(
      vehicleId: sedanId,
      wheelPosition: const Value('rearRight'),
      brand: 'Brand B',
      model: const Value('Model T'),
      size: const Value('205/55R16'),
      fittingDate: DateTime(2025, 8, 20),
      odometerKm: const Value(52000),
    ),
  );
}
