import 'package:flutter/widgets.dart';

import '../design/units.dart';

/// The user's units, for everything below it.
class UnitsScope extends InheritedWidget {
  const UnitsScope({super.key, required this.units, required super.child});
  final Units units;

  @override
  bool updateShouldNotify(UnitsScope old) => old.units != units;
}

/// The units to show distances and fuel in here.
Units unitsOf(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<UnitsScope>()?.units ??
    Units.metric;
