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
