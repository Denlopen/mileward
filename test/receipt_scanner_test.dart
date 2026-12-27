import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mileward/features/fuel/receipt_scanner.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const channel = MethodChannel('mileward/text');

  /// The phone finds [pieces], each on a 20 px high line starting at x, y, in a
  /// photo turned by [tilt] degrees.
  void phone(List<(String, double x, double y)> pieces, {double tilt = 0}) {
    final a = tilt * pi / 180;
    List<double> turned(double x, double y) => [
      x * cos(a) - y * sin(a),
      x * sin(a) + y * cos(a),
    ];
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.arguments, {'path': 'r.jpg'});
      return [
        for (final (text, x, y) in pieces)
          {
            'text': text,
            'corners': [
              ...turned(x, y),
              ...turned(x + 100, y),
              ...turned(x + 100, y + 20),
              ...turned(x, y + 20),
            ],
          },
      ];
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  }

  const rows = [
    ('Litres', 0.0, 0.0),
    ('Price', 0.0, 30.0),
    ('Total', 0.0, 60.0),
    ('20.00', 500.0, 0.0),
    ('2.00', 500.0, 30.0),
    ('40.00', 500.0, 60.0),
  ];
  const text = 'Litres   20.00\nPrice   2.00\nTotal   40.00';

  test('puts each label next to its value', () async {
    phone(rows);
    expect(await readReceipt('r.jpg'), text);
  });

  for (final tilt in [-6.0, 6.0]) {
    test('also when the photo is tilted $tilt degrees', () async {
      phone(rows, tilt: tilt);
      expect(await readReceipt('r.jpg'), text);
    });
  }

  test('a photo without text gives nothing', () async {
    phone([]);
    expect(await readReceipt('r.jpg'), '');
  });
}
