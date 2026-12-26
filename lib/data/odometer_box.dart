import 'dart:ui' show Rect;

const _photo = Rect.fromLTRB(0, 0, 1, 1);

/// [box] as kept with a vehicle: left, top, right and bottom in fractions of
/// the photo, so it fits a photo of any size. Any part outside is cut off.
String writeOdometerBox(Rect box) {
  final b = box.intersect(_photo);
  return [
    b.left,
    b.top,
    b.right,
    b.bottom,
  ].map((n) => n.toStringAsFixed(4)).join(',');
}

/// The box [writeOdometerBox] kept. Null if there is none, or if it makes no
/// sense (say, a backup edited by hand): the owner then marks it again.
Rect? readOdometerBox(String? kept) {
  final n = [...?kept?.split(',').map(double.tryParse).nonNulls];
  if (n.length != 4 || n.any((v) => !(v >= 0 && v <= 1))) return null;
  final box = Rect.fromLTRB(n[0], n[1], n[2], n[3]);
  return box.isEmpty ? null : box;
}
