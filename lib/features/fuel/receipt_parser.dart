/// Reads a fuel receipt's recognised text into fill-up fields. Pure Dart,
/// easy to test; the OCR itself happens elsewhere.
///
/// Malaysian pump receipts vary by brand and printer, so this looks for
/// labelled values (litres, price per litre, total, date) rather than fixed
/// positions, then cross-checks them: litres x price must match the total.
/// When one of the three is missing it is worked out from the other two.
/// Anything implausible or contradictory is dropped rather than guessed.
library;

import '../../design/currency.dart';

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

final _slip = RegExp(r'(?<=\d)[OoIlS]|[OoIlS](?=\d)|(?<=\d[.,])[OoIlS]');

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
        final c => c,
      },
    );
    if (fixed == line) return line;
    line = fixed;
  }
}

/// "3.200 L @ 2.15" can be read as "3.200 £ @ 2.15".
final _poundForL = RegExp(r'(?<=\d\s*)£\s*@');

final _litersWord = RegExp(r'\b(LITRES?|LITERS?|LTRS?|VOL(UME)?|QTY)\b');
final _litersSuffix = RegExp(
  r'(\d+\.\d{1,3})\s*(L|LTR|LTRS|LITRES?|LITERS?)\b',
);
final _priceWord = RegExp(r'(RM\s*/\s*L|/\s*L\b|/\s*LTR|PRICE|UNIT|HARGA|@)');
final _totalWord = RegExp(r'\b(TOTAL|AMOUNT|AMT|JUMLAH|NETT|SALE)\b');
final _notTotal = RegExp(
  r'\b(SUB\s*TOTAL|CHANGE|BAKI|TAX|SST|GST|ROUNDING|CASH|TENDER|POINTS?|'
  r'MESRA|BONUSLINK|BALANCE|TUNAI|KEMBALI(AN)?|BAYAR)\b',
);

FuelReceipt parseFuelReceipt(
  String text, {
  DateTime? now,
  Currency money = Currency.ringgit,
}) {
  final priceRange = (money.litre * 0.25, money.litre * 10);
  final totalRange = (money.litre * 0.5, money.litre * 1000);
  final today = now ?? DateTime.now();
  final lines = [
    for (final l in text.split(RegExp(r'\r?\n')))
      // Before upper-casing too, so a lowercase l still reads as 1.
      if (l.trim().isNotEmpty)
        _fixDigits(_fixDigits(l.trim()).toUpperCase())
            .replaceAllMapped(_poundForL, (m) => 'L @'),
  ];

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
      if (_inRange(v, _litersRange)) liters = v;
    } else if (liters == null && !forMoney && _litersWord.hasMatch(line)) {
      final v = nums.where((n) => _inRange(n, _litersRange)).firstOrNull;
      if (v != null) liters = v;
    }

    // Price per litre: a price label, and a value in the per-litre range.
    // "TOTAL HARGA" is what was paid, not the price.
    if (price == null &&
        _priceWord.hasMatch(line) &&
        !(money.whole && _totalWord.hasMatch(line))) {
      final v = amounts
          .where((n) => _inRange(n, priceRange) && n != liters)
          .firstOrNull;
      if (v != null) price = v;
    }

    // Total: labelled amounts, skipping change, tax, cash tendered etc.
    if (_totalWord.hasMatch(line) && !_notTotal.hasMatch(line)) {
      totals.addAll(amounts.where((n) => _inRange(n, totalRange)));
    }
  }

  // Prefer a total that agrees with litres x price; else the largest
  // labelled amount (receipts often repeat the total).
  double? total;
  bool agrees(double t) =>
      liters != null &&
      price != null &&
      (liters * price - t).abs() <=
          (t * 0.01).clamp(money.litre * 0.03, money.litre * 0.5);
  if (totals.isNotEmpty) {
    total =
        totals.where(agrees).firstOrNull ??
        totals.reduce((a, b) => a > b ? a : b);
  }

  // Fill a missing value from the other two.
  double round(double v, int places) => double.parse(v.toStringAsFixed(places));
  if (liters == null && price != null && total != null) {
    final v = round(total / price, 2);
    if (_inRange(v, _litersRange)) liters = v;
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
    if (_inRange(fromTotal, _litersRange) &&
        _oneDigitApart(liters, fromTotal)) {
      liters = fromTotal;
    } else {
      liters = price = null;
    }
  }

  return FuelReceipt(
    liters: liters,
    pricePerLiter: price,
    total: total,
    date: _date(lines, today),
    station: _station(lines),
  );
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

DateTime? _date(List<String> lines, DateTime today) {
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
  // Day first, as printed in Malaysia.
  final dmy = RegExp(r'\b(\d{1,2})[-/.](\d{1,2})[-/.](\d{4}|\d{2})\b');
  final dMonY = RegExp(
    r'\b(\d{1,2})[\s-]?([A-Z]{3})[A-Z]*[\s-]?(\d{4}|\d{2})\b',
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
      final d = valid(
        int.parse(m.group(3)!),
        int.parse(m.group(2)!),
        int.parse(m.group(1)!),
      );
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
