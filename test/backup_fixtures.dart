import 'package:drift/drift.dart';

import 'package:mileward/data/database.dart';

/// Fills every table, with every optional column set.
Future<void> seedEverything(AppDatabase db) async {
  final v = await db.insertVehicle(
    VehiclesCompanion.insert(
      make: 'Acme',
      model: 'Hatch',
      plate: 'ABC 1234',
      year: const Value(2021),
      nickname: const Value('Blue'),
      odometerKm: const Value(48210),
      odometerUpdatedAt: Value(DateTime(2026, 11, 30)),
      paintName: const Value('Ocean Blue'),
      paintArgb: const Value(0xFF2F5F8F),
      tintSource: const Value(TintSource.custom),
      customTintArgb: const Value(0xFFDCE9F5),
      serviceIntervalKm: const Value(5000),
      serviceIntervalMonths: const Value(3),
      odometerBox: const Value('0.2500,0.5000,0.6000,0.5800'),
    ),
  );
  await db.insertVehicle(
    VehiclesCompanion.insert(make: 'Acme', model: 'Sedan', plate: 'WXY 1'),
  );
  await db.insertFuelLog(
    FuelLogsCompanion.insert(
      vehicleId: v,
      date: DateTime(2026, 11, 1),
      odometerKm: 48000,
      liters: 30.5,
      pricePerLiter: 2.05,
      totalCost: 62.53,
      station: const Value('Petronas'),
      notes: const Value('full'),
    ),
  );
  await db.insertServiceVisit(
    ServiceVisitsCompanion.insert(
      vehicleId: v,
      date: DateTime(2026, 10, 1),
      odometerKm: const Value(47000),
      type: const Value(ServiceVisitType.oilChange),
      cost: const Value(200),
      discount: const Value(20),
      notes: const Value('5W-30'),
      nextDueKm: const Value(52000),
      nextDueDate: Value(DateTime(2027, 1, 1)),
    ),
  );
  await db.insertTyre(
    TyresCompanion.insert(
      vehicleId: v,
      wheelPosition: const Value(WheelPosition.frontLeft),
      brand: 'Brand A',
      model: const Value('Model 4'),
      size: const Value('185/55R15'),
      fittingDate: DateTime(2025, 6, 1),
      odometerKm: const Value(30000),
      replacementDate: Value(DateTime(2026, 6, 1)),
    ),
  );
  await db.insertBattery(
    BatteriesCompanion.insert(
      vehicleId: v,
      brand: 'Brand D',
      model: const Value('NS60'),
      capacityAh: const Value(45),
      installedDate: DateTime(2025, 1, 1),
      warrantyExpiry: Value(DateTime(2026, 7, 1)),
      removalDate: Value(DateTime(2026, 8, 1)),
    ),
  );
  await db.insertWarranty(
    WarrantiesCompanion.insert(
      vehicleId: v,
      warrantyType: WarrantyType.parts,
      provider: const Value('Acme'),
      description: const Value('Gearbox'),
      startDate: DateTime(2025, 1, 1),
      expiryDate: DateTime(2027, 1, 1),
      status: const Value(WarrantyStatus.claimed),
      notes: const Value('claim #12'),
    ),
  );
  await db.insertInsurance(
    InsuranceCompanion.insert(
      vehicleId: v,
      insuranceType: InsuranceType.comprehensive,
      provider: const Value('Insurer A'),
      policyNumber: const Value('ETQ-1'),
      vehicleDetails: const Value('ABC 1234'),
      startDate: DateTime(2026, 1, 15),
      expiryDate: DateTime(2027, 1, 14),
      status: const Value(InsuranceStatus.active),
      notes: const Value('NCD 25%'),
      premium: const Value(1250.5),
    ),
  );
  await db.insertRoadTax(
    RoadTaxCompanion.insert(
      vehicleId: v,
      roadTaxType: RoadTaxType.privateVehicle,
      expiryDate: DateTime(2027, 1, 15),
      receiptNumber: const Value('RT-1'),
      notes: const Value('MyJPJ'),
      amount: const Value(90),
    ),
  );
}

/// Every row of every table, for comparing two databases.
Future<List<Object>> snapshot(AppDatabase db) async => [
  await db.select(db.vehicles).get(),
  await db.select(db.fuelLogs).get(),
  await db.select(db.serviceVisits).get(),
  await db.select(db.tyres).get(),
  await db.select(db.batteries).get(),
  await db.select(db.warranties).get(),
  await db.select(db.insurances).get(),
  await db.select(db.roadTaxes).get(),
];
