import 'package:flutter_test/flutter_test.dart';
import 'package:mileward/data/database.dart';
import 'package:mileward/features/dashboard/due_items.dart';
import 'package:mileward/features/dashboard/glance_logic.dart';

Tyre _tyre(int id, String pos, DateTime fitted, {DateTime? replaced}) => Tyre(
  id: id,
  vehicleId: 1,
  brand: 'Brand A',
  wheelPosition: pos,
  fittingDate: fitted,
  createdAt: DateTime(2020),
  replacementDate: replaced,
);

FuelLog _fill(int id, int km, double litres, double total) => FuelLog(
  id: id,
  vehicleId: 1,
  date: DateTime(2026, 1, id),
  odometerKm: km,
  liters: litres,
  pricePerLiter: 2.05,
  totalCost: total,
  createdAt: DateTime(2020),
);

void main() {
  final now = DateTime(2026, 12, 4);

  test('tyre wear goes amber at 4 years and red at 6', () {
    expect(tyreWear(_tyre(1, 'frontLeft', DateTime(2024, 12, 1)), now), Wear.ok);
    expect(
      tyreWear(_tyre(1, 'frontLeft', DateTime(2022, 11, 1)), now),
      Wear.caution,
    );
    expect(
      tyreWear(_tyre(1, 'frontLeft', DateTime(2020, 11, 1)), now),
      Wear.danger,
    );
  });

  test('tyresByWheel keeps the newest fitted tyre per wheel', () {
    final map = tyresByWheel([
      _tyre(1, 'frontLeft', DateTime(2020, 1, 1), replaced: DateTime(2024)),
      _tyre(2, 'frontLeft', DateTime(2024, 1, 1)),
      _tyre(3, 'rearRight', DateTime(2023, 1, 1)),
    ]);
    expect(map.keys, unorderedEquals(['frontLeft', 'rearRight']));
    expect(map['frontLeft']!.id, 2);
  });

  test('cost per km series and L/100 km use the full-tank method', () {
    final logs = [
      _fill(1, 1000, 40, 80),
      _fill(2, 1500, 30, 60), // 500 km for RM 60 -> 0.12
      _fill(3, 1900, 28, 60), // 400 km for RM 60 -> 0.15
    ];
    final s = costPerKmSeries(logs);
    expect(s, hasLength(2));
    expect(s[0], closeTo(0.12, 1e-9));
    expect(s[1], closeTo(0.15, 1e-9));
    // (30 + 28) L over 900 km.
    expect(litresPer100Km(logs), closeTo(58 / 900 * 100, 1e-9));
    expect(litresPer100Km([_fill(1, 1000, 40, 80)]), isNull);
  });

  test('due progress takes the further of time and distance', () {
    final v = Vehicle(
      id: 1,
      make: 'Acme',
      model: 'Hatch',
      plate: 'ABC 1234',
      fuelType: 'petrol',
      odometerKm: 48000,
      tintSource: 'paint',
      serviceIntervalKm: 10000,
      serviceIntervalMonths: 6,
      vehicleType: 'car',
      createdAt: DateTime(2020),
    );
    final service = DueItem(
      kind: DueKind.service,
      urgency: DueUrgency.later,
      title: 'Next service',
      detail: '',
      date: now.add(const Duration(days: 91)), // about half the time left
      kmLeft: 2000, // 80% of the distance used
    );
    expect(dueProgress(service, v, now), closeTo(0.8, 1e-9));

    final roadTax = DueItem(
      kind: DueKind.roadTax,
      urgency: DueUrgency.later,
      title: 'Road tax',
      detail: '',
      date: now.add(const Duration(days: 73)),
    );
    expect(dueProgress(roadTax, v, now), closeTo(0.8, 1e-9));
  });

  test('warranty alerts only cover the month around expiry', () {
    Warranty w(int id, DateTime expiry, [String status = WarrantyStatus.active]) =>
        Warranty(
          id: id,
          vehicleId: 1,
          warrantyType: WarrantyType.manufacturer,
          startDate: DateTime(2020),
          expiryDate: expiry,
          status: status,
          createdAt: DateTime(2020),
        );
    final alerts = warrantyAlerts([
      w(1, now.add(const Duration(days: 10))), // ends soon
      w(2, now.subtract(const Duration(days: 10))), // just ended
      w(3, now.subtract(const Duration(days: 400))), // old news
      w(4, now.add(const Duration(days: 5)), WarrantyStatus.claimed),
    ], now);
    expect(alerts.map((a) => a.id), [1, 2]);
  });
}
