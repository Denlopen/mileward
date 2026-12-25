import 'package:flutter_test/flutter_test.dart';

import 'package:mileward/features/fuel/receipt_parser.dart';

// Synthetic receipts in the layouts Malaysian pump printers use. Not real
// customer receipts; they cover the label variants the parser must handle.
final now = DateTime(2026, 12, 4, 18);

void main() {
  test('Petronas style: volume, RM/L and total lines', () {
    final r = parseFuelReceipt('''
PETRONAS
STESEN MINYAK JALAN AMPANG
Tel: 03-4256 1122
Date: 03/12/2026   Time: 14:22
Pump: 05
RON95
Volume (L)        24.39
Price (RM/L)       2.05
TOTAL RM          50.00
CASH              50.00
CHANGE             0.00
''', now: now);
    expect(r.station, 'Petronas');
    expect(r.liters, 24.39);
    expect(r.pricePerLiter, 2.05);
    expect(r.total, 50.00);
    expect(r.date, DateTime(2026, 12, 3));
  });

  test('Shell style: litres suffix and @ price on one line', () {
    final r = parseFuelReceipt('''
Shell
SHELL KELANA JAYA
2026-11-28 08:01
FuelSave 95
30.733 L @ 2.05
AMOUNT          RM63.00
SST 0%           0.00
''', now: now);
    expect(r.station, 'Shell');
    expect(r.liters, 30.733);
    expect(r.pricePerLiter, 2.05);
    expect(r.total, 63.00);
    expect(r.date, DateTime(2026, 11, 28));
  });

  test('missing litres are worked out from total and price', () {
    final r = parseFuelReceipt('''
BHPetrol
28 Nov 2026
UNIT PRICE 3.47
JUMLAH RM 100.00
''', now: now);
    expect(r.station, 'BHPetrol');
    expect(r.liters, 28.82); // 100 / 3.47
    expect(r.pricePerLiter, 3.47);
    expect(r.total, 100.00);
    expect(r.date, DateTime(2026, 11, 28));
  });

  test('missing price is worked out from litres and total', () {
    final r = parseFuelReceipt('''
QTY LTR 20.00
TOTAL 41.00
''', now: now);
    expect(r.liters, 20.00);
    expect(r.pricePerLiter, 2.05);
    expect(r.total, 41.00);
  });

  test('missing total is litres x price', () {
    final r = parseFuelReceipt('''
VOLUME 10.00 L
PRICE/L 2.05
''', now: now);
    expect(r.total, 20.50);
  });

  test('cash tendered, change and subtotal are not the total', () {
    final r = parseFuelReceipt('''
10.00 L @ 2.05
SUBTOTAL 99.00
TOTAL 20.50
CASH 50.00
CHANGE 29.50
''', now: now);
    expect(r.total, 20.50);
  });

  test('picks the total that agrees with litres x price', () {
    final r = parseFuelReceipt('''
10.00 L @ 2.05
TOTAL LITRES 10.00
TOTAL RM 20.50
''', now: now);
    expect(r.total, 20.50);
  });

  test('an OCR slip in the litres is corrected from total and price', () {
    final r = parseFuelReceipt('''
VOLUME 84.39 L
PRICE RM/L 2.05
TOTAL 50.00
''', now: now);
    expect(r.liters, 24.39);
    expect(r.total, 50.00);
  });

  test('numbers that contradict each other are left blank', () {
    // Printed 17.16 L at 3.18; two digits misread, so any answer is a guess.
    final r = parseFuelReceipt('QTY LTR 17.46\nHARGA 2.18\nJUMLAH RM 54.57');
    expect(r.liters, isNull);
    expect(r.pricePerLiter, isNull);
    expect(r.total, 54.57);
  });

  test('an L read as a pound sign is still litres', () {
    final r = parseFuelReceipt('3.200 £ @ 2.15\nAMOUNT RM6.88');
    expect(r.liters, 3.2);
    expect(r.pricePerLiter, 2.15);
  });

  test('common OCR letter-for-digit slips are read as digits', () {
    final r = parseFuelReceipt('''
VOLUME 2O.OO L
PRICE RM/L 2.O5
TOTAL 4l.OO
''', now: now);
    expect(r.liters, 20.00);
    expect(r.pricePerLiter, 2.05);
    expect(r.total, 41.00);
  });

  test('dates: day first, two-digit years, impossible and future dates', () {
    DateTime? date(String s) => parseFuelReceipt(s, now: now).date;
    expect(date('03-12-26 09:15'), DateTime(2026, 12, 3));
    expect(date('3.1.2026'), DateTime(2026, 1, 3));
    expect(date('31/02/2026\n01/02/2026'), DateTime(2026, 2, 1));
    expect(date('05/12/2026'), isNull); // tomorrow
    expect(date('Tel 03-4256 1122'), isNull);
  });

  test('implausible values are dropped, not guessed', () {
    final r = parseFuelReceipt('''
VOLUME 900.00 L
PRICE 45.00
TOTAL 5000.00
''', now: now);
    expect(r.liters, isNull);
    expect(r.pricePerLiter, isNull);
    expect(r.total, isNull);
  });

  test('text that is not a fuel receipt gives nothing', () {
    final r = parseFuelReceipt('Hello world\nThank you', now: now);
    expect(r.isEmpty, isTrue);
  });
}
