import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:mileward/features/fuel/dashboard_reader.dart';
import 'package:mileward/features/fuel/odometer_guess.dart';

/// Text whose middle is at [x], [y].
DashboardText at(double x, double y, String text, {double sure = 0.95}) => (
  text: text,
  sure: sure,
  place: Rect.fromLTRB(x - 0.06, y - 0.015, x + 0.06, y + 0.015),
);

Rect around(double x, double y) =>
    Rect.fromLTRB(x - 0.08, y - 0.03, x + 0.08, y + 0.03);

void main() {
  List<int> figures(List<DashboardText> found, {Rect? box, int? last}) => [
    for (final g in guessOdometer(found, box: box, last: last)) g.figure,
  ];

  group('without a box', () {
    test('passes over the dial, clock, date, speed and fuel use', () {
      expect(
        figures([
          at(0.2, 0.2, '120'),
          at(0.3, 0.2, '180'),
          at(0.8, 0.1, '12:45'),
          at(0.8, 0.2, '27/12/2026'),
          at(0.5, 0.3, '105 km/h'),
          at(0.5, 0.4, '14.5 km/L'),
          at(0.5, 0.8, '48210 km'),
        ]),
        [48210],
      );
    });

    test('goes by the words beside a number', () {
      expect(
        figures([
          at(0.3, 0.7, 'TRIP'),
          at(0.45, 0.7, '1234'),
          at(0.3, 0.9, 'ODO'),
          at(0.45, 0.9, '5678'),
        ]).first,
        5678,
      );
    });

    test('a doubtful or unlikely number is not guessed', () {
      expect(figures([at(0.5, 0.5, '48210', sure: 0.5)]), isEmpty);
      expect(figures([at(0.5, 0.5, '567')]), isEmpty);
      expect(figures([at(0.5, 0.5, 'READY')]), isEmpty);
      expect(figures([]), isEmpty);
    });
  });

  group('with a box', () {
    final found = [at(0.5, 0.3, '99999 km'), at(0.5, 0.8, '515')];

    test('only what is in it counts, however short', () {
      expect(figures(found, box: around(0.5, 0.8)), [515]);
      expect(figures(found, box: around(0.1, 0.1)), isEmpty);
    });

    test('text much wider than the box still counts', () {
      const wide = (
        text: 'ODO 48210 km',
        sure: 0.9,
        place: Rect.fromLTRB(0.1, 0.78, 0.9, 0.82),
      );
      const box = Rect.fromLTRB(0.2, 0.77, 0.45, 0.83);
      expect(figures([wide], box: box), [48210]);
    });
  });

  test('reads commas and leaves tenths out', () {
    final box = around(0.5, 0.5);
    expect(figures([at(0.5, 0.5, '48,210 km')], box: box), [48210]);
    expect(figures([at(0.5, 0.5, '48210.7')], box: box), [48210]);
  });

  group('with the last reading', () {
    test('a number that fits it goes first', () {
      final found = [at(0.5, 0.3, '99999 km'), at(0.5, 0.8, '48210')];
      expect(figures(found), [99999, 48210]);
      expect(figures(found, last: 48000), [48210, 99999]);
    });

    test('an extra last digit is dropped, with the full number next', () {
      final found = [at(0.5, 0.8, '482103')];
      expect(figures(found, last: 48000), [48210, 482103]);
      expect(figures(found, last: 482000), [482103]);
      expect(figures(found), [482103]);
    });

    test('a number that does not fit is still offered as it is', () {
      final box = around(0.5, 0.8);
      expect(figures([at(0.5, 0.8, '4821')], box: box, last: 48000), [4821]);
    });
  });

  test('says where the number is, and offers it once', () {
    final found = [at(0.5, 0.8, '48210 km'), at(0.5, 0.3, '48210')];
    final guess = guessOdometer(found).single;
    expect(guess.place, found.first.place);
    expect(guess.sure, 0.95);
  });
}
