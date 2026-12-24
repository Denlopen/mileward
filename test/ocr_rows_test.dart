import 'package:flutter_test/flutter_test.dart';

import 'package:mileward/features/fuel/ocr_rows.dart';
import 'package:mileward/features/fuel/receipt_parser.dart';

OcrLine line(String text, double left, double top, [double height = 30]) =>
    (text: text, left: left, top: top, bottom: top + height);

void main() {
  test('label and value columns are joined back into rows', () {
    // How ML Kit returns a two-column receipt: a block of labels, then a
    // block of values, each line with its own box.
    final text = joinRows([
      line('PETRONAS', 60, 40),
      line('Date: 03/12/2026 14:22', 60, 150),
      line('Volume (L)', 60, 280),
      line('Price (RM/L)', 60, 330),
      line('TOTAL RM', 60, 410),
      line('24.39', 330, 285), // values block, a little lower (tilt)
      line('2.05', 345, 334),
      line('50.00', 325, 412),
    ]);
    expect(
      text,
      '''
PETRONAS
Date: 03/12/2026 14:22
Volume (L)   24.39
Price (RM/L)   2.05
TOTAL RM   50.00'''
          .trim(),
    );

    final r = parseFuelReceipt(text, now: DateTime(2026, 12, 4));
    expect(r.liters, 24.39);
    expect(r.pricePerLiter, 2.05);
    expect(r.total, 50.00);
  });

  test('rows a line apart stay separate', () {
    expect(
      joinRows([line('A', 0, 0), line('B', 0, 32), line('C', 100, 64)]),
      'A\nB\nC',
    );
  });

  test('words on one row read left to right', () {
    expect(
      joinRows([line('right', 300, 10), line('left', 10, 12)]),
      'left   right',
    );
  });

  test('no lines gives empty text', () {
    expect(joinRows([]), '');
  });
}
