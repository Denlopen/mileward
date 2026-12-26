import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:mileward/data/odometer_box.dart';

void main() {
  test('a box comes back as it was kept', () {
    const box = Rect.fromLTRB(0.25, 0.5, 0.6, 0.58);
    expect(writeOdometerBox(box), '0.2500,0.5000,0.6000,0.5800');
    expect(readOdometerBox(writeOdometerBox(box)), box);
  });

  test('a box dragged past the edge stops at the edge', () {
    expect(
      readOdometerBox(
        writeOdometerBox(const Rect.fromLTRB(-0.1, 0.5, 1.2, 0.75)),
      ),
      const Rect.fromLTRB(0, 0.5, 1, 0.75),
    );
  });

  test('no box, or one that makes no sense, is no box', () {
    for (final kept in [
      null,
      '',
      'here',
      '0.1,0.2,0.3',
      '0.1,0.2,0.3,0.4,0.5',
      '0.1,x,0.3,0.4',
      '0.1,0.2,0.3,1.4',
      '0.1,0.2,NaN,0.4',
      '0.6,0.2,0.3,0.4',
      '0.1,0.2,0.1,0.4',
    ]) {
      expect(readOdometerBox(kept), isNull, reason: '$kept');
    }
  });
}
