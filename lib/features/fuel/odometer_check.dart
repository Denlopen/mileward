import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../design/dates.dart';
import '../../design/units.dart';
import '../../widgets/confirm_save.dart';
import '../../widgets/units_scope.dart';

/// Further than most cars go between two entries: likely a mistyped digit.
const kOdometerJump = 10000;

/// Entries on one day can be logged in any order, so only a gap larger than
/// a day's drive counts.
const _sameDaySlack = 1000;

/// Why [km] on [date] doesn't fit the car's other [readings], or null when
/// it does. [car] is the figure the car itself shows, if it can be trusted.
String? odometerDoubt(
  int km,
  DateTime date,
  List<OdometerReading> readings, {
  OdometerReading? car,
  Units units = Units.metric,
}) {
  final day = DateUtils.dateOnly(date);
  OdometerReading? before;
  OdometerReading? after;
  for (final r in [...readings, ?car]) {
    final on = DateUtils.dateOnly(r.date.toLocal());
    if (!on.isAfter(day)) {
      final slack = on == day ? _sameDaySlack : 0;
      if (km < r.km - slack && (before == null || r.km > before.km)) before = r;
    } else if (r != car && km > r.km && (after == null || r.km < after.km)) {
      after = r;
    }
  }
  String at(OdometerReading r) =>
      '${units.distance(r.km)} from ${fmtDate.format(r.date.toLocal())}';
  if (before != null) {
    return '${units.distance(km)} is lower than the ${at(before)}.';
  }
  if (after != null) {
    return '${units.distance(km)} is higher than the ${at(after)}.';
  }

  OdometerReading? last;
  for (final r in [...readings, ?car]) {
    if (DateUtils.dateOnly(r.date.toLocal()).isAfter(day)) continue;
    if (last == null || r.km > last.km) last = r;
  }
  if (last != null && km - last.km >= kOdometerJump) {
    return '${units.distance(km)} is ${units.distance(km - last.km)} more than '
        'the ${at(last)}.';
  }
  return null;
}

/// A vehicle's readings, and the figure it shows itself if it can be trusted.
typedef PastReadings = ({List<OdometerReading> readings, OdometerReading? car});

/// What a reading on [vehicleId] is checked against. The record being edited
/// is left out by its id, and [was] is the reading it had.
Future<PastReadings> pastReadings(
  AppDatabase db,
  int vehicleId, {
  int? was,
  int? fuelId,
  int? visitId,
  int? tyreId,
}) async {
  final car = await db.vehicleById(vehicleId);
  return (
    readings: await db.readings(
      vehicleId,
      exceptFuel: fuelId,
      exceptVisit: visitId,
      exceptTyre: tyreId,
    ),
    // The car may have taken its figure from this very record.
    car: car == null || car.odometerKm == 0 || car.odometerKm == was
        ? null
        : (date: car.odometerUpdatedAt ?? car.createdAt, km: car.odometerKm),
  );
}

/// The highest of [past] on or before [date], or null when there is none.
int? lastKm(PastReadings past, DateTime date) {
  final day = DateUtils.dateOnly(date);
  int? last;
  for (final r in [...past.readings, ?past.car]) {
    if (DateUtils.dateOnly(r.date.toLocal()).isAfter(day)) continue;
    if (last == null || r.km > last) last = r.km;
  }
  return last;
}

/// Asks about a reading that doesn't fit; true when it is fine to save.
/// The record being edited is left out by its id, and [was] is the reading
/// it had. [effect] says what else saving it changes.
Future<bool> readingIsFine(
  BuildContext context,
  AppDatabase db,
  int vehicleId, {
  required int? km,
  required DateTime date,
  int? was,
  int? fuelId,
  int? visitId,
  int? tyreId,
  String? effect,
}) async {
  if (km == null) return true;
  final units = unitsOf(context);
  final past = await pastReadings(
    db,
    vehicleId,
    was: was,
    fuelId: fuelId,
    visitId: visitId,
    tyreId: tyreId,
  );
  final doubt = odometerDoubt(
    km,
    date,
    past.readings,
    car: past.car,
    units: units,
  );
  if (doubt == null) return true;
  if (!context.mounted) return false;
  return confirmSave(
    context,
    title: 'Check the odometer',
    message: [doubt, ?effect].join(' '),
  );
}
