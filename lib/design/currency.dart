/// The money a car is run on: how its amounts are shown, typed and checked.
/// No widgets, easy to test.
library;

import 'package:intl/intl.dart';

import 'currency_table.dart';

class Currency {
  const Currency(
    this.code,
    this.name,
    this.symbol,
    this.litre, {
    required this.regions,
    required this.places,
    this.decimals = 2,
    this.dots = false,
  }) : assert(decimals == 0 || !dots, 'a dot already marks the cents');

  /// ISO 4217, e.g. `MYR`. What is stored.
  final String code;
  final String name;
  final String symbol;

  /// Roughly what a litre of petrol costs. Only sets how far off an amount
  /// has to be to look like a slip, so it needn't be kept up to date.
  final double litre;

  /// Codes of the countries that use it, and their names.
  final List<String> regions;
  final List<String> places;

  /// Three for a few dinars, none for the likes of rupiah.
  final int decimals;

  /// Used without cents.
  bool get whole => decimals == 0;

  /// Thousands are written 12.500, not 12,500.
  final bool dots;

  static final _cents = NumberFormat('#,##0.00');
  static final _mils = NumberFormat('#,##0.000');
  static final _units = NumberFormat('#,##0');

  /// `RM 1,250.50`, `Rp 1.250.000`.
  String text(double v) => '$symbol ${figure(v)}';

  /// [text] without the symbol.
  String figure(double v) => switch (decimals) {
    0 => rounded(v),
    3 => _mils.format(v),
    _ => _cents.format(v),
  };

  /// [figure] without cents, for narrow cards.
  String rounded(double v) {
    final s = _units.format(v);
    return dots ? s.replaceAll(',', '.') : s;
  }

  /// A cost per km. Small in some whole currencies, where 12 and 12.4 differ.
  String perKm(double v) => whole && v < 100 ? v.toStringAsFixed(1) : figure(v);

  /// What a form shows for a stored amount.
  String edit(double v) => whole && v == v.roundToDouble()
      ? v.toStringAsFixed(0)
      : v.toStringAsFixed(decimals == 3 ? 3 : 2);

  /// [edit] for a price per litre: 2.0500 is "2.05", but extra precision
  /// (2.0512) is kept so saving again doesn't change the total.
  String editPrice(double v) => whole
      ? edit(v)
      : v
            .toStringAsFixed(4)
            .replaceFirst(RegExp('(?<=\\.\\d{$decimals}\\d*)0+\$'), '');

  static final _grouped = RegExp(r'^[1-9]\d{0,2}(,\d{3})+(\.\d+)?$');
  static final _plain = RegExp(r'^\d*\.?\d*$');
  static final _commaCents = RegExp(r'^(\d+,\d{1,2}|0,\d+)$');
  static final _wholeGrouped = RegExp(r'^\d{1,3}([.,]\d{3})+$');
  static final _wholePlain = RegExp(r'^\d+(\.\d\d)?$');

  /// An amount as typed, or null when it isn't one. Without cents, 12.500 and
  /// 12,500 are both twelve thousand five hundred, and 12.5 is refused, as it
  /// could mean either. With cents, 2,05 is 2.05.
  double? parse(String? raw) {
    var t = (raw ?? '').replaceAll(' ', '');
    if (whole) {
      if (_wholeGrouped.hasMatch(t)) t = t.replaceAll(RegExp('[.,]'), '');
      // Two decimals are an amount logged before the currency was changed.
      return _wholePlain.hasMatch(t) ? double.tryParse(t) : null;
    }
    if (_grouped.hasMatch(t)) t = t.replaceAll(',', '');
    if (_commaCents.hasMatch(t)) t = t.replaceAll(',', '.');
    return _plain.hasMatch(t) ? double.tryParse(t) : null;
  }

  static final _dotted = RegExp(r'^[1-9]\d{0,2}\.\d{3}$');

  /// Whether [raw] looks like 1.250 meant as 1250, which [parse] takes as 1.25.
  /// Fine for a litre, but nobody pays three decimals.
  bool looksGrouped(String? raw) =>
      decimals == 2 && _dotted.hasMatch((raw ?? '').trim());

  /// What to say when [parse] finds no amount above zero.
  String get askAmount => whole
      ? 'Enter a whole amount, e.g. ${edit(litre)}'
      : 'Enter a positive number';

  /// Why [price] can't be right for a litre, or null when it can.
  String? checkLitre(double price) {
    if (price > litre * 50) return 'That looks too high';
    if (price < litre / 20) return 'That looks too low';
    return null;
  }

  static const ringgit = Currency(
    'MYR',
    'Malaysian ringgit',
    'RM',
    2,
    regions: ['MY'],
    places: ['Malaysia'],
  );

  /// Every currency, by name.
  static final List<Currency> all = [
    for (final line in currencyTable.trim().split('\n')) _read(line),
  ];

  static Currency _read(String line) {
    final [code, name, symbol, decimals, litre, regions, places] = line.split(
      '|',
    );
    return Currency(
      code,
      name,
      symbol,
      double.parse(litre),
      regions: regions.split(' '),
      places: places.split(', '),
      decimals: int.parse(decimals[0]),
      dots: decimals.endsWith('.'),
    );
  }

  static Currency? byCode(Object? code) {
    for (final c in all) {
      if (c.code == code) return c;
    }
    return null;
  }

  /// A first guess: the country of the phone's time zone, or else of its
  /// language. The zone comes first because a phone in Malaysia can well be
  /// in British English. Many outside the US are left on English (United
  /// States), so as a language that says nothing.
  static Currency guess({String? zone, String? language}) =>
      _usedIn(zone) ?? (language == 'US' ? null : _usedIn(language)) ?? ringgit;

  static Currency? _usedIn(String? region) {
    for (final c in all) {
      if (c.regions.contains(region)) return c;
    }
    return null;
  }

  /// The currencies [query] could mean, likeliest first, each with the country
  /// it was found by, if it was. Every word typed has to start a word of the
  /// name, code, symbol or a country: "rup", "idr", "rp" and "indo" all find
  /// the rupiah.
  static List<(Currency, String?)> search(String query) {
    final typed = _words(query);
    if (typed.isEmpty) return [for (final c in all) (c, null)];
    bool starts(Iterable<String> words, String t) =>
        words.any((w) => w.startsWith(t));

    final found = <(int, Currency, String?)>[];
    for (final c in all) {
      final own = {..._words(c.name), ..._words(c.code), ..._words(c.symbol)};
      if (typed.every((t) => starts(own, t))) {
        final exact =
            typed.length == 1 &&
            (_words(c.code).contains(typed[0]) ||
                _words(c.symbol).contains(typed[0]));
        found.add((exact ? 0 : 1, c, null));
        continue;
      }
      for (final place in c.places) {
        final here = _words(place);
        if (typed.every((t) => starts(here, t) || starts(own, t))) {
          found.add((2, c, place));
          break;
        }
      }
    }
    // By hand, as sort() may shuffle equals.
    return [
      for (var rank = 0; rank < 3; rank++)
        for (final (r, c, place) in found)
          if (r == rank) (c, place),
    ];
  }

  static const _accents = 'áàâãäåçéèêëíìîïñóòôõöúùûüčł';
  static const _letters = 'aaaaaaceeeeiiiinooooouuuucl';
  static final _gap = RegExp(r"[\s&(),./-]+");

  /// Lower case, without accents and apostrophes, split into words.
  static List<String> _words(String s) {
    final plain = StringBuffer();
    for (final ch in s.toLowerCase().replaceAll(RegExp("['’]"), '').split('')) {
      final i = _accents.indexOf(ch);
      plain.write(i < 0 ? ch : _letters[i]);
    }
    return [
      for (final w in plain.toString().split(_gap))
        if (w.isNotEmpty) w,
    ];
  }

  @override
  bool operator ==(Object other) => other is Currency && other.code == code;

  @override
  int get hashCode => code.hashCode;
}
