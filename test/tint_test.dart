import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_color_utilities/material_color_utilities.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/design/tint.dart';
import 'package:mileward/theme.dart';

double _tone(Color c) => Hct.fromInt(c.toARGB32()).tone;
double _chroma(Color c) => Hct.fromInt(c.toARGB32()).chroma;

void main() {
  test('light scheme field is a pastel (high tone) of the paint hue', () {
    const blue = Color(0xFF2F5F8F);
    final field = schemeFor(blue, Brightness.light).primaryContainer;
    expect(_tone(field), greaterThan(85));
    expect(
      (Hct.fromInt(field.toARGB32()).hue - Hct.fromInt(blue.toARGB32()).hue)
          .abs(),
      lessThan(25),
    );
  });

  test('dark scheme field is dark enough for light text', () {
    final field = schemeFor(
      const Color(0xFF2F5F8F),
      Brightness.dark,
    ).primaryContainer;
    expect(_tone(field), lessThan(40));
  });

  test('neutral paints (silver, black) get a neutral, low-chroma tint', () {
    for (final paint in [const Color(0xFFB9BCBF), const Color(0xFF1E1F21)]) {
      expect(isNeutralPaint(paint), isTrue);
      final field = schemeFor(paint, Brightness.light).primaryContainer;
      expect(_chroma(field), lessThan(12));
    }
    expect(isNeutralPaint(const Color(0xFFB3262D)), isFalse);
  });

  test('the bases include every paint, so a car can go back to its own', () {
    final bases = {for (final b in themeBases) b.color};
    for (final p in paintPresets) {
      expect(bases, contains(p.color), reason: p.name);
    }
    expect(bases, hasLength(themeBases.length));
  });

  /// What the user sees of a theme.
  List<Color> look(Color seed) => [
    for (final b in Brightness.values) ...[
      buildTheme(seed, b).colorScheme.primary,
      buildTheme(seed, b).colorScheme.primaryContainer,
    ],
  ];

  test('every variation changes the theme, however far one goes', () {
    final random = math.Random(1);
    for (final base in themeBases) {
      var color = base.color;
      for (var i = 0; i < 40; i++) {
        final row = variationsOf(color);
        final path = '${base.name}, step $i, $color';
        expect(row.where((v) => v.name.isEmpty).single.color, color);
        expect(row.length, inInclusiveRange(4, 7), reason: path);
        expect({for (final v in row) v.name}, hasLength(row.length));
        for (final v in row.where((v) => v.name.isNotEmpty)) {
          expect(look(v.color), isNot(look(color)), reason: '$path ${v.name}');
        }
        final steps = row.where((v) => v.name.isNotEmpty).toList();
        color = steps[random.nextInt(steps.length)].color;
      }
    }
  });

  test('variations go the way they say', () {
    const blue = Color(0xFF2F5F8F);
    final row = {for (final v in variationsOf(blue)) v.name: v.color};
    expect(row.keys, [
      'Darker',
      'Softer',
      'More teal',
      '',
      'More purple',
      'Richer',
      'Lighter',
    ]);
    double accent(Color c) =>
        _tone(buildTheme(c, Brightness.light).colorScheme.primary);
    expect(accent(row['Darker']!), lessThan(accent(blue) - 4));
    expect(accent(row['Lighter']!), greaterThan(accent(blue) + 4));
    expect(_chroma(row['Softer']!), lessThan(_chroma(blue)));
    expect(_chroma(row['Richer']!), greaterThan(_chroma(blue)));
    final green = themeBases.firstWhere((b) => b.name == 'Green').color;
    expect([
      for (final v in variationsOf(green)) v.name,
    ], containsAllInOrder(['More yellow', '', 'More teal']));
    // Grey has no hue to turn or strengthen.
    expect(
      [for (final v in variationsOf(const Color(0xFF6E7378))) v.name],
      ['Darker', 'Cooler', '', 'Warmer', 'Lighter'],
    );
  });

  test('white text stays readable on every accent', () {
    double luminance(Color c) => c.computeLuminance();
    for (final base in themeBases) {
      for (final v in variationsOf(base.color)) {
        double contrast(Brightness b) =>
            1.05 /
            (luminance(buildTheme(v.color, b).colorScheme.primary) + 0.05);
        final name = '${base.name} ${v.name}';
        expect(contrast(Brightness.light), greaterThan(4.5), reason: name);
        // Large, bold text only.
        expect(contrast(Brightness.dark), greaterThan(3), reason: name);
      }
    }
  });

  test('picked pastels are used exactly as the light field', () {
    const mint = Color(0xFFD9EFE3);
    expect(isPastel(mint), isTrue);
    expect(
      buildTheme(mint, Brightness.light).colorScheme.primaryContainer,
      mint,
    );
    // Factory paints and neutral whites still go through the scheme.
    expect(isPastel(const Color(0xFF2F5F8F)), isFalse);
    expect(isPastel(const Color(0xFFF2F1EC)), isFalse);
    // Dark mode keeps a dark field for contrast.
    expect(
      _tone(buildTheme(mint, Brightness.dark).colorScheme.primaryContainer),
      lessThan(40),
    );
  });
}
