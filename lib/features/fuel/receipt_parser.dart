/// Reads a fuel receipt's recognised text into fill-up fields. Pure Dart,
/// easy to test; the OCR itself happens elsewhere.
///
/// Malaysian pump receipts vary by brand and printer, so this looks for
/// labelled values (litres, price per litre, total, date) rather than fixed
/// positions, then cross-checks them: litres x price must match the total.
/// When one of the three is missing it is worked out from the other two.
/// Anything implausible or contradictory is dropped rather than guessed.
///
/// A subsidised (BUDI95) receipt prints the market price and amount as well as
/// what was paid, so it is read on its own terms: see [_subsidised].
library;

import '../../design/currency.dart';
import '../../design/units.dart';

class FuelReceipt {
  const FuelReceipt({
    this.liters,
    this.pricePerLiter,
    this.total,
    this.date,
    this.station,
  });

  final double? liters;
  final double? pricePerLiter;
  final double? total;
  final DateTime? date;
  final String? station;

  bool get isEmpty =>
      liters == null &&
      pricePerLiter == null &&
      total == null &&
      date == null &&
      station == null;

  /// Everything needed to work out the cost was found.
  bool get hasAmounts =>
      liters != null && pricePerLiter != null && total != null;

  @override
  String toString() =>
      'FuelReceipt(liters: $liters, price: $pricePerLiter, total: $total, '
      'date: $date, station: $station)';
}

// Plausible litres for a single car/motorbike fill-up.
const _litersRange = (0.5, 200.0);

bool _inRange(double v, (double, double) r) => v >= r.$1 && v <= r.$2;

const _brands = {
  'PETRONAS': 'Petronas',
  'SHELL': 'Shell',
  'PETRON': 'Petron',
  'BHPETROL': 'BHPetrol',
  'BH PETROL': 'BHPetrol',
  'CALTEX': 'Caltex',
  'FIVE PETROLEUM': 'Five Petroleum',
  'PERTAMINA': 'Pertamina',
  'VIVO': 'Vivo',
};

const _months = {
  'JAN': 1, 'FEB': 2, 'MAR': 3, 'APR': 4, 'MAY': 5, 'JUN': 6, //
  'JUL': 7, 'AUG': 8, 'SEP': 9, 'OCT': 10, 'NOV': 11, 'DEC': 12,
  '0CT': 10, // as OCR may read it
};

/// Decimal numbers on a line: "1,234.50", "24.390", "RM50.00".
final _number = RegExp(
  r'(?<![\d.])(\d{1,3}(?:,\d{3})+|\d+)\.(\d{1,3})(?![\d])',
);

List<double> _numbers(String line) => [
  for (final m in _number.allMatches(line))
    double.parse('${m.group(1)!.replaceAll(',', '')}.${m.group(2)}'),
];

final _rupiah = RegExp(r'\bRP\b\.?');
final _token = RegExp(r'\d[\d.,]*\d|\d');
final _wholeAmount = RegExp(r'^(\d{1,3}(?:[.,]\d{3})+|\d+)(?:[.,]00)?$');

/// Amounts in a currency without cents: "10.000", "Rp. 200,000", "200000",
/// "200.000,00".
List<double> _wholeNumbers(String line) => [
  for (final t in _token.allMatches(line.replaceAll(_rupiah, ' ')))
    if (_wholeAmount.firstMatch(t.group(0)!) case final m?)
      double.parse(m.group(1)!.replaceAll(RegExp('[.,]'), '')),
];

final _slip = RegExp(
  // Letters that belong there: 30SEP2025, 30OCT2025, 30Jul2025, 15.08ltr.
  r'(?!S[Ee][Pp]|O[Cc][Tt]|l(?:tr|it))(?<![Jj][Uu])'
  r'(?:(?<=\d)[OoIlS]|[OoIlS](?=\d)|(?<=\d[.,])[OoIlS]|(?<=RM)B(?=\d))',
);

/// Common OCR slips inside numbers: O for 0, l/I for 1, S for 5. Repeats
/// until stable, so a run like "2O.OO" is fixed one neighbour at a time.
String _fixDigits(String line) {
  while (true) {
    final fixed = line.replaceAllMapped(
      _slip,
      (m) => switch (m.group(0)!) {
        'O' || 'o' => '0',
        'I' || 'l' => '1',
        'S' => '5',
        'B' => '8',
        final c => c,
      },
    );
    if (fixed == line) return line;
    line = fixed;
  }
}

/// "38.61 litre" can be read as "38.61_1itre" or "38.61 1itre".
final _looseLitre = RegExp(
  r'(?<![A-Za-z])[\s_]*[1Il|](?=it(?:re|er)s?\b)',
  caseSensitive: false,
);

/// "3.200 L @ 2.15" can be read as "3.200 £ @ 2.15".
final _poundForL = RegExp(r'(?<=\d\s*)£\s*@');

final _litersWord = RegExp(r'\b(LITRES?|LITERS?|LTRS?|VOL(UME)?|QTY)\b');
final _litersSuffix = RegExp(
  r'(\d+\.\d{1,3})\s*(L|LTR|LTRS|LITRES?|LITERS?)\b',
);

/// "2.600 RM / litre" is a price, not litres.
final _perLitreWord = RegExp(r'/\s*(LITRES?|LITERS?|LTRS?)\b');
final _priceWord = RegExp(r'(RM\s*/\s*L|/\s*L\b|/\s*LTR|PRICE|UNIT|HARGA|@)');
final _totalWord = RegExp(r'\b(TOTAL|AMOUNT|AMT|JUMLAH|NETT|SALE)\b');
final _notTotal = RegExp(
  r'\b(SUB\s*TOTAL|CHANGE|BAKI|TAX|SST|GST|ROUNDING|CASH|TENDER|POINTS?|'
  r'MESRA|BONUSLINK|BALANCE|TUNAI|KEMBALI(AN)?|BAYAR)\b',
);

/// "GALLONS 10.123", "10.123 GAL", "$3.199/GAL", "PRICE/G".
final _gallons = RegExp(
  r'(/\s*)G(?:AL(?:LON)?S?)?\b|(?<![A-Z])GAL(?:LON)?S?\b|(?<=\.\d{3}\s?)G\b',
);

/// A number whose decimal point came out with spaces or a comma: "39 .. 20",
/// "2, 600", "30,00". Not "1,234.50".
final _loosePoint = RegExp(
  r'(?<![\d.,])(\d{1,3})\s?[.,][\s.,]*(\d{2,3})(?!\d|[.,]\d)',
);

/// "15.080ltr" can be read as "15.0801tr" or "15.080] tr".
final _looseLtr = RegExp(r'(?<=\.\d{3})\s?[1I|\]]\s?TR');

/// SUBSIDY, SUBSIDI, BERSUBSIDI, give or take a misread letter.
final _subsidyWord = RegExp(r'S[UY][A-Z0-9]S[A-Z0-9]D');
final _subsidyLine = RegExp('${_subsidyWord.pattern}|BUD[I1]|MADAN[I1]');
final _quotaLine = RegExp(
  r'\b(BAKI|BAL|BALANCE|PREVIOUS|REMAINING|OPENING|LOCKED)\b',
);
final _perLiter = RegExp(r'(\d+\.\d{2,3})\s*/\s*[L1I]');
final _threePlaces = RegExp(r'(?<![\d.])\d+\.\d{3}(?!\d)');
final _minus = RegExp(r'[-\u2013\u2014]\s*(RM)?\s*\d');

typedef _Amounts = ({double? liters, double? price, double? total});

/// The amounts on a subsidised receipt, or null when [lines] isn't one.
///
/// It prints the fill-up at the market price, takes the subsidy off and shows
/// what was paid. Brands label these differently, and one calls the market
/// amount the grand total, so the labels alone can't be trusted: only numbers
/// that add up are used, and otherwise all are left blank.
_Amounts? _subsidised(
  List<String> lines,
  Currency money,
  (double, double) priceRange,
) {
  if (money.whole || !lines.any(_subsidyLine.hasMatch)) return null;

  final liters = <double>{};
  final prices = <double>{}; // anything per litre
  final paidPrices = <double>{}; // labelled as the subsidised price
  final amounts = <double>{};
  final subsidies = <double>{};
  final totals = <double>{};
  var afterSubsidy = false;

  for (final line in lines) {
    // What is left of the monthly quota, not this fill-up.
    if (_quotaLine.hasMatch(line)) continue;
    final nums = _numbers(line);
    Set<double> all(RegExp r, [int group = 0]) => {
      for (final m in r.allMatches(line)) double.parse(m.group(group)!),
    };

    // Money has two decimals; litres, and most prices per litre, have three.
    final perLiter = all(_perLiter, 1);
    final pumped = all(_litersSuffix, 1);
    final three = all(_threePlaces);
    if (_litersWord.hasMatch(line)) pumped.addAll(nums);
    liters.addAll({...pumped, ...three}.difference(perLiter));
    final linePrices = {...perLiter, ...three}.difference(pumped);
    prices.addAll(linePrices);
    if (_subsidyWord.hasMatch(line)) {
      paidPrices.addAll(_priceWord.hasMatch(line) ? nums : linePrices);
    }

    final paid = nums.toSet().difference({...perLiter, ...pumped, ...three});
    amounts.addAll(paid);
    // Beside the label, or on the line below it.
    final onSubsidy = _subsidyLine.hasMatch(line);
    if (onSubsidy || afterSubsidy || _minus.hasMatch(line)) {
      subsidies.addAll(paid);
    }
    if (_totalWord.hasMatch(line) && !_notTotal.hasMatch(line)) {
      totals.addAll(paid);
    }
    afterSubsidy = onSubsidy;
  }
  amounts.remove(0);
  subsidies.remove(0);
  for (final s in [prices, paidPrices]) {
    s.removeWhere((n) => !_inRange(n, priceRange));
  }

  bool same(double a, double b) => (a - b).abs() <= 0.05;
  double round(double v, int places) => double.parse(v.toStringAsFixed(places));

  // Market amount - subsidy = paid, with all three printed.
  final bills = [
    for (final market in amounts)
      for (final off in subsidies)
        for (final paid in amounts)
          if ((market - off - paid).abs() < 0.005) (market: market, paid: paid),
  ];
  final paid = {for (final b in bills) b.paid, ...totals};
  // Most first: the litres pumped can be a hair over the litres subsidised.
  final pumped = liters.where((n) => _inRange(n, _litersRange)).toList()
    ..sort((a, b) => b.compareTo(a));

  for (final l in pumped) {
    // The market amount for these litres, when it was read.
    final market = amounts
        .where((a) => prices.any((p) => same(l * p, a)))
        .toSet();
    for (final p in paidPrices) {
      final t = {
        ...paid,
        // These litres are right, so the line saying what was paid can be
        // unlabelled, or missing if the subsidy gives the same answer.
        for (final m in market) ...[
          ...amounts.where((a) => a < m),
          for (final off in subsidies) round(m - off, money.decimals),
        ],
      }.where((t) => same(l * p, t)).firstOrNull;
      if (t != null) return (liters: l, price: p, total: t);
    }
    // Partly over the quota, or the subsidised price wasn't readable: what a
    // litre came to overall.
    for (final p in prices) {
      for (final off in subsidies) {
        for (final t in paid) {
          if (t > 0 && same(l * p - off, t)) {
            return (liters: l, price: round(t / l, money.decimals), total: t);
          }
        }
      }
    }
  }
  // No readable litres, but both prices give the same answer.
  for (final b in bills) {
    for (final p in paidPrices) {
      for (final market in prices) {
        if (market > p && same(b.market / market, b.paid / p)) {
          return (liters: round(b.paid / p, 2), price: p, total: b.paid);
        }
      }
    }
  }
  return (liters: null, price: null, total: null);
}

FuelReceipt parseFuelReceipt(
  String text, {
  DateTime? now,
  Currency money = Currency.ringgit,
}) {
  final totalRange = (money.litre * 0.5, money.litre * 1000);
  final today = now ?? DateTime.now();
  // As printed, for the date; [lines] has its decimal points tidied.
  final printed = [
    for (final l in text.split(RegExp(r'\r?\n')))
      // Before upper-casing too, so a lowercase l still reads as 1.
      if (l.trim().isNotEmpty)
        _fixDigits(
          _fixDigits(l.trim().replaceAll(_looseLitre, ' l')).toUpperCase(),
        ).replaceAllMapped(_poundForL, (m) => 'L @'),
  ];
  // Read in the unit it is printed in, then turned into litres at the end.
  final gallons = printed.any(_gallons.hasMatch);
  final size = gallons ? kLitresPerUsGallon : 1.0;
  final volumeRange = (_litersRange.$1 / size, _litersRange.$2 / size);
  final unitPrice = money.litre * size;
  final priceRange = (unitPrice * 0.25, unitPrice * 10);
  final named = !gallons
      ? printed
      : [
          for (final l in printed)
            l.replaceAllMapped(
              _gallons,
              (m) => m[1] == null ? ' LITRES' : '/L',
            ),
        ];
  final lines = money.whole
      ? named
      : [
          for (final l in named)
            l
                .replaceAllMapped(_loosePoint, (m) => '${m[1]}.${m[2]}')
                .replaceAll(_looseLtr, 'LTR'),
        ];

  if (_subsidised(lines, money, priceRange) case final s?) {
    return FuelReceipt(
      liters: s.liters,
      pricePerLiter: s.price,
      total: s.total,
      date: _date(printed, today),
      station: _station(lines),
    );
  }

  // In gallons on a receipt in gallons.
  double? liters;
  double? price;
  final totals = <double>[];

  for (final line in lines) {
    // Without cents a dot or comma marks thousands in money but decimals in
    // litres, so the two are read apart.
    final decimals = money.whole ? line.replaceAll(',', '.') : line;
    final nums = _numbers(decimals);
    final amounts = money.whole ? _wholeNumbers(line) : nums;
    if (nums.isEmpty && amounts.isEmpty) continue;
    final forMoney =
        money.whole && (_priceWord.hasMatch(line) || _totalWord.hasMatch(line));

    // Litres: "24.39 L" anywhere, or a litres label on the line.
    final suffix = _litersSuffix.firstMatch(decimals);
    if (liters == null && suffix != null) {
      final v = double.parse(suffix.group(1)!);
      if (_inRange(v, volumeRange)) liters = v;
    } else if (liters == null &&
        !forMoney &&
        _litersWord.hasMatch(line.replaceAll(_perLitreWord, ''))) {
      final v = nums.where((n) => _inRange(n, volumeRange)).firstOrNull;
      if (v != null) liters = v;
    }

    // Price per litre: a price label, and a value in the per-litre range.
    // "TOTAL HARGA" is what was paid, not the price.
    if (price == null &&
        _priceWord.hasMatch(line) &&
        !(money.whole && _totalWord.hasMatch(line))) {
      // "7.130 L @ 3.18": the price is after the @, even with the L misread.
      final after = line.substring(line.indexOf('@') + 1);
      final v = [
        ...money.whole ? _wholeNumbers(after) : _numbers(after),
        ...amounts,
      ].where((n) => _inRange(n, priceRange) && n != liters).firstOrNull;
      if (v != null) price = v;
    }

    // Total: labelled amounts, skipping change, tax, cash tendered etc.
    if (_totalWord.hasMatch(line) && !_notTotal.hasMatch(line)) {
      totals.addAll(amounts.where((n) => _inRange(n, totalRange)));
    }
  }

  if (!money.whole) {
    if (_tableRow(lines, priceRange, volumeRange) case final row?) {
      liters = row.liters;
      price = row.price;
    }
  }

  // Prefer a total that agrees with litres x price; else the largest
  // labelled amount (receipts often repeat the total).
  double? total;
  bool agrees(double t) =>
      liters != null &&
      price != null &&
      (liters * price - t).abs() <=
          (t * 0.01).clamp(unitPrice * 0.03, unitPrice * 0.5);
  if (totals.isNotEmpty) {
    total =
        totals.where(agrees).firstOrNull ??
        totals.reduce((a, b) => a > b ? a : b);
  }

  // Fill a missing value from the other two.
  double round(double v, int places) => double.parse(v.toStringAsFixed(places));
  if (liters == null && price != null && total != null) {
    final v = round(total / price, 2);
    if (_inRange(v, volumeRange)) liters = v;
  } else if (price == null && liters != null && total != null) {
    final v = round(total / liters, money.decimals);
    if (_inRange(v, priceRange)) price = v;
  } else if (total == null && liters != null && price != null) {
    total = round(liters * price, money.decimals);
  }

  // All three present but disagreeing. If changing one digit of the litres
  // settles it, that digit was misread. Otherwise there is no telling which
  // number is wrong, so leave litres and price for the user to type.
  if (liters != null && price != null && total != null && !agrees(total)) {
    final fromTotal = round(total / price, 2);
    if (_inRange(fromTotal, volumeRange) && _oneDigitApart(liters, fromTotal)) {
      liters = fromTotal;
    } else {
      liters = price = null;
    }
  }

  return FuelReceipt(
    liters: liters == null ? null : liters * size,
    pricePerLiter: price == null ? null : price / size,
    total: total,
    // American receipts put the month first.
    date: _date(printed, today, monthFirst: gallons && money.code == 'USD'),
    station: _station(lines),
  );
}

final _tableHeader = RegExp(r'PRICE.*\b(QNTY|QTY|QUANTITY)\b.*\bAM');

/// Litres and price from a table with its labels in a row of their own:
/// "U\Price  Qnty  Amount". Only numbers that multiply out are used.
({double liters, double price})? _tableRow(
  List<String> lines,
  (double, double) priceRange,
  (double, double) volumeRange,
) {
  final header = lines.indexWhere(_tableHeader.hasMatch);
  if (header < 0) return null;
  for (final line in lines.skip(header + 1).take(3)) {
    final n = _numbers(line);
    for (var i = 0; i + 2 < n.length; i++) {
      if (_inRange(n[i], priceRange) &&
          _inRange(n[i + 1], volumeRange) &&
          (n[i] * n[i + 1] - n[i + 2]).abs() <= 0.03) {
        return (liters: n[i + 1], price: n[i]);
      }
    }
  }
  return null;
}

bool _oneDigitApart(double a, double b) {
  final x = a.toStringAsFixed(2), y = b.toStringAsFixed(2);
  if (x.length != y.length) return false;
  var apart = 0;
  for (var i = 0; i < x.length; i++) {
    if (x[i] != y[i]) apart++;
  }
  return apart <= 1;
}

String? _station(List<String> lines) {
  for (final line in lines.take(8)) {
    for (final e in _brands.entries) {
      if (RegExp('\\b${e.key}\\b').hasMatch(line)) return e.value;
    }
  }
  return null;
}

DateTime? _date(List<String> lines, DateTime today, {bool monthFirst = false}) {
  DateTime? valid(int y, int m, int d) {
    if (y < 100) y += 2000;
    if (m < 1 || m > 12 || d < 1 || d > 31) return null;
    final date = DateTime(y, m, d);
    // DateTime rolls 31 Feb into March: reject impossible days.
    if (date.month != m || date.day != d) return null;
    if (date.isAfter(today) || y < 2000) return null;
    return date;
  }

  final ymd = RegExp(r'\b(20\d{2})[-/.](\d{1,2})[-/.](\d{1,2})\b');
  // Day first, as in most of the world, unless [monthFirst].
  final dmy = RegExp(r'\b(\d{1,2})[-/.](\d{1,2})[-/.](\d{4}|\d{2})\b');
  final dMonY = RegExp(
    r'\b(\d{1,2})[\s/-]?([A-Z0][A-Z]{2})[A-Z]*[\s/-]?(\d{4}|\d{2})\b',
  );

  for (final line in lines) {
    for (final m in ymd.allMatches(line)) {
      final d = valid(
        int.parse(m.group(1)!),
        int.parse(m.group(2)!),
        int.parse(m.group(3)!),
      );
      if (d != null) return d;
    }
    for (final m in dmy.allMatches(line)) {
      final y = int.parse(m.group(3)!);
      final a = int.parse(m.group(1)!), b = int.parse(m.group(2)!);
      final d = monthFirst ? valid(y, a, b) : valid(y, b, a);
      if (d != null) return d;
    }
    for (final m in dMonY.allMatches(line)) {
      final month = _months[m.group(2)!];
      if (month == null) continue;
      final d = valid(int.parse(m.group(3)!), month, int.parse(m.group(1)!));
      if (d != null) return d;
    }
  }
  return null;
}
