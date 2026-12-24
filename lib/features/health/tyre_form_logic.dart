/// Pure rules for the tyre form. No widgets, easy to test.
library;

import '../../data/database.dart';

/// Brand, model and size of a tyre, for copying onto other wheels.
class TyreSpec {
  const TyreSpec({
    required this.brand,
    this.model,
    this.size,
    required this.wheels,
  });

  final String brand;
  final String? model;
  final String? size;

  /// Wheels currently fitted with this spec (may be empty for past tyres).
  final List<String> wheels;

  String get name => [brand, ?model].join(' ');

  bool sameAs(Tyre t) => t.brand == brand && t.model == model && t.size == size;

  bool sameSpec(TyreSpec o) =>
      o.brand == brand && o.model == model && o.size == size;
}

/// Distinct tyre specs on this car, fitted ones first, then newest; at
/// most [limit]. Lets a new tyre copy what's already on the other wheels.
List<TyreSpec> tyreCopyOptions(List<Tyre> tyres, {int limit = 3}) {
  final sorted = [...tyres]
    ..sort((a, b) {
      final fitted = (a.replacementDate == null ? 0 : 1).compareTo(
        b.replacementDate == null ? 0 : 1,
      );
      return fitted != 0 ? fitted : b.fittingDate.compareTo(a.fittingDate);
    });
  final out = <TyreSpec>[];
  for (final t in sorted) {
    if (out.any((s) => s.sameAs(t))) continue;
    out.add(
      TyreSpec(
        brand: t.brand,
        model: t.model,
        size: t.size,
        wheels: [
          for (final p in const [...WheelPosition.all, ...WheelPosition.two])
            if (tyres.any(
              (x) =>
                  x.wheelPosition == p &&
                  x.replacementDate == null &&
                  x.brand == t.brand &&
                  x.model == t.model &&
                  x.size == t.size,
            ))
              p,
        ],
      ),
    );
    if (out.length == limit) break;
  }
  return out;
}

/// Tyres currently fitted on [wheels]: a new tyre there replaces them.
List<Tyre> fittedOn(Iterable<String> wheels, List<Tyre> tyres) => [
  for (final t in tyres)
    if (t.replacementDate == null && wheels.contains(t.wheelPosition)) t,
];

/// What putting a tyre on [wheel] on the day [fitted] does to the tyres
/// already logged there: [off] come off that day. If the wheel has had a
/// newer tyre since, the new entry is the old one: nothing comes off and it
/// was itself [replaced] when that next tyre went on. A tyre entered with
/// its own replacement date is history and changes nothing.
({List<Tyre> off, DateTime? replaced}) fitTyre(
  String wheel,
  DateTime fitted,
  List<Tyre> tyres, {
  DateTime? replaced,
}) {
  if (replaced != null) return (off: const [], replaced: replaced);
  DateTime? next;
  for (final t in tyres) {
    final on = t.fittingDate;
    if (t.wheelPosition != wheel || !on.isAfter(fitted)) continue;
    if (next == null || on.isBefore(next)) next = on;
  }
  return next == null
      ? (off: fittedOn([wheel], tyres), replaced: null)
      : (off: const [], replaced: next);
}

/// What saving [was] on [wheel] does to the car's [others]. A fitted tyre
/// moved to a taken wheel [swap]s places with the one there, as in a tyre
/// rotation. One coming back from Past, or given its first wheel, follows
/// [fitTyre].
({List<Tyre> swap, List<Tyre> off, DateTime? replaced}) moveTyre(
  Tyre was,
  String? wheel,
  DateTime fitted,
  List<Tyre> others, {
  DateTime? replaced,
}) {
  final onCar = was.replacementDate == null && was.wheelPosition != null;
  if (wheel == null ||
      replaced != null ||
      (onCar && wheel == was.wheelPosition)) {
    return (swap: const [], off: const [], replaced: replaced);
  }
  if (onCar) {
    return (swap: fittedOn([wheel], others), off: const [], replaced: null);
  }
  final fit = fitTyre(wheel, fitted, others);
  return (swap: const [], off: fit.off, replaced: fit.replaced);
}

/// The tyre that [gone] took over from: it goes back on the wheel when
/// [gone] is deleted as a mistake. Null if [gone] is no longer on the car,
/// or nothing came off that wheel the day it was fitted.
Tyre? comesBack(Tyre gone, List<Tyre> others) {
  final wheel = gone.wheelPosition;
  if (wheel == null ||
      gone.replacementDate != null ||
      fittedOn([wheel], others).isNotEmpty) {
    return null;
  }
  Tyre? back;
  for (final t in others) {
    if (t.wheelPosition != wheel || t.replacementDate != gone.fittingDate) {
      continue;
    }
    if (back == null || t.fittingDate.isAfter(back.fittingDate)) back = t;
  }
  return back;
}

/// A sensible first selection for a new tyre: the first wheel with no
/// tyre yet, else the first one.
String firstOpenWheel(
  List<Tyre> tyres, [
  List<String> wheels = WheelPosition.all,
]) {
  for (final p in wheels) {
    if (fittedOn([p], tyres).isEmpty) return p;
  }
  return wheels.first;
}

/// A wheel's name: "Front left", or "Front L" when [short].
String wheelLabel(String? pos, {bool short = false}) => switch (pos) {
  WheelPosition.frontLeft => short ? 'Front L' : 'Front left',
  WheelPosition.frontRight => short ? 'Front R' : 'Front right',
  WheelPosition.rearLeft => short ? 'Rear L' : 'Rear left',
  WheelPosition.rearRight => short ? 'Rear R' : 'Rear right',
  WheelPosition.front => short ? 'Front' : 'Front tyre',
  WheelPosition.rear => short ? 'Rear' : 'Rear tyre',
  'spare' => 'Spare',
  null => 'Tyre',
  _ => pos,
};
