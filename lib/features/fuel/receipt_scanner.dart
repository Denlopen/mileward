import 'dart:math';

import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ocr_rows.dart';
import 'photo_source.dart';

/// Turns a receipt photo into text, on the device. Tests override
/// [receiptScannerProvider] with a fake.
abstract class ReceiptScanner {
  /// Lets the user take or pick a photo and returns its text, or null when
  /// they cancel.
  Future<String?> scan({required bool camera});
}

class PhotoReceiptScanner implements ReceiptScanner {
  const PhotoReceiptScanner();

  @override
  Future<String?> scan({required bool camera}) async {
    final path = await pickPhoto(camera: camera);
    if (path == null) return null;

    try {
      return await readReceipt(path);
    } finally {
      await deletePhotoCopy(path);
    }
  }
}

/// DashboardReader.kt, and TextReader.swift on an iPhone.
const _reader = MethodChannel('mileward/text');

/// The text in the photo at [path], one printed row to a line.
Future<String> readReceipt(String path) async {
  final found = await _reader.invokeListMethod<Map<Object?, Object?>>('read', {
    'path': path,
  });
  final pieces = [
    for (final item in found ?? const <Map<Object?, Object?>>[])
      (
        text: item['text']! as String,
        corners: (item['corners']! as List).cast<double>(),
      ),
  ];
  // Labels and values come back as separate pieces; put each printed row back
  // together so the parser sees "Volume (L)   24.39". On a tilted photo the
  // end of a row is level with the start of another, so level it first.
  final tilt = _tilt([for (final p in pieces) p.corners]);
  return joinRows([for (final p in pieces) _levelled(p.text, p.corners, tilt)]);
}

/// How far the rows slope, in radians: the middle slope of the longer pieces,
/// as a short one's box says little about direction.
double _tilt(List<List<double>> boxes) {
  final slopes = <double>[];
  for (final c in boxes) {
    final across = c[2] - c[0], down = c[3] - c[1];
    final height = (c[7] - c[1]).abs();
    if (across > 3 * height) slopes.add(atan2(down, across));
  }
  slopes.sort();
  return slopes.isEmpty ? 0 : slopes[slopes.length ~/ 2];
}

OcrLine _levelled(String text, List<double> corners, double tilt) {
  final xs = <double>[], ys = <double>[];
  for (var i = 0; i < corners.length; i += 2) {
    final x = corners[i], y = corners[i + 1];
    xs.add(x * cos(tilt) + y * sin(tilt));
    ys.add(y * cos(tilt) - x * sin(tilt));
  }
  return (
    text: text,
    left: xs.reduce(min),
    top: ys.reduce(min),
    bottom: ys.reduce(max),
  );
}

final receiptScannerProvider = Provider<ReceiptScanner>(
  (ref) => const PhotoReceiptScanner(),
);
