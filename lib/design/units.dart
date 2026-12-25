/// What distances and fuel are shown and typed in. Records are always kept in
/// km and litres, so changing this changes no data. No widgets, easy to test.
library;

import 'package:intl/intl.dart';

const _kmPerMile = 1.609344;

/// What a US pump counts in.
const kLitresPerUsGallon = 3.785411784;

/// Only for mpg in the UK, where fuel itself is sold by the litre.
const _litresPerUkGallon = 4.54609;

enum Units {
  metric('Kilometres and litres', 'Fuel use in L/100 km'),
  us('Miles and gallons', 'US gallons, fuel use in mpg'),
  uk('Miles and litres', 'As in the UK, fuel use in mpg');

  const Units(this.label, this.about);
  final String label;
  final String about;

  bool get miles => this != metric;
  bool get gallons => this == us;

  /// `km` or `mi`, after a number.
  String get distanceUnit => miles ? 'mi' : 'km';

  /// As in "cost per km".
  String get perDistance => miles ? 'mile' : 'km';

  String get volumeUnit => gallons ? 'gal' : 'L';
  String get volumeWord => gallons ? 'gallon' : 'litre';

  /// For a settings row.
  String get short => '$distanceUnit · $volumeUnit';

  static final _whole = NumberFormat.decimalPattern();
  static final _hundredths = NumberFormat('#,##0.00');

  // --- Distance ---

  int fromKm(int km) => miles ? (km / _kmPerMile).round() : km;
  int toKm(int distance) => miles ? (distance * _kmPerMile).round() : distance;

  /// `48,210`, without the unit.
  String figure(int km) => _whole.format(fromKm(km));

  /// `48,210 km`.
  String distance(int km) => '${figure(km)} $distanceUnit';

  double costPer(double perKm) => miles ? perKm * _kmPerMile : perKm;

  static int? _digits(String? raw) =>
      int.tryParse((raw ?? '').trim().replaceAll(',', ''));

  /// The km for a distance as typed, or null when blank. One that still reads
  /// as [was] is [was]: 48,210 km is shown as 29,956 miles, which is 48,209 km.
  int? readKm(String? raw, {int? was}) {
    final d = _digits(raw);
    if (d == null) return null;
    return was != null && fromKm(was) == d ? was : toKm(d);
  }

  String get _askWhole =>
      'Enter whole ${miles ? 'miles' : 'kilometres'}, e.g. ';

  /// What is wrong with an odometer reading as typed, if anything.
  String? checkOdometer(String? raw) {
    if ((raw ?? '').trim().isEmpty) return null;
    final d = _digits(raw);
    if (d == null || d < 0) return '${_askWhole}50000';
    return toKm(d) > 2000000 ? 'That reading looks too high' : null;
  }

  /// The same for a service interval, where 0 turns it off.
  String? checkInterval(String? raw) {
    if ((raw ?? '').trim().isEmpty) return null;
    final d = _digits(raw);
    if (d == null || d < 0) return '${_askWhole}10000';
    final least = miles ? 600 : 1000;
    if (d != 0 && d < least) {
      return 'Use 0 to turn off, or at least $least $distanceUnit';
    }
    return toKm(d) > 1000000 ? 'That interval looks too high' : null;
  }

  /// A usual service interval, to the nearest 500 miles rather than 6,214.
  int usualInterval(int km) =>
      miles ? toKm((km / _kmPerMile / 500).round() * 500) : km;

  // --- Fuel ---

  double get _litres => gallons ? kLitresPerUsGallon : 1;

  double fromLitres(double litres) => litres / _litres;
  double toLitres(double volume) => volume * _litres;

  /// A price per litre as a price per litre or gallon, and back.
  double pricePer(double perLitre) => perLitre * _litres;
  double pricePerLitre(double price) => price / _litres;

  /// `24.39 L`.
  String volume(double litres) =>
      '${_hundredths.format(fromLitres(litres))} $volumeUnit';

  /// What a form shows. US pumps count in thousandths.
  String editVolume(double volume) => volume.toStringAsFixed(gallons ? 3 : 2);

  String get economyUnit => miles ? 'mpg' : 'L/100 km';

  /// `6.4`, or miles per gallon.
  String economy(double litresPer100Km) => switch (this) {
    metric => litresPer100Km,
    us => 100 / _kmPerMile / (litresPer100Km / kLitresPerUsGallon),
    uk => 100 / _kmPerMile / (litresPer100Km / _litresPerUkGallon),
  }.toStringAsFixed(1);

  /// A first guess, from the same two countries as [Currency.guess].
  static Units guess({String? zone, String? language}) =>
      switch (zone ?? (language == 'US' ? null : language)) {
        'US' || 'PR' || 'LR' => us,
        'GB' || 'IM' || 'JE' || 'GG' => uk,
        _ => metric,
      };
}
