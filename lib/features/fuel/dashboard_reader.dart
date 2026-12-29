import 'dart:ui' show Rect;

import 'package:flutter/services.dart' show MethodChannel;

/// A piece of text on a dashboard. [place] is in fractions of the photo, 0 to
/// 1, so it fits the photo at any size. [sure] is the model's confidence, 0 to
/// 1; a wrong number can still score high.
typedef DashboardText = ({String text, double sure, Rect place});

/// DashboardReader.kt, and TextReader.swift on an iPhone.
const _reader = MethodChannel('mileward/dashboard');

/// All the text found in the dashboard photo at [path], read on the phone.
Future<List<DashboardText>> readDashboard(String path) async {
  final found = await _reader.invokeListMethod<Map<Object?, Object?>>('read', {
    'path': path,
  });
  return [
    for (final item in found ?? const <Map<Object?, Object?>>[])
      (
        text: item['text']! as String,
        sure: item['sure']! as double,
        place: Rect.fromLTRB(
          item['left']! as double,
          item['top']! as double,
          item['right']! as double,
          item['bottom']! as double,
        ),
      ),
  ];
}
