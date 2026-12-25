import 'package:drift/drift.dart';

import '../design/units.dart';
import '../features/service/service_due.dart';
import 'database.dart';
import 'vehicle_kind.dart';

/// Before schema v13 a vehicle had one service interval, which started on a
/// guess. One the owner had changed is theirs: it becomes the due point of the
/// latest regular service. A guess is dropped.
Future<void> keepOwnIntervals(AppDatabase db) async {
  for (final v in await db.select(db.vehicles).get()) {
    final kind = VehicleKind.of(v.vehicleType);
    final guesses = {
      0, // Switched off.
      kind.serviceKm,
      Units.us.usualInterval(kind.serviceKm),
    };
    final km = guesses.contains(v.serviceIntervalKm)
        ? null
        : v.serviceIntervalKm;
    final months = {0, kind.serviceMonths}.contains(v.serviceIntervalMonths)
        ? null
        : v.serviceIntervalMonths;
    if (km == null && months == null) continue;

    final visits = await (db.select(
      db.serviceVisits,
    )..where((s) => s.vehicleId.equals(v.id))).get();
    final last = visitsByService(visits)[ServiceVisitType.general]?.first;
    if (last == null || hasDue(last)) continue;
    final at = last.odometerKm;
    await (db.update(
      db.serviceVisits,
    )..where((s) => s.id.equals(last.id))).write(
      ServiceVisitsCompanion(
        nextDueKm: Value(km == null || at == null ? null : at + km),
        nextDueDate: Value(
          months == null ? null : addMonths(last.date, months),
        ),
      ),
    );
  }
}
