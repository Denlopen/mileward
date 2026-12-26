import 'dart:ui' show Rect;

import 'dashboard_reader.dart';
import 'odometer_check.dart' show kOdometerJump;

/// A number that may be the odometer, as the dashboard shows it (km or
/// miles), and where it is in the photo.
typedef OdometerGuess = ({int figure, double sure, Rect place});

/// Clocks, dates, temperatures, speed and fuel use.
final _notDistance = RegExp(
  r'\d:\d|\d/\d+/|\+\d{2,3} |/h|/l|l/|mph|mpg|min',
  caseSensitive: false,
);
final _number = RegExp(r'(?<![\d.])(\d{1,7})(\.\d)?(?!\d)');
final _comma = RegExp(r'(?<=\d),(?=\d{3}(?!\d))');
final _total = RegExp(r'odo|total|\btot\b', caseSensitive: false);
final _trip = RegExp('trip', caseSensitive: false);
final _unit = RegExp(r'(km|mi|miles)\W*$', caseSensitive: false);

/// The numbers in [found] that may be the odometer, likeliest first.
///
/// [box] is where the owner marked the odometer: only numbers there count, and
/// the longest one wins. Without it the likely ones are told from the dial,
/// the trip meter and the rest by their length and the words beside them.
///
/// [last] is the vehicle's last reading, in what the dashboard shows. Numbers
/// that fit it go first. It never makes a number up, but it can drop a last
/// digit: a tenths drum or the edge of the display read as one more. The full
/// number then follows, in case the vehicle really went that far.
///
/// A guess can be wrong even when it looks right, so always have it confirmed.
List<OdometerGuess> guessOdometer(
  List<DashboardText> found, {
  Rect? box,
  int? last,
}) {
  bool fits(int n) => last != null && n >= last && n - last < kOdometerJump;

  final ranked = <({bool fits, double score, OdometerGuess guess})>[];
  for (final item in found) {
    if (box != null && !_marks(box, item.place)) continue;
    final text = item.text.replaceAll(_comma, '');
    if (box == null && _notDistance.hasMatch(text)) continue;
    for (final m in _number.allMatches(text)) {
      final digits = m[1]!;
      final figure = int.parse(digits);
      final score = box != null
          ? digits.length + item.sure
          : _score(item, text, digits, tenths: m[2] != null, found: found);
      if (figure == 0 || score == null) continue;
      final shorter = figure ~/ 10;
      for (final n in [
        figure,
        if (last != null && last > 0 && !fits(figure) && fits(shorter)) shorter,
      ]) {
        // More than any vehicle has done.
        if (n > 999999) continue;
        ranked.add((
          fits: fits(n),
          score: score,
          guess: (figure: n, sure: item.sure, place: item.place),
        ));
      }
    }
  }
  ranked.sort(
    (a, b) => a.fits != b.fits ? (a.fits ? -1 : 1) : b.score.compareTo(a.score),
  );
  final seen = <int>{};
  return [
    for (final r in ranked)
      if (seen.add(r.guess.figure)) r.guess,
  ];
}

/// Whether [box] is around [text], even if one is a good deal wider.
bool _marks(Rect box, Rect text) =>
    box.contains(text.center) || text.contains(box.center);

/// How much [digits] in [item] look like an odometer, or null if they don't.
double? _score(
  DashboardText item,
  String text,
  String digits, {
  required bool tenths,
  required List<DashboardText> found,
}) {
  final figure = int.parse(digits);
  if (digits.length < 3 || digits.length > 6 || item.sure < 0.8) return null;
  // Marks on the dial.
  if (figure <= 320 && figure % 10 == 0) return null;

  final p = item.place;
  bool beside(DashboardText other, double rows) =>
      (other.place.center.dy - p.center.dy).abs() < rows * p.height &&
      other.place.left < p.right + p.height &&
      other.place.right > p.left - 5 * p.height;

  var score = item.sure;
  if ('$figure'.length >= 4) score++;
  if (digits.length >= 5) score++;
  if (tenths && digits.length < 5) score -= 1.5;
  if (_unit.hasMatch(text)) score += 0.5;
  if (_total.hasMatch(text)) score += 1.5;
  if (found.any((o) => _total.hasMatch(o.text) && beside(o, 2.2))) score += 1.5;
  if (found.any((o) => _trip.hasMatch(o.text) && beside(o, 0.7))) score -= 1.5;
  return score < 2.4 ? null : score;
}
