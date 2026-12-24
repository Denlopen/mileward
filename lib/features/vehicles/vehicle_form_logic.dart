/// Pure rules for the vehicle form. No widgets, easy to test.
library;

const fuelTypes = <String, String>{
  'petrol': 'Petrol',
  'diesel': 'Diesel',
  'hybrid': 'Hybrid',
  'electric': 'Electric',
};

/// Upper-cases a plate and collapses runs of spaces: " abc  1234 " -> "ABC 1234".
String normalizePlate(String raw) =>
    raw.trim().toUpperCase().replaceAll(RegExp(r'\s+'), ' ');

/// Trims; returns null for an empty optional field.
String? optionalText(String raw) {
  final t = raw.trim();
  return t.isEmpty ? null : t;
}

String? validateRequired(String? raw, String what) =>
    (raw == null || raw.trim().isEmpty) ? 'Enter the $what' : null;

String? validatePlate(String? raw) {
  final p = normalizePlate(raw ?? '');
  if (p.isEmpty) return 'Enter the plate number';
  if (p.length > 20) return 'Plate is too long (20 characters max)';
  if (!RegExp(r'^[A-Z0-9 \-]+$').hasMatch(p)) {
    return 'Use letters, numbers, spaces or dashes';
  }
  return null;
}

/// Year is optional. [now] is injectable for tests.
String? validateYear(String? raw, {DateTime? now}) {
  final t = (raw ?? '').trim();
  if (t.isEmpty) return null;
  final y = int.tryParse(t);
  final max = (now ?? DateTime.now()).year + 1;
  if (y == null || y < 1900 || y > max) return 'Enter a year from 1900 to $max';
  return null;
}

/// Odometer is optional (blank means not recorded yet), whole km, >= 0.
String? validateOdometer(String? raw) {
  final t = (raw ?? '').trim().replaceAll(',', '');
  if (t.isEmpty) return null;
  final km = int.tryParse(t);
  if (km == null || km < 0) return 'Enter whole kilometres, e.g. 50000';
  if (km > 2000000) return 'That reading looks too high';
  return null;
}

int? parseOdometer(String raw) => int.tryParse(raw.trim().replaceAll(',', ''));

/// Service interval in km is optional (blank = default). 0 disables the
/// km-based reminder; otherwise at least 1000 km.
String? validateIntervalKm(String? raw) {
  final t = (raw ?? '').trim().replaceAll(',', '');
  if (t.isEmpty) return null;
  final km = int.tryParse(t);
  if (km == null || km < 0) return 'Enter whole kilometres, e.g. 10000';
  if (km != 0 && km < 1000) return 'Use 0 to turn off, or at least 1000 km';
  if (km > 1000000) return 'That interval looks too high';
  return null;
}

/// Service interval in months is optional (blank = default). 0 disables the
/// months-based reminder; otherwise at least 1 month.
String? validateIntervalMonths(String? raw) {
  final t = (raw ?? '').trim();
  if (t.isEmpty) return null;
  final months = int.tryParse(t);
  if (months == null || months < 0) return 'Enter whole months, e.g. 6';
  if (months > 120) return 'That interval looks too long';
  return null;
}

/// Parses an interval field; blank (or unparsable) gives [fallback].
int parseInterval(String raw, int fallback) =>
    int.tryParse(raw.trim().replaceAll(',', '')) ?? fallback;
