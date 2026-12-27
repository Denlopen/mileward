import 'package:flutter_test/flutter_test.dart';

import 'package:mileward/design/currency.dart';
import 'package:mileward/features/fuel/receipt_parser.dart';

// Synthetic receipts in the layouts Malaysian pump printers use. Not real
// customer receipts; they cover the label variants the parser must handle.
final now = DateTime(2026, 12, 4, 18);

// Subsidised (BUDI95) receipts: the amounts as each brand prints them, from
// published examples. RM30 of petrol at RM1.99, RM39.20 at the market price.
const petronas = '''
PETRONAS
30SEP2025  10:01AM
PRIMAX 95 RM39.20
15.077L@RM2.600/L
Budi95 Subsidy -RM9.20
15.075L@RM0.610/L
TOTAL RM30.00
TIERED PRICING BREAKDOWN
Subsidy Price RM30.00
15.075L@RM1.990/L
Pump Price RM0.00
0.002L@RM2.600/L
SUBSIDY INFORMATION
Pump Price RM2.600/L
Subsidy Price RM1.990/L
Previous Bal 300.000L
Remaining Bal 284.925L
''';
const shell = '''
30SEP2025  11:22AM
INVOICE
FuelSave 95(Pump 4) RM39.20
15.080ltr@RM2.600/ltr
Budi95 -RM9.20
15.075ltr@RM0.61/ltr
Card RM30.00
TOTAL RM30.00
SUBSIDY INFORMATION
Market Price RM2.600/L
Subsidy Price RM1.990/L
Previous Bal 300.000L
Remaining Bal 284.925L
''';
const bhpetrol = '''
BHPetrol
INITIAL RECEIPT
Date : 30 Sep 2025
SUBSIDY
Pump Price : RM 2.60/L
Subsidy Price : RM 1.99/L
Subsidised Litre : 15.075L
Government Subsidy : RM 9.20
Previous Balance : 300.000L
Remaining Balance : 284.925L
than RM39.20
Pump 1 INFINITI95 RM 39.20
RM 2.600/L 15.076 L
INFINITI95 39.20
Subtotal 39.20
Rounding 0.00
Grand Total 39.20
Subsidy (BUDI MADANI RON95) 9.20
IPT 30.00
''';
const caltex = '''
RESIT PRABAYARAN
30/Sep/2025 10:15:22
CALTEX
ANDA ISI
RM39.20
ANDA BAYAR
RM30.00
Petrol RON95
15.075 L @ RM2.60/L RM39.20
Subsidi Kerajaan
15.075 L @ RM0.61/L -RM9.20
Jumlah bayaran akhir RM30.00
Harga bersubsidi RM1.99/L
Liter bersubsidi 15.075L
Butiran Baki BUDI95
Bulan September 2025
Baki Terdahulu 300.000L
Penggunaan Subsidi - 15.075L
Baki Semasa 284.925L
''';
const petron = '''
PETRON
DATE: 30/09/2025 11:43:34 AM
Blaze 95 Pump 12
15.077 2.600 39.20
SUBSIDI BUDI95 -9.20
Subtotal 30.00
Rounding 0.00
Total RM : 30.00
Cash Prepayment 30.00
Change 0.00
SUBSIDY SUMMARY (SEP 2025):
SUBSIDY PRICE : RM1.990
OPENING (LITRE) : 300.000
UTILISED (LITRE) : 15.077
LOCKED (LITRE) : 0.000
BALANCE (LITRE) : 284.923
''';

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

  group('a subsidised receipt gives what was paid, not the market price', () {
    // Each prints slightly different litres for the same RM30.
    for (final (name, text, liters) in [
      ('Petronas', petronas, 15.077),
      ('Shell', shell, 15.080),
      ('BHPetrol', bhpetrol, 15.076),
      ('Caltex', caltex, 15.075),
      ('Petron', petron, 15.077),
    ]) {
      test(name, () {
        final r = parseFuelReceipt(text, now: now);
        expect(r.liters, liters);
        expect(r.pricePerLiter, 1.99);
        expect(r.total, 30.00);
        expect(r.date, DateTime(2025, 9, 30));
      });
    }

    test('partly over the quota: what a litre came to overall', () {
      // 10 L at 1.99 and 20 L at 2.60.
      final r = parseFuelReceipt('''
PRIMAX 95 RM78.00
30.000L@RM2.600/L
Budi95 Subsidy -RM6.10
10.000L@RM0.610/L
TOTAL RM71.90
Subsidy Price RM19.90
10.000L@RM1.990/L
Pump Price RM52.00
20.000L@RM2.600/L
Subsidy Price RM1.990/L
''', now: now);
      expect(r.liters, 30);
      expect(r.pricePerLiter, 2.40);
      expect(r.total, 71.90);
    });

    test('litres that were not readable come from the two prices', () {
      final r = parseFuelReceipt(
        bhpetrol.replaceAll(RegExp(r'15\.07\d ?L'), '??'),
        now: now,
      );
      expect((r.liters, r.pricePerLiter, r.total), (15.08, 1.99, 30.00));
    });

    test('what was paid comes from the subsidy when its line is missing', () {
      final r = parseFuelReceipt(
        bhpetrol.replaceAll('IPT 30.00', ''),
        now: now,
      );
      expect((r.liters, r.pricePerLiter, r.total), (15.076, 1.99, 30.00));
    });

    test('left blank, not the market amount, when nothing shows it', () {
      final r = parseFuelReceipt(
        bhpetrol.replaceAll('IPT 30.00', '').replaceAll('9.20', ''),
        now: now,
      );
      expect((r.liters, r.pricePerLiter, r.total), (null, null, null));
    });

    // As the scanner really read published photos.
    test('with the decimal points and units misread', () {
      final p = parseFuelReceipt('''
PETRONAS
O70CT2025 06:00PM
PRIMAX 95            RMB4 . 67
32. S65L@RM2 .600/L
Budi9s Subsidy      -RM19 . 86
32, S65LORMO .610/L
SUBSIDY INFORMATION
Pump Price              RM2.600/1
Subsidy Price          RM1.990/L
Previous Bal            300 , BOOL
''', now: now);
      expect((p.liters, p.pricePerLiter, p.total), (32.565, 1.99, 64.81));
      expect(p.date, DateTime(2025, 10, 7));

      final s = parseFuelReceipt('''
FuelSave 95(Pump 4)          RM3Y,. 20
15.080] tr@eM2.600/1 tr
Budi9S                                         -RM9.20
15,075] tr@RMo.61/Ltr
card                                             RMgO 00
TOTAL                               RM30.00
Market Price           RM2, 600/L
subsidy Prica           RM1.990/L
''', now: now);
      expect((s.liters, s.pricePerLiter, s.total), (15.080, 1.99, 30.00));
    });
  });

  group('a receipt in gallons is turned into litres', () {
    final dollars = Currency.byCode('USD')!;
    for (final (name, text) in [
      ('labels', 'GALLONS 10.000\nPRICE/GAL \$3.199\nFUEL TOTAL \$31.99'),
      ('one line', '10.000 GAL @ \$3.199/GAL\nTOTAL \$31.99'),
      ('short', '10.000G @ \$3.199/G\nTOTAL \$31.99'),
      ('no gallons figure', 'PRICE/GAL 3.199\nTOTAL 31.99'),
    ]) {
      test(name, () {
        final r = parseFuelReceipt(
          '12/04/2026\n$text',
          now: now,
          money: dollars,
        );
        expect(r.liters, closeTo(37.854, 0.001));
        expect(r.pricePerLiter, closeTo(3.199 / 3.785411784, 1e-9));
        expect(r.total, 31.99);
        expect(r.date, DateTime(2026, 12, 4)); // month first
      });
    }

    test('a receipt in litres still has the day first', () {
      final r = parseFuelReceipt(
        '12/04/2026\n30.00 L @ 0.95/L\nTOTAL 28.50',
        now: now,
        money: dollars,
      );
      expect((r.liters, r.date), (30, DateTime(2026, 4, 12)));
    });
  });

  group('receipts as PaddleOCR reads them', () {
    (double?, double?, double?) amounts(String text) {
      final r = parseFuelReceipt(text, now: now);
      return (r.liters, r.pricePerLiter, r.total);
    }

    for (final litres in ['11.54 1itre', '11.54_1itre', '11.54_litre']) {
      test('$litres, with the price per litre below', () {
        expect(
          amounts(
            '$litres Pump # 01\nFuel   RM   30.00 A\n2.600 RM / litre\n'
            'Total   RM   30.00',
          ),
          (11.54, 2.6, 30.0),
        );
      });
    }

    test('"RM / 1itre" is a price', () {
      expect(
        amounts('38.61 litre Pump # 07\n2.590 RM / 1itre\nTotal   RM   100.00'),
        (38.61, 2.59, 100.0),
      );
    });

    test('a price per litre alone is never taken for litres', () {
      expect(amounts('2.600 RM / litre\nTotal   RM   30.00'), (
        11.54,
        2.6,
        30.0,
      ));
    });

    test('a table with its labels in the row above', () {
      expect(
        amounts(
          'Item   U\\Price   Qnty Amount\n'
          'Fuel 95   P3 2.200   22.73 50.00 R\nTOTAL SALES   RM 50.00',
        ),
        (22.73, 2.2, 50.0),
      );
    });

    test('a table row that does not multiply out is not used', () {
      expect(
        amounts(
          'Item   U\\Price   Qnty Amount\n'
          'Fuel 95   P3 2.200   22.73 60.00 R\nTOTAL SALES   RM 60.00',
        ).$1,
        isNull,
      );
    });
  });

  test('the price is the number after the @', () {
    final r = parseFuelReceipt('7,190 © @ 3.18\nAMOUNT RM22.67', now: now);
    expect((r.liters, r.pricePerLiter, r.total), (7.13, 3.18, 22.67));
  });

  test('month names next to digits are not taken for misread digits', () {
    DateTime? date(String s) => parseFuelReceipt(s, now: now).date;
    expect(date('30SEP2025'), DateTime(2025, 9, 30));
    expect(date('30OCT2025'), DateTime(2025, 10, 30));
    expect(date('30Jul2025'), DateTime(2025, 7, 30));
    expect(date('15/Aug/2025'), DateTime(2025, 8, 15));
  });
}
