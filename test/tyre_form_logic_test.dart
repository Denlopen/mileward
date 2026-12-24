import 'package:flutter_test/flutter_test.dart';
import 'package:mileward/data/database.dart';
import 'package:mileward/features/health/tyre_form_logic.dart';

Tyre _t(
  int id,
  String pos,
  String brand, {
  String? model,
  DateTime? fitted,
  DateTime? replaced,
}) => Tyre(
  id: id,
  vehicleId: 1,
  wheelPosition: pos,
  brand: brand,
  model: model,
  fittingDate: fitted ?? DateTime(2024),
  replacementDate: replaced,
  createdAt: DateTime(2024),
);

void main() {
  test('copy options are distinct, fitted first, with their wheels', () {
    final opts = tyreCopyOptions([
      _t(1, WheelPosition.frontLeft, 'Brand A', model: 'P4'),
      _t(2, WheelPosition.frontRight, 'Brand A', model: 'P4'),
      _t(3, WheelPosition.rearLeft, 'Yokohama', replaced: DateTime(2025)),
    ]);
    expect(opts.map((o) => o.name), ['Brand A P4', 'Yokohama']);
    expect(opts.first.wheels, [
      WheelPosition.frontLeft,
      WheelPosition.frontRight,
    ]);
    expect(opts.last.wheels, isEmpty);
  });

  test('first open wheel skips wheels that have a tyre', () {
    expect(firstOpenWheel(const []), WheelPosition.frontLeft);
    expect(
      firstOpenWheel([_t(1, WheelPosition.frontLeft, 'A')]),
      WheelPosition.frontRight,
    );
    expect(
      firstOpenWheel([
        for (final (i, p) in WheelPosition.all.indexed) _t(i, p, 'A'),
      ]),
      WheelPosition.frontLeft,
    );
  });

  test('only fitted tyres on the chosen wheels are replaced', () {
    final tyres = [
      _t(1, WheelPosition.frontLeft, 'A'),
      _t(2, WheelPosition.frontLeft, 'B', replaced: DateTime(2023)),
      _t(3, WheelPosition.rearLeft, 'C'),
    ];
    expect(
      fittedOn([WheelPosition.frontLeft, WheelPosition.frontRight], tyres)
          .map((t) => t.id),
      [1],
    );
  });
}
