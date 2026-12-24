import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database.dart';
import 'vehicle_kind.dart';

/// Single app-wide database. Overridden with an in-memory DB in tests.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final vehiclesProvider = StreamProvider<List<Vehicle>>(
  (ref) => ref.watch(databaseProvider).watchVehicles(),
);

/// Which vehicle the user is looking at (null = first one).
class SelectedVehicleId extends Notifier<int?> {
  @override
  int? build() => null;

  void select(int id) => state = id;
}

final selectedVehicleIdProvider = NotifierProvider<SelectedVehicleId, int?>(
  SelectedVehicleId.new,
);

/// The vehicle whose tint themes the app, or null when there are none.
final activeVehicleProvider = Provider<Vehicle?>((ref) {
  final list = ref.watch(vehiclesProvider).value ?? const <Vehicle>[];
  if (list.isEmpty) return null;
  final id = ref.watch(selectedVehicleIdProvider);
  return list.firstWhere((v) => v.id == id, orElse: () => list.first);
});

/// What kind of vehicle this is; a car until it is loaded.
final vehicleKindProvider = Provider.autoDispose.family<VehicleKind, int>((
  ref,
  vehicleId,
) {
  final list = ref.watch(vehiclesProvider).value ?? const <Vehicle>[];
  return VehicleKind.of(
    list.where((v) => v.id == vehicleId).firstOrNull?.vehicleType,
  );
});

/// Provider that watches all fuel logs for a given vehicle, newest first.
final fuelLogsProvider = StreamProvider.autoDispose.family<List<FuelLog>, int>((
  ref,
  vehicleId,
) {
  final db = ref.watch(databaseProvider);
  return db.watchFuelLogs(vehicleId);
});

/// Provider that watches all service visits for a given vehicle, newest first.
final serviceVisitsProvider = StreamProvider.autoDispose
    .family<List<ServiceVisit>, int>((ref, vehicleId) {
      final db = ref.watch(databaseProvider);
      return db.watchServiceVisits(vehicleId);
    });

/// Provider that watches all tyres for a given vehicle, newest-first.
final tyresProvider = StreamProvider.autoDispose.family<List<Tyre>, int>((
  ref,
  vehicleId,
) {
  final db = ref.watch(databaseProvider);
  return db.watchTyres(vehicleId);
});

/// Provider that watches all batteries for a given vehicle, newest-first.
final batteriesProvider = StreamProvider.autoDispose.family<List<Battery>, int>(
  (ref, vehicleId) {
    final db = ref.watch(databaseProvider);
    return db.watchBatteries(vehicleId);
  },
);

/// Provider that watches all warranties for a vehicle, newest-first.
final warrantiesProvider = StreamProvider.autoDispose
    .family<List<Warranty>, int>((ref, vehicleId) {
      return ref.watch(databaseProvider).watchWarranties(vehicleId);
    });

/// Provider that watches all insurance records for a vehicle, newest-first.
final insurancesProvider = StreamProvider.autoDispose
    .family<List<Insurance>, int>((ref, vehicleId) {
      final db = ref.watch(databaseProvider);
      return db.watchInsurances(vehicleId);
    });

/// Provider that watches all road tax records for a vehicle, newest-first.
final roadTaxesProvider = StreamProvider.autoDispose.family<List<RoadTax>, int>(
  (ref, vehicleId) {
    final db = ref.watch(databaseProvider);
    return db.watchRoadTaxes(vehicleId);
  },
);

/// Next service for a vehicle: (due date, km remaining). Recomputed when the
/// vehicle or its service visits change. Both null when nothing is known.
final serviceDueProvider = FutureProvider.autoDispose
    .family<(DateTime?, int?), int>((ref, vehicleId) {
      ref.watch(serviceVisitsProvider(vehicleId));
      ref.watch(vehiclesProvider);
      return ref.watch(databaseProvider).computeNextServiceDue(vehicleId);
    });
