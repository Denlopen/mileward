/// Pure rules for the battery form. No widgets, easy to test.
library;

import '../../data/database.dart';

/// What fitting a battery on [installed] does to the car's [others]: [off]
/// come out that day. If a newer battery has gone in since, this one is the
/// old one: nothing comes out and it was itself [removed] that day. A
/// battery entered with its own removal date changes nothing.
({List<Battery> off, DateTime? removed}) fitBattery(
  DateTime installed,
  List<Battery> others, {
  DateTime? removed,
}) {
  if (removed != null) return (off: const [], removed: removed);
  DateTime? next;
  for (final b in others) {
    final on = b.installedDate;
    if (!on.isAfter(installed)) continue;
    if (next == null || on.isBefore(next)) next = on;
  }
  if (next != null) return (off: const [], removed: next);
  return (
    off: [
      for (final b in others)
        if (b.removalDate == null) b,
    ],
    removed: null,
  );
}

/// The battery that [gone] took over from: it is back in the car when
/// [gone] is deleted as a mistake. Null if [gone] is no longer fitted, or
/// nothing came out the day it went in.
Battery? batteryComesBack(Battery gone, List<Battery> others) {
  if (gone.removalDate != null || others.any((b) => b.removalDate == null)) {
    return null;
  }
  Battery? back;
  for (final b in others) {
    if (b.removalDate != gone.installedDate) continue;
    if (back == null || b.installedDate.isAfter(back.installedDate)) back = b;
  }
  return back;
}

/// Capacity is optional; whole amp-hours, as printed on the battery.
String? validateCapacity(String? raw) {
  final t = (raw ?? '').trim().replaceAll(',', '');
  if (t.isEmpty) return null;
  final ah = int.tryParse(t);
  if (ah == null || ah <= 0) return 'Enter a whole number, e.g. 60';
  if (ah > 1000) return 'That capacity looks too high';
  return null;
}
