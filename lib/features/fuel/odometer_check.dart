import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../design/dates.dart';
import '../../widgets/confirm_save.dart';

final _km = NumberFormat.decimalPattern();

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
      '${_km.format(r.km)} km from ${fmtDate.format(r.date.toLocal())}';
  if (before != null) {
    return '${_km.format(km)} km is lower than the ${at(before)}.';
  }
  if (after != null) {
    return '${_km.format(km)} km is higher than the ${at(after)}.';
  }

  OdometerReading? last;
  for (final r in [...readings, ?car]) {
    if (DateUtils.dateOnly(r.date.toLocal()).isAfter(day)) continue;
    if (last == null || r.km > last.km) last = r;
  }
  if (last != null && km - last.km >= kOdometerJump) {
    return '${_km.format(km)} km is ${_km.format(km - last.km)} km more than '
        'the ${at(last)}.';
  }
  return null;
}

/// Asks about a reading that doesn't fit; true when it is fine to save.
/// The record being edited is left out by its id, and [was] is the reading
/// it had.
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
}) async {
  if (km == null) return true;
  final car = await db.vehicleById(vehicleId);
  final doubt = odometerDoubt(
    km,
    date,
    await db.readings(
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
  if (doubt == null) return true;
  if (!context.mounted) return false;
  return confirmSave(context, title: 'Check the odometer', message: doubt);
}
