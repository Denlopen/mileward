/// What the kinds of vehicle differ in. Pure Dart, easy to test.
library;

import 'database.dart';

/// What only a vehicle with an engine needs. A gearbox isn't here: an electric
/// one has a reduction gear with oil of its own.
const _engineOnly = {
  ServiceVisitType.oilChange,
  ServiceVisitType.sparkPlug,
  ServiceVisitType.airFilter,
  ServiceVisitType.fuelFilter,
  ServiceVisitType.clutch,
  ServiceVisitType.valves,
};

enum VehicleKind {
  car(
    label: 'Car',
    fuels: ['petrol', 'diesel', 'hybrid', 'electric'],
    wheels: WheelPosition.all,
    serviceKm: kDefaultServiceIntervalKm,
    serviceMonths: kDefaultServiceIntervalMonths,
    roadTax: RoadTaxType.privateVehicle,
    tyreSize: '205/55R16',
    services: [
      ServiceVisitType.oilChange,
      ServiceVisitType.tyres,
      ServiceVisitType.alignment,
      ServiceVisitType.brakePads,
      ServiceVisitType.battery,
      ServiceVisitType.airFilter,
      ServiceVisitType.cabinFilter,
      ServiceVisitType.coolant,
      ServiceVisitType.transmission,
      ServiceVisitType.sparkPlug,
      ServiceVisitType.airCon,
      ServiceVisitType.wipers,
      ServiceVisitType.inspection,
      ServiceVisitType.general,
    ],
  ),
  motorcycle(
    label: 'Motorcycle',
    fuels: ['petrol', 'electric'],
    wheels: WheelPosition.two,
    serviceKm: 3000,
    serviceMonths: 3,
    roadTax: RoadTaxType.motorcycle,
    tyreSize: '90/80-17',
    services: [
      ServiceVisitType.oilChange,
      ServiceVisitType.tyres,
      ServiceVisitType.brakePads,
      ServiceVisitType.chain,
      ServiceVisitType.sparkPlug,
      ServiceVisitType.battery,
      ServiceVisitType.airFilter,
      ServiceVisitType.coolant,
      ServiceVisitType.suspension,
      ServiceVisitType.clutch,
      ServiceVisitType.valves,
      ServiceVisitType.inspection,
      ServiceVisitType.general,
    ],
  ),
  van(
    label: 'Van',
    fuels: ['petrol', 'diesel', 'hybrid', 'electric'],
    wheels: WheelPosition.all,
    serviceKm: kDefaultServiceIntervalKm,
    serviceMonths: kDefaultServiceIntervalMonths,
    roadTax: RoadTaxType.commercialVehicle,
    tyreSize: '195R15C',
    services: [
      ServiceVisitType.oilChange,
      ServiceVisitType.tyres,
      ServiceVisitType.alignment,
      ServiceVisitType.brakePads,
      ServiceVisitType.battery,
      ServiceVisitType.airFilter,
      ServiceVisitType.coolant,
      ServiceVisitType.transmission,
      ServiceVisitType.sparkPlug,
      ServiceVisitType.suspension,
      ServiceVisitType.airCon,
      ServiceVisitType.wipers,
      ServiceVisitType.inspection,
      ServiceVisitType.general,
    ],
  ),
  pickup(
    label: 'Pickup',
    fuels: ['diesel', 'petrol', 'hybrid', 'electric'],
    wheels: WheelPosition.all,
    serviceKm: kDefaultServiceIntervalKm,
    serviceMonths: kDefaultServiceIntervalMonths,
    roadTax: RoadTaxType.privateVehicle,
    tyreSize: '265/60R18',
    services: [
      ServiceVisitType.oilChange,
      ServiceVisitType.tyres,
      ServiceVisitType.alignment,
      ServiceVisitType.brakePads,
      ServiceVisitType.battery,
      ServiceVisitType.airFilter,
      ServiceVisitType.fuelFilter,
      ServiceVisitType.coolant,
      ServiceVisitType.transmission,
      ServiceVisitType.suspension,
      ServiceVisitType.airCon,
      ServiceVisitType.wipers,
      ServiceVisitType.inspection,
      ServiceVisitType.general,
    ],
  );

  const VehicleKind({
    required this.label,
    required this.fuels,
    required this.wheels,
    required this.serviceKm,
    required this.serviceMonths,
    required this.roadTax,
    required this.tyreSize,
    required this.services,
  });

  final String label;

  /// The fuels to choose from; the first is the usual one.
  final List<String> fuels;

  /// Its [WheelPosition]s, front to rear.
  final List<String> wheels;

  /// The service interval it started with before schema v13.
  final int serviceKm;
  final int serviceMonths;

  /// The [RoadTaxType] it starts with.
  final String roadTax;

  /// A usual tyre size, as a hint in the form.
  final String tyreSize;

  /// The common [ServiceVisitType]s for it, to pick from.
  final List<String> services;

  /// [services] without the engine's own when it runs on electricity.
  List<String> servicesFor(String? fuel) => fuel != 'electric'
      ? services
      : [
          for (final s in services)
            if (!_engineOnly.contains(s)) s,
        ];

  /// For the middle of a sentence: "your motorcycle".
  String get noun => label.toLowerCase();

  /// The fuel to show once the kind changes from [was] to this one: the usual
  /// one here, unless [fuel] was picked on purpose and still applies.
  String fuelAfter(VehicleKind was, String fuel) =>
      fuel == was.fuels.first || !fuels.contains(fuel) ? fuels.first : fuel;

  /// The kind kept in [Vehicles.vehicleType]; a car when it isn't known.
  static VehicleKind of(String? type) =>
      values.asNameMap()[type] ?? VehicleKind.car;
}
