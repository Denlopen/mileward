/// Reads the screen of a petrol pump. Pure Dart, like the receipt parser.
///
/// A pump shows the total, the volume and the price per litre, in that order,
/// with the labels beside, above or below them. Its price isn't always what is
/// paid: with a subsidy such as BUDI95 it shows the market price. So the price
/// is for the owner to confirm.
library;

import '../../design/currency.dart';
import '../../design/units.dart';

/// What a pump showed. All null when the numbers don't add up. [workedOut] is
/// set when the litres weren't read but follow from the total and the price.
typedef PumpScreen = ({
  double? liters,
  double? pricePerLiter,
  double? total,
  bool workedOut,
});

enum _Kind { total, volume, price }

/// Printed on receipts, not on pumps.
final _receipt = RegExp(
  r'@|\d{1,2}:\d\d|\bTOTAL\b(?!\s*SALE)|\b(RECEIPT|RESIT|INVOICE|TAX|GST|SST|'
  r'CASH|TUNAI|CHANGE|VISA|MASTERCARD|TEL|JUMLAH|QTY|VOLUME|AMOUNT)\b',
);
final _price = RegExp(
  r'/\s*(L|G)|\bPER\s*(LIT|GAL)|\bPRICE\b|\bHARGA\b|\bSELITER\b',
);
final _volume = RegExp(r'\b(LIT(RE|ER)S?|GAL(LON)?S?)\b');
final _money = RegExp(r'\bRM\b|\bSALE\b|\$');
final _gallons = RegExp(r'\bGAL(LON)?S?\b');

/// Segments can leave a gap around the point: "39. 20".
final _number = RegExp(
  r'(?<![\d.,])(\d{1,3})\s?[.,]\s?(\d{2,3})(?![\d]|[.,]\d)',
);

/// Digits whose point was missed: "15077".
final _pointless = RegExp(r'(?<![\d.,])\d{3,5}(?![\d]|[.,]\d)');

/// What [digits] could be with the point put back, for the kind of number.
List<double> _pointed(String digits, _Kind kind) {
  final n = int.parse(digits);
  return switch (kind) {
    _Kind.total => [n / 100],
    _Kind.volume => [n / 1000, n / 100],
    _Kind.price => [
      if (digits.length == 3) n / 100,
      if (digits.length == 4) n / 1000,
    ],
  };
}

_Kind? _labelled(String row) => _price.hasMatch(row)
    ? _Kind.price
    : _volume.hasMatch(row)
    ? _Kind.volume
    : _money.hasMatch(row)
    ? _Kind.total
    : null;

/// The pump screen in [text], which has one row to a line, or null when it
/// doesn't look like one.
PumpScreen? parsePumpScreen(String text, {Currency money = Currency.ringgit}) {
  // Without cents there is no telling thousands from decimals here.
  if (money.whole) return null;
  final rows = [
    for (final l in text.split('\n'))
      if (l.trim().isNotEmpty) l.trim().toUpperCase(),
  ];
  if (rows.any(_receipt.hasMatch)) return null;

  final found = <({double value, _Kind? kind})>[];
  // The same, with numbers whose point was missed, still in order.
  final possible = <({double value, _Kind? kind})>[];
  final missed = <_Kind>{};
  for (var i = 0; i < rows.length; i++) {
    // A label in a row of its own, above the number or else below it.
    _Kind? alone(int at) =>
        at < 0 ||
            at >= rows.length ||
            _number.hasMatch(rows[at]) ||
            _pointless.hasMatch(rows[at])
        ? null
        : _labelled(rows[at]);
    final kind = _labelled(rows[i]) ?? alone(i - 1) ?? alone(i + 1);
    for (final m in _number.allMatches(rows[i])) {
      final one = (value: double.parse('${m[1]}.${m[2]}'), kind: kind);
      found.add(one);
      possible.add(one);
    }
    if (kind == null || _number.hasMatch(rows[i])) continue;
    for (final m in _pointless.allMatches(rows[i])) {
      missed.add(kind);
      for (final value in _pointed(m[0]!, kind)) {
        possible.add((value: value, kind: kind));
      }
    }
  }
  // A few prices for different fuels at most; and something must say that
  // this is a pump.
  if (possible.isEmpty || possible.length > 8) return null;
  if (!rows.any((r) => _price.hasMatch(r) || _volume.hasMatch(r))) return null;

  final size = rows.any(_gallons.hasMatch) ? kLitresPerUsGallon : 1.0;
  bool isVolume(double v) => v >= 0.5 / size && v <= 200 / size;
  bool isPrice(double v) =>
      v >= money.litre * size * 0.25 && v <= money.litre * size * 10;
  PumpScreen screen(
    double volume, {
    double? price,
    double? total,
    bool workedOut = false,
  }) => (
    liters: volume * size,
    pricePerLiter: price == null ? null : price / size,
    total: total,
    workedOut: workedOut,
  );
  const nothing = (
    liters: null,
    pricePerLiter: null,
    total: null,
    workedOut: false,
  );

  // All three, in the order pumps show them.
  for (var t = 0; t < possible.length; t++) {
    for (var v = t + 1; v < possible.length; v++) {
      for (var p = v + 1; p < possible.length; p++) {
        final total = possible[t].value;
        final volume = possible[v].value;
        final price = possible[p].value;
        // Litres shown to two decimals are up to half a hundredth out.
        if (isVolume(volume) &&
            isPrice(price) &&
            (volume * price - total).abs() <= 0.005 * price + 0.01) {
          return screen(volume, price: price, total: total);
        }
      }
    }
  }

  // A number without its point is only trusted when all three add up.
  if (missed.any((k) => !found.any((f) => f.kind == k))) return nothing;

  Set<double> all(_Kind kind) => {
    for (final f in found)
      if (f.kind == kind) f.value,
  };
  final totals = all(_Kind.total);
  final volumes = all(_Kind.volume).where(isVolume).toSet();
  final prices = all(_Kind.price).where(isPrice).toSet();
  double round(double v, int places) => double.parse(v.toStringAsFixed(places));

  if (volumes.length == 1 && prices.isEmpty) {
    final volume = volumes.single;
    if (totals.length != 1) return screen(volume);
    final price = round(totals.single / volume, money.decimals);
    // Else one of the two was misread.
    return isPrice(price)
        ? screen(volume, price: price, total: totals.single)
        : nothing;
  }
  // The litres are the hardest to read. With prices for several fuels there is
  // no telling which one was pumped.
  if (volumes.isEmpty && totals.length == 1 && prices.length == 1) {
    final volume = round(totals.single / prices.single, 2);
    if (isVolume(volume)) {
      return screen(
        volume,
        price: prices.single,
        total: totals.single,
        workedOut: true,
      );
    }
  }
  return nothing;
}
