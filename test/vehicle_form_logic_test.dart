import 'package:flutter_test/flutter_test.dart';

import 'package:mileward/features/vehicles/vehicle_form_logic.dart';

void main() {
  test('normalizePlate upper-cases and collapses spaces', () {
    expect(normalizePlate('  abc   1234 '), 'ABC 1234');
    expect(normalizePlate('ab1234c'), 'AB1234C');
  });

  test('validatePlate', () {
    expect(validatePlate(''), isNotNull);
    expect(validatePlate('ABC 1234'), isNull);
    expect(validatePlate('AB-12 CD'), isNull);
    expect(validatePlate('ABC#4821'), isNotNull);
    expect(validatePlate('A' * 21), isNotNull);
  });

  test('validateYear is optional and bounded', () {
    final now = DateTime(2026, 12, 3);
    expect(validateYear('', now: now), isNull);
    expect(validateYear('2003', now: now), isNull);
    expect(validateYear('2027', now: now), isNull); // next year's model
    expect(validateYear('2028', now: now), isNotNull);
    expect(validateYear('1899', now: now), isNotNull);
  });

  test('validateOdometer is optional, whole km, sane', () {
    expect(validateOdometer(''), isNull);
    expect(validateOdometer('48210'), isNull);
    expect(validateOdometer('48,210'), isNull);
    expect(validateOdometer('-5'), isNotNull);
    expect(validateOdometer('12.5'), isNotNull);
    expect(validateOdometer('3000000'), isNotNull);
    expect(parseOdometer('48,210'), 48210);
    expect(parseOdometer(''), isNull);
  });

  test('optionalText trims and nulls empties', () {
    expect(optionalText('  '), isNull);
    expect(optionalText(' Ocean Blue '), 'Ocean Blue');
  });
}
