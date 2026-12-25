/// What the kinds of vehicle differ in. Pure Dart, easy to test.
library;

import 'database.dart';

enum VehicleKind {
  car(
    label: 'Car',
    fuels: ['petrol', 'diesel', 'hybrid', 'electric'],
    wheels: WheelPosition.all,
    serviceKm: kDefaultServiceIntervalKm,
    serviceMonths: kDefaultServiceIntervalMonths,
    roadTax: RoadTaxType.privateVehicle,
    tyreSize: '205/55R16',
    services: _carServices,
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
      ServiceVisitType.coolant,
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
    services: _carServices,
  ),
  pickup(
    label: 'Pickup',
    fuels: ['diesel', 'petrol', 'hybrid', 'electric'],
    wheels: WheelPosition.all,
    serviceKm: kDefaultServiceIntervalKm,
    serviceMonths: kDefaultServiceIntervalMonths,
    roadTax: RoadTaxType.privateVehicle,
    tyreSize: '265/60R18',
    services: _carServices,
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

  /// The [ServiceVisitType]s that apply to it.
  final List<String> services;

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

const _carServices = [
  ServiceVisitType.oilChange,
  ServiceVisitType.tyres,
  ServiceVisitType.brakePads,
  ServiceVisitType.battery,
  ServiceVisitType.coolant,
  ServiceVisitType.transmission,
  ServiceVisitType.inspection,
  ServiceVisitType.general,
];
