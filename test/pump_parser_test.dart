import 'package:flutter_test/flutter_test.dart';
import 'package:mileward/features/fuel/pump_parser.dart';

void main() {
  void reads(
    String name,
    String text,
    double? liters,
    double? price,
    double? total, {
    bool workedOut = false,
  }) => test(name, () {
    final p = parsePumpScreen(text)!;
    expect(p.liters, liters == null ? isNull : closeTo(liters, 0.001));
    expect(p.pricePerLiter, price == null ? isNull : closeTo(price, 0.001));
    expect(p.total, total);
    expect(p.workedOut, workedOut);
  });

  reads(
    'labels beside the numbers, the price below',
    'RM   39.20\nLitres.   15.077\nPRICE PER LITRE\n2.600',
    15.077,
    2.6,
    39.2,
  );
  reads(
    'labels above, no price in view',
    'This   Sale   RM\n39.20\nLitres\n15.077',
    15.077,
    2.6,
    39.2,
  );
  reads(
    'litres that could not be read',
    '39.20   RM\nLITRE\n2.60   RM / LITRE',
    15.08,
    2.6,
    39.2,
    workedOut: true,
  );
  reads(
    'the price that fits, of several fuels',
    'RM 39.20\nLitres 15.077\nPRICE PER LITRE\n3.210   2.600',
    15.077,
    2.6,
    39.2,
  );
  reads(
    'several fuels and no litres: no guess',
    'RM 39.20\nPRICE PER LITRE\n3.210   2.600',
    null,
    null,
    null,
  );
  reads(
    'numbers that do not add up are left out',
    'RM 39.20\nLitres 16.077\nPRICE PER LITRE\n2.600',
    null,
    null,
    null,
  );
  reads(
    'points that were missed, when all three add up',
    'RM   3920\nLitres.   15077\nPRICE PER LITRE\n2.600',
    15.077,
    2.6,
    39.2,
  );
  reads(
    'points that were missed, and a misread digit: no guess',
    'RM\n3920\n15.01   LITRE\n260   RM / LITRE',
    null,
    null,
    null,
  );
  reads(
    'a missed point with nothing to check it against',
    'Litres\n15077',
    null,
    null,
    null,
  );
  reads('only the price', 'PRICE PER LITRE\n2.600', null, null, null);
  reads('only the litres', 'Litres\n15.077', 15.077, null, null);
  reads(
    'gallons',
    'THIS SALE \$ 31.99\nGALLONS 10.000\nPRICE PER GALLON 3.199',
    37.854,
    0.845,
    31.99,
  );

  test('a receipt is not a pump, nor is anything else', () {
    for (final text in [
      '15.080 L @ 1.99\nTOTAL RM 30.00',
      'Volume (L) 24.39\nPrice (RM/L) 2.05\nTOTAL RM 50.00',
      'GALLONS 10.000\nPRICE/GAL 3.199\nTOTAL 31.99',
      'a cat photo',
      '',
    ]) {
      expect(parsePumpScreen(text), isNull, reason: text);
    }
  });
}
