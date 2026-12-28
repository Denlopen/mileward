import 'dart:ui' show Rect;

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'odometer_box.dart';
import 'own_intervals.dart';

part 'database.g.dart';

/// Where a vehicle's app tint comes from.
abstract final class TintSource {
  /// Derived from the car's factory paint ([Vehicles.paintArgb]).
  static const paint = 'paint';

  /// A colour the user picked ([Vehicles.customTintArgb]).
  static const custom = 'custom';
}

/// Default service interval in km for new vehicles.
const kDefaultServiceIntervalKm = 10000;

/// Default service interval in months for new vehicles.
const kDefaultServiceIntervalMonths = 6;

/// A vehicle the user keeps a logbook for.
class Vehicles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get make => text().withLength(min: 1, max: 60)();
  TextColumn get model => text().withLength(min: 1, max: 60)();
  IntColumn get year => integer().nullable()();
  TextColumn get plate => text().withLength(min: 1, max: 20)();
  TextColumn get nickname => text().nullable()();

  /// e.g. petrol, diesel, hybrid, electric.
  TextColumn get fuelType => text().withDefault(const Constant('petrol'))();
  IntColumn get odometerKm => integer().withDefault(const Constant(0))();
  DateTimeColumn get odometerUpdatedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  // --- Appearance (schema v2) ---

  /// Paint name as the owner knows it, e.g. "Ocean Blue".
  TextColumn get paintName => text().nullable()();

  /// Factory paint colour as 0xAARRGGBB.
  IntColumn get paintArgb => integer().nullable()();

  /// [TintSource.paint] or [TintSource.custom].
  TextColumn get tintSource =>
      text().withDefault(const Constant(TintSource.paint))();

  /// User-picked tint colour as 0xAARRGGBB (used when tintSource is custom).
  IntColumn get customTintArgb => integer().nullable()();

  // --- Service reminders (schema v5 to v12) ---
  // Not used since: each visit says when the next one is due. Kept so older
  // logbooks and backups still open; see keepOwnIntervals.

  /// Service interval (km). Default 10 000. Set 0 to disable km-based
  /// reminder; otherwise at least 1000.
  IntColumn get serviceIntervalKm =>
      integer().withDefault(const Constant(kDefaultServiceIntervalKm))();

  /// Service interval (months). Default 6. Set 0 to disable months-based
  /// reminder; otherwise at least 1.
  IntColumn get serviceIntervalMonths =>
      integer().withDefault(const Constant(kDefaultServiceIntervalMonths))();

  /// The name of a `VehicleKind` (schema v12). Chosen once, when it is added.
  TextColumn get vehicleType => text().withDefault(const Constant('car'))();

  /// Where the odometer was in the last dashboard photo (schema v14), as
  /// written by `writeOdometerBox`. Null until one has been scanned.
  TextColumn get odometerBox => text().nullable()();
}

/// A fuel fill-up for one vehicle.
class FuelLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get vehicleId =>
      integer().references(Vehicles, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get date => dateTime()();
  IntColumn get odometerKm => integer()();
  RealColumn get liters => real()();
  RealColumn get pricePerLiter => real()();
  RealColumn get totalCost => real()();
  TextColumn get station => text().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Kind of work done at a service/repair visit.
abstract final class ServiceVisitType {
  static const oilChange = 'oilChange';
  static const tyres = 'tyres';
  static const brakePads = 'brakePads';
  static const battery = 'battery';
  static const coolant = 'coolant';
  static const transmission = 'transmission';
  static const chain = 'chain';
  static const sparkPlug = 'sparkPlug';
  static const alignment = 'alignment';
  static const airFilter = 'airFilter';
  static const cabinFilter = 'cabinFilter';
  static const fuelFilter = 'fuelFilter';
  static const airCon = 'airCon';
  static const wipers = 'wipers';
  static const suspension = 'suspension';
  static const clutch = 'clutch';
  static const valves = 'valves';
  static const inspection = 'inspection';
  static const general = 'general';

  static const all = [
    oilChange,
    tyres,
    brakePads,
    battery,
    coolant,
    transmission,
    chain,
    sparkPlug,
    alignment,
    airFilter,
    cabinFilter,
    fuelFilter,
    airCon,
    wipers,
    suspension,
    clutch,
    valves,
    inspection,
    general,
  ];

  /// The visits that count as a regular service and restart its countdown.
  static const regular = [oilChange, general];
}

/// What the odometer said on a day.
typedef OdometerReading = ({DateTime date, int km});

/// A service or repair visit for one vehicle (schema v4).
class ServiceVisits extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get vehicleId =>
      integer().references(Vehicles, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get date => dateTime()();
  IntColumn get odometerKm => integer().nullable()();

  /// One of [ServiceVisitType], or a name of the owner's own.
  TextColumn get type => text().nullable()();

  /// Total cost in local currency, before [discount].
  RealColumn get cost => real().nullable()();

  /// Discount amount in local currency.
  RealColumn get discount => real().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// When the next one of this kind is due, as the owner entered it (schema
  /// v13): an odometer reading, a day, both or neither.
  IntColumn get nextDueKm => integer().nullable()();
  DateTimeColumn get nextDueDate => dateTime().nullable()();
}

/// Warranty types for a vehicle.
abstract final class WarrantyType {
  static const manufacturer = 'manufacturer';
  static const parts = 'parts';
  static const tyre = 'tyre';
  static const battery = 'battery';
  static const extended = 'extended';

  static const all = [manufacturer, parts, tyre, battery, extended];
  static bool isValid(String v) => all.contains(v);
}

/// Warranty status values.
abstract final class WarrantyStatus {
  static const active = 'active';
  static const expired = 'expired';
  static const claimed = 'claimed';

  static const all = [active, expired, claimed];
  static bool isValid(String v) => all.contains(v);
}

/// A warranty covering one vehicle (schema v8).
class Warranties extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get vehicleId =>
      integer().references(Vehicles, #id, onDelete: KeyAction.cascade)();
  TextColumn get warrantyType => text()();
  TextColumn get provider => text().nullable()();
  TextColumn get description => text().nullable()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get expiryDate => dateTime()();
  TextColumn get status =>
      text().withDefault(const Constant(WarrantyStatus.active))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Insurance (and road tax) cover types for a vehicle.
abstract final class InsuranceType {
  static const roadTax = 'roadTax';
  static const comprehensive = 'comprehensive';
  static const thirdParty = 'thirdParty';
  static const fireAndTheft = 'fireAndTheft';

  static const all = [roadTax, comprehensive, thirdParty, fireAndTheft];
  static bool isValid(String v) => all.contains(v);
}

/// Insurance status values.
abstract final class InsuranceStatus {
  static const active = 'active';
  static const expired = 'expired';
  static const cancelled = 'cancelled';
  static const claimPending = 'claimPending';

  static const all = [active, expired, cancelled, claimPending];
  static bool isValid(String v) => all.contains(v);
}

/// An insurance policy or road tax for one vehicle (schema v9).
///
/// Rows are [Insurance]; the companion is [InsuranceCompanion].
@DataClassName('Insurance', companion: 'InsuranceCompanion')
class Insurances extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get vehicleId =>
      integer().references(Vehicles, #id, onDelete: KeyAction.cascade)();

  /// One of [InsuranceType], enforced by a CHECK constraint.
  TextColumn get insuranceType =>
      // ignore: recursive_getters
      text().check(insuranceType.isIn(InsuranceType.all))();

  /// Insurance company.
  TextColumn get provider => text().nullable()();
  TextColumn get policyNumber => text().nullable()();

  /// Free text such as the licence plate or chassis number on the policy.
  TextColumn get vehicleDetails => text().nullable()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get expiryDate => dateTime()();

  /// One of [InsuranceStatus], enforced by a CHECK constraint.
  TextColumn get status => text()
      .withDefault(const Constant(InsuranceStatus.active))
      // ignore: recursive_getters
      .check(status.isIn(InsuranceStatus.all))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// Premium paid for this policy in local currency (schema v11, optional).
  RealColumn get premium => real().nullable()();
}

/// Road tax types for a vehicle.
abstract final class RoadTaxType {
  static const privateVehicle = 'privateVehicle';
  static const commercialVehicle = 'commercialVehicle';
  static const motorcycle = 'motorcycle';

  static const all = [privateVehicle, commercialVehicle, motorcycle];
  static bool isValid(String v) => all.contains(v);
}

/// Road tax for a vehicle (schema v10).
@DataClassName('RoadTax', companion: 'RoadTaxCompanion')
class RoadTaxes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get vehicleId =>
      integer().references(Vehicles, #id, onDelete: KeyAction.cascade)();

  /// One of [RoadTaxType], enforced by a CHECK constraint.
  TextColumn get roadTaxType =>
      // ignore: recursive_getters
      text().check(roadTaxType.isIn(RoadTaxType.all))();

  /// When the road tax expires.
  DateTimeColumn get expiryDate => dateTime()();

  /// Receipt / payment reference (optional).
  TextColumn get receiptNumber => text().nullable()();

  /// Free text notes (optional).
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// Amount paid in local currency (schema v11, optional).
  RealColumn get amount => real().nullable()();
}

/// Valid tyre wheel positions on a vehicle.
abstract final class WheelPosition {
  static const frontLeft = 'frontLeft';
  static const frontRight = 'frontRight';
  static const rearLeft = 'rearLeft';
  static const rearRight = 'rearRight';

  /// On two wheels.
  static const front = 'front';
  static const rear = 'rear';

  static const all = [frontLeft, frontRight, rearLeft, rearRight];
  static const two = [front, rear];

  static bool isValid(String v) => all.contains(v) || two.contains(v);
}

/// A tyre mounted on a vehicle's wheel position (schema v6).
class Tyres extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get vehicleId =>
      integer().references(Vehicles, #id, onDelete: KeyAction.cascade)();
  TextColumn get wheelPosition => text().nullable()(); // one of [WheelPosition]
  TextColumn get brand => text()();
  TextColumn get model => text().nullable()();
  TextColumn get size => text().nullable()(); // e.g. '205/55R16'
  DateTimeColumn get fittingDate => dateTime()();
  IntColumn get odometerKm => integer().nullable()(); // mileage at fitting
  DateTimeColumn get replacementDate => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// A battery installed on a vehicle (schema v7).
class Batteries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get vehicleId =>
      integer().references(Vehicles, #id, onDelete: KeyAction.cascade)();
  TextColumn get brand => text()();
  TextColumn get model => text().nullable()();
  IntColumn get capacityAh =>
      integer().nullable()(); // e.g. 45 for a 45 Ah battery
  DateTimeColumn get installedDate => dateTime()();
  DateTimeColumn get warrantyExpiry => dateTime().nullable()();
  DateTimeColumn get removalDate => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(
  tables: [
    Vehicles,
    FuelLogs,
    ServiceVisits,
    Tyres,
    Batteries,
    Warranties,
    Insurances,
    RoadTaxes,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'mileward'));

  @override
  int get schemaVersion => 14;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(vehicles, vehicles.paintName);
        await m.addColumn(vehicles, vehicles.paintArgb);
        await m.addColumn(vehicles, vehicles.tintSource);
        await m.addColumn(vehicles, vehicles.customTintArgb);
      }
      if (from < 3) {
        await m.createTable(fuelLogs);
      }
      if (from < 4) {
        await m.createTable(serviceVisits);
      }
      if (from < 5) {
        await m.addColumn(vehicles, vehicles.serviceIntervalKm);
        await m.addColumn(vehicles, vehicles.serviceIntervalMonths);
      }
      if (from < 6) {
        await m.createTable(tyres);
      }
      if (from < 7) {
        await m.createTable(batteries);
      }
      if (from < 8) {
        await m.createTable(warranties);
      }
      if (from < 9) {
        await m.createTable(insurances);
      }
      if (from < 10) {
        await m.createTable(roadTaxes);
      }
      if (from < 11) {
        // Tables created above already have these columns; only add them
        // to tables that existed before this upgrade.
        if (from >= 9) await m.addColumn(insurances, insurances.premium);
        if (from >= 10) await m.addColumn(roadTaxes, roadTaxes.amount);
      }
      if (from < 12) {
        // Everything logged so far was kept as a car.
        await m.addColumn(vehicles, vehicles.vehicleType);
      }
      if (from < 14) {
        // Ahead of v13, which reads whole vehicles.
        await m.addColumn(vehicles, vehicles.odometerBox);
      }
      if (from < 13) {
        if (from >= 4) {
          await m.addColumn(serviceVisits, serviceVisits.nextDueKm);
          await m.addColumn(serviceVisits, serviceVisits.nextDueDate);
        }
        await keepOwnIntervals(this);
      }
    },
    // SQLite ignores ON DELETE CASCADE unless foreign keys are switched on
    // for every connection.
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Stream<List<Vehicle>> watchVehicles() => (select(
    vehicles,
  )..orderBy([(v) => OrderingTerm.asc(v.createdAt)])).watch();

  Future<Vehicle?> vehicleById(int id) =>
      (select(vehicles)..where((v) => v.id.equals(id))).getSingleOrNull();

  Future<int> insertVehicle(VehiclesCompanion v) => into(vehicles).insert(v);

  Future<void> updateVehicle(int id, VehiclesCompanion v) =>
      (update(vehicles)..where((t) => t.id.equals(id))).write(v);

  Future<void> deleteVehicle(int id) =>
      (delete(vehicles)..where((t) => t.id.equals(id))).go();

  /// Whether another vehicle already uses [plate] (already normalised).
  Future<bool> plateExists(String plate, {int? exceptId}) async {
    final q = select(vehicles)..where((v) => v.plate.equals(plate));
    if (exceptId != null) q.where((v) => v.id.equals(exceptId).not());
    return (await q.get()).isNotEmpty;
  }

  /// Saves the choice from the Theme colour sheet. The paint is the car's own
  /// and stays as it is.
  Future<void> updateAppearance(
    int vehicleId, {
    required String tintSource,
    int? customTintArgb,
  }) {
    return (update(vehicles)..where((v) => v.id.equals(vehicleId))).write(
      VehiclesCompanion(
        tintSource: Value(tintSource),
        customTintArgb: Value(customTintArgb),
      ),
    );
  }

  /// Remembers where the odometer is on [vehicleId]'s dashboard, in fractions
  /// of the photo, for its next scan.
  Future<void> saveOdometerBox(int vehicleId, Rect box) => updateVehicle(
    vehicleId,
    VehiclesCompanion(odometerBox: Value(writeOdometerBox(box))),
  );

  /// Whether any amount of money has been logged, for any car.
  Future<bool> hasAmounts() => customSelect(
    'SELECT EXISTS(SELECT 1 FROM fuel_logs) '
    'OR EXISTS(SELECT 1 FROM service_visits WHERE cost IS NOT NULL) '
    'OR EXISTS(SELECT 1 FROM ${insurances.actualTableName} '
    'WHERE premium IS NOT NULL) '
    'OR EXISTS(SELECT 1 FROM ${roadTaxes.actualTableName} '
    'WHERE amount IS NOT NULL) AS found',
    readsFrom: {fuelLogs, serviceVisits, insurances, roadTaxes},
  ).map((row) => row.read<bool>('found')).getSingle();

  // --- Odometer ---

  /// The highest reading in [vehicleId]'s fill-ups, visits and tyres.
  Future<int?> _highestReading(int vehicleId) => customSelect(
    'SELECT MAX(km) AS km FROM ('
    'SELECT odometer_km AS km FROM fuel_logs WHERE vehicle_id = ?1 '
    'UNION ALL SELECT odometer_km FROM service_visits WHERE vehicle_id = ?1 '
    'UNION ALL SELECT odometer_km FROM tyres WHERE vehicle_id = ?1)',
    variables: [Variable<int>(vehicleId)],
    readsFrom: {fuelLogs, serviceVisits, tyres},
  ).map((row) => row.readNullable<int>('km')).getSingle();

  /// Every odometer reading logged for [vehicleId], leaving out the record
  /// being edited.
  Future<List<OdometerReading>> readings(
    int vehicleId, {
    int? exceptFuel,
    int? exceptVisit,
    int? exceptTyre,
  }) => customSelect(
    'SELECT date AS day, odometer_km AS km FROM fuel_logs '
    'WHERE vehicle_id = ?1 AND id IS NOT ?2 '
    'UNION ALL SELECT date, odometer_km FROM service_visits '
    'WHERE vehicle_id = ?1 AND id IS NOT ?3 AND odometer_km IS NOT NULL '
    'UNION ALL SELECT fitting_date, odometer_km FROM tyres '
    'WHERE vehicle_id = ?1 AND id IS NOT ?4 AND odometer_km IS NOT NULL',
    variables: [
      Variable<int>(vehicleId),
      Variable<int>(exceptFuel),
      Variable<int>(exceptVisit),
      Variable<int>(exceptTyre),
    ],
    readsFrom: {fuelLogs, serviceVisits, tyres},
  ).map((r) => (date: r.read<DateTime>('day'), km: r.read<int>('km'))).get();

  /// Runs [write] on a record of [vehicleId] and keeps the car's odometer in
  /// step: a higher reading [now] moves it up. If the car got its figure
  /// from the reading this record had [before], correcting or deleting the
  /// record brings it back to the highest one left; other edits leave it be.
  Future<T> _withReading<T>(
    int vehicleId,
    Future<T> Function() write, {
    int? before,
    int? now,
  }) => transaction(() async {
    final result = await write();
    final car = await vehicleById(vehicleId);
    if (car == null) return result;
    final km = before == car.odometerKm && before != now
        ? await _highestReading(vehicleId)
        : (now != null && now > car.odometerKm ? now : null);
    if (km != null && km != car.odometerKm) {
      await updateVehicle(
        vehicleId,
        VehiclesCompanion(
          odometerKm: Value(km),
          odometerUpdatedAt: Value(DateTime.now()),
        ),
      );
    }
    return result;
  });

  // --- Fuel logs ---

  Stream<List<FuelLog>> watchFuelLogs(int vehicleId) =>
      (select(fuelLogs)
            ..where((f) => f.vehicleId.equals(vehicleId))
            ..orderBy([
              (f) => OrderingTerm.desc(f.date),
              (f) => OrderingTerm.desc(f.id),
            ]))
          .watch();

  Future<FuelLog?> fuelLogById(int id) =>
      (select(fuelLogs)..where((f) => f.id.equals(id))).getSingleOrNull();

  Future<int> insertFuelLog(FuelLogsCompanion log) => _withReading(
    log.vehicleId.value,
    () => into(fuelLogs).insert(log),
    now: log.odometerKm.value,
  );

  Future<void> updateFuelLog(int id, FuelLogsCompanion log) async {
    final old = await fuelLogById(id);
    if (old == null) return;
    await _withReading(
      old.vehicleId,
      () => (update(fuelLogs)..where((f) => f.id.equals(id))).write(log),
      before: old.odometerKm,
      now: log.odometerKm.present ? log.odometerKm.value : null,
    );
  }

  Future<void> deleteFuelLog(int id) async {
    final old = await fuelLogById(id);
    if (old == null) return;
    await _withReading(
      old.vehicleId,
      () => (delete(fuelLogs)..where((f) => f.id.equals(id))).go(),
      before: old.odometerKm,
    );
  }

  /// Sum of totalCost for fuel logs in [vehicleId].
  Future<double> sumCost(int vehicleId) {
    final expr = fuelLogs.totalCost.sum();
    return (selectOnly(fuelLogs)
          ..addColumns([expr])
          ..where(fuelLogs.vehicleId.equals(vehicleId)))
        .map((row) => row.read(expr)!)
        .getSingle();
  }

  // --- Service visits ---

  Stream<List<ServiceVisit>> watchServiceVisits(int vehicleId) =>
      (select(serviceVisits)
            ..where((s) => s.vehicleId.equals(vehicleId))
            ..orderBy([
              (s) => OrderingTerm.desc(s.date),
              (s) => OrderingTerm.desc(s.id),
            ]))
          .watch();

  Future<ServiceVisit?> serviceVisitById(int id) =>
      (select(serviceVisits)..where((s) => s.id.equals(id))).getSingleOrNull();

  Future<int> insertServiceVisit(ServiceVisitsCompanion visit) => _withReading(
    visit.vehicleId.value,
    () => into(serviceVisits).insert(visit),
    now: visit.odometerKm.present ? visit.odometerKm.value : null,
  );

  Future<void> updateServiceVisit(int id, ServiceVisitsCompanion visit) async {
    final old = await serviceVisitById(id);
    if (old == null) return;
    await _withReading(
      old.vehicleId,
      () => (update(serviceVisits)..where((s) => s.id.equals(id))).write(visit),
      before: old.odometerKm,
      now: visit.odometerKm.present ? visit.odometerKm.value : null,
    );
  }

  Future<void> deleteServiceVisit(int id) async {
    final old = await serviceVisitById(id);
    if (old == null) return;
    await _withReading(
      old.vehicleId,
      () => (delete(serviceVisits)..where((s) => s.id.equals(id))).go(),
      before: old.odometerKm,
    );
  }

  // --- Tyres ---

  Stream<List<Tyre>> watchTyres(int vehicleId) =>
      (select(tyres)
            ..where((t) => t.vehicleId.equals(vehicleId))
            ..orderBy([
              (t) => OrderingTerm.desc(t.fittingDate),
              (t) => OrderingTerm.desc(t.id),
            ]))
          .watch();

  Future<int> insertTyre(TyresCompanion tyre) => _withReading(
    tyre.vehicleId.value,
    () => into(tyres).insert(tyre),
    now: tyre.odometerKm.present ? tyre.odometerKm.value : null,
  );

  Future<void> updateTyre(int id, TyresCompanion tyre) async {
    final old = await tyreById(id);
    if (old == null) return;
    await _withReading(
      old.vehicleId,
      () => (update(tyres)..where((t) => t.id.equals(id))).write(tyre),
      before: old.odometerKm,
      now: tyre.odometerKm.present ? tyre.odometerKm.value : null,
    );
  }

  Future<void> deleteTyre(int id) async {
    final old = await tyreById(id);
    if (old == null) return;
    await _withReading(
      old.vehicleId,
      () => (delete(tyres)..where((t) => t.id.equals(id))).go(),
      before: old.odometerKm,
    );
  }

  Future<Tyre?> tyreById(int id) =>
      (select(tyres)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> countTyresForVehicle(int vehicleId) {
    final expr = tyres.id.count();
    return (selectOnly(tyres)
          ..addColumns([expr])
          ..where(tyres.vehicleId.equals(vehicleId)))
        .map((row) => row.read(expr)!)
        .getSingle();
  }

  // --- Warranties ---

  Stream<List<Warranty>> watchWarranties(int vehicleId) =>
      (select(warranties)
            ..where((w) => w.vehicleId.equals(vehicleId))
            ..orderBy([
              (w) => OrderingTerm.desc(w.startDate),
              (w) => OrderingTerm.desc(w.id),
            ]))
          .watch();

  Future<int> insertWarranty(WarrantiesCompanion w) =>
      into(warranties).insert(w);

  Future<void> updateWarranty(int id, WarrantiesCompanion w) =>
      (update(warranties)..where((t) => t.id.equals(id))).write(w);

  Future<void> deleteWarranty(int id) =>
      (delete(warranties)..where((t) => t.id.equals(id))).go();

  Future<Warranty?> warrantyById(int id) =>
      (select(warranties)..where((t) => t.id.equals(id))).getSingleOrNull();

  // --- Insurance ---

  Stream<List<Insurance>> watchInsurances(int vehicleId) =>
      (select(insurances)
            ..where((i) => i.vehicleId.equals(vehicleId))
            ..orderBy([
              (i) => OrderingTerm.desc(i.startDate),
              (i) => OrderingTerm.desc(i.id),
            ]))
          .watch();

  Future<int> insertInsurance(InsuranceCompanion i) =>
      into(insurances).insert(i);

  Future<void> updateInsurance(int id, InsuranceCompanion i) =>
      (update(insurances)..where((t) => t.id.equals(id))).write(i);

  Future<void> deleteInsurance(int id) =>
      (delete(insurances)..where((t) => t.id.equals(id))).go();

  Future<Insurance?> insuranceById(int id) =>
      (select(insurances)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> countInsurancesForVehicle(int vehicleId) {
    final expr = insurances.id.count();
    return (selectOnly(insurances)
          ..addColumns([expr])
          ..where(insurances.vehicleId.equals(vehicleId)))
        .map((row) => row.read(expr)!)
        .getSingle();
  }

  // --- Road taxes ---

  Stream<List<RoadTax>> watchRoadTaxes(int vehicleId) =>
      (select(roadTaxes)
            ..where((r) => r.vehicleId.equals(vehicleId))
            ..orderBy([
              (r) => OrderingTerm.desc(r.expiryDate),
              (r) => OrderingTerm.desc(r.id),
            ]))
          .watch();

  Future<int> insertRoadTax(RoadTaxCompanion r) => into(roadTaxes).insert(r);

  Future<void> updateRoadTax(int id, RoadTaxCompanion r) =>
      (update(roadTaxes)..where((t) => t.id.equals(id))).write(r);

  Future<void> deleteRoadTax(int id) =>
      (delete(roadTaxes)..where((t) => t.id.equals(id))).go();

  Future<RoadTax?> roadTaxById(int id) =>
      (select(roadTaxes)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> countRoadTaxesForVehicle(int vehicleId) {
    final expr = roadTaxes.id.count();
    return (selectOnly(roadTaxes)
          ..addColumns([expr])
          ..where(roadTaxes.vehicleId.equals(vehicleId)))
        .map((row) => row.read(expr)!)
        .getSingle();
  }

  // --- Batteries ---

  Stream<List<Battery>> watchBatteries(int vehicleId) =>
      (select(batteries)
            ..where((b) => b.vehicleId.equals(vehicleId))
            ..orderBy([(b) => OrderingTerm.desc(b.installedDate)]))
          .watch();

  Future<int> insertBattery(BatteriesCompanion battery) =>
      into(batteries).insert(battery);

  Future<void> updateBattery(int id, BatteriesCompanion battery) =>
      (update(batteries)..where((b) => b.id.equals(id))).write(battery);

  Future<void> deleteBattery(int id) =>
      (delete(batteries)..where((b) => b.id.equals(id))).go();

  Future<Battery?> batteryById(int id) =>
      (select(batteries)..where((b) => b.id.equals(id))).getSingleOrNull();

  // --- Reminders and estimates ---

  /// Estimate of the km (and money) left until the next fill-up for
  /// [vehicleId], from the user's own fill-up history only.
  ///
  /// The usual gap is the average distance between consecutive fill-ups
  /// (ordered by odometer). Remaining km is that gap minus the km driven
  /// since the latest fill-up. Cost is remaining km times the measured fuel
  /// cost per km (full-tank method: each fill-up pays for the distance since
  /// the previous one).
  ///
  /// Returns (null, null) when there is no measured distance yet (fewer than
  /// two fill-ups at different odometer readings) or when the usual gap has
  /// already been exceeded. Nothing is assumed: no tank size, no default
  /// economy.
  Future<(double?, int?)> computeNextFuelEstimate(int vehicleId) async {
    final vehicle = await vehicleById(vehicleId);
    if (vehicle == null) return (null, null);
    final logs =
        await (select(fuelLogs)
              ..where((f) => f.vehicleId.equals(vehicleId))
              ..orderBy([
                (f) => OrderingTerm.asc(f.odometerKm),
                (f) => OrderingTerm.asc(f.date),
                (f) => OrderingTerm.asc(f.id),
              ]))
            .get();

    var distance = 0;
    var gaps = 0;
    var costForDistance = 0.0;
    for (var i = 1; i < logs.length; i++) {
      final d = logs[i].odometerKm - logs[i - 1].odometerKm;
      if (d > 0) {
        distance += d;
        gaps++;
        costForDistance += logs[i].totalCost;
      }
    }
    if (gaps == 0) return (null, null);

    final usualGap = distance / gaps;
    final costPerKm = costForDistance / distance;

    // A stale vehicle odometer (below the last fill-up) counts as 0 km driven.
    final lastKm = logs.last.odometerKm;
    final driven = vehicle.odometerKm - lastKm;
    final remaining = (usualGap - (driven > 0 ? driven : 0)).round();
    if (remaining < 0) return (null, null);
    return (remaining * costPerKm, remaining);
  }
}

/// [date] plus [months] calendar months, clamping the day to the target
/// month's length (31 Jan + 1 month = 28/29 Feb). Keeps the time of day.
DateTime addMonths(DateTime date, int months) {
  final monthIndex = date.month - 1 + months;
  final year = date.year + (monthIndex / 12).floor();
  final month = monthIndex % 12 + 1;
  final daysInMonth = DateTime(year, month + 1, 0).day;
  final day = date.day > daysInMonth ? daysInMonth : date.day;
  final build = date.isUtc ? DateTime.utc : DateTime.new;
  return build(
    year,
    month,
    day,
    date.hour,
    date.minute,
    date.second,
    date.millisecond,
    date.microsecond,
  );
}
