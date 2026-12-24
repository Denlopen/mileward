import 'package:flutter_test/flutter_test.dart';

import 'package:mileward/data/vehicle_kind.dart';

void main() {
  test('the usual fuel follows the kind until one is picked', () {
    const car = VehicleKind.car;
    const pickup = VehicleKind.pickup;
    expect(pickup.fuelAfter(car, 'petrol'), 'diesel');
    expect(car.fuelAfter(pickup, 'diesel'), 'petrol');
    // Picked on purpose, so it stays.
    expect(pickup.fuelAfter(car, 'electric'), 'electric');
    // Unless the new kind doesn't come with it.
    expect(VehicleKind.motorcycle.fuelAfter(car, 'hybrid'), 'petrol');
  });

  test('an unknown kind is kept as a car', () {
    expect(VehicleKind.of('lorry'), VehicleKind.car);
    for (final k in VehicleKind.values) {
      expect(VehicleKind.of(k.name), k);
    }
  });
}
