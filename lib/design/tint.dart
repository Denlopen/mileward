import 'dart:math' as math;

import 'package:material_color_utilities/material_color_utilities.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';

/// Pure colour logic for Mileward's per-vehicle pastel tint.
/// No widgets here, so it is easy to unit-test.

/// Used when a vehicle has no paint or theme colour yet.
const fallbackSeed = Color(0xFF5B7FA6);

/// Paints this dim in chroma (white, silver, grey, black) have no real hue;
/// a normal tonal scheme would invent one, so they get a neutral scheme.
const _neutralChromaLimit = 10.0;

/// A named colour the user can pick.
class NamedColor {
  const NamedColor(this.name, this.color);
  final String name;
  final Color color;
}

/// Common factory paint families. The owner picks the closest one.
const paintPresets = <NamedColor>[
  NamedColor('White', Color(0xFFF2F1EC)),
  NamedColor('Silver', Color(0xFFB9BCBF)),
  NamedColor('Grey', Color(0xFF6E7378)),
  NamedColor('Black', Color(0xFF1E1F21)),
  NamedColor('Red', Color(0xFFB3262D)),
  NamedColor('Blue', Color(0xFF2F5F8F)),
  NamedColor('Brown', Color(0xFF6B4A35)),
  NamedColor('Green', Color(0xFF2F6B4A)),
  NamedColor('Yellow', Color(0xFFE2B930)),
  NamedColor('Orange', Color(0xFFD9692B)),
];

/// Where a theme colour starts from: the paints, so a car's own is among
/// them, and the hues they leave out. Greys first, then round the rainbow.
const themeBases = <NamedColor>[
  NamedColor('White', Color(0xFFF2F1EC)),
  NamedColor('Silver', Color(0xFFB9BCBF)),
  NamedColor('Grey', Color(0xFF6E7378)),
  NamedColor('Black', Color(0xFF1E1F21)),
  NamedColor('Brown', Color(0xFF6B4A35)),
  NamedColor('Red', Color(0xFFB3262D)),
  NamedColor('Orange', Color(0xFFD9692B)),
  NamedColor('Yellow', Color(0xFFE2B930)),
  NamedColor('Green', Color(0xFF2F6B4A)),
  NamedColor('Teal', Color(0xFF1F6F78)),
  NamedColor('Blue', Color(0xFF2F5F8F)),
  NamedColor('Indigo', Color(0xFF474F9B)),
  NamedColor('Purple', Color(0xFF6F4A93)),
  NamedColor('Pink', Color(0xFFB04A7A)),
  NamedColor('Maroon', Color(0xFF6E2436)),
];

/// The colour a vehicle's theme is seeded from.
Color seedFor(Vehicle? v) {
  if (v == null) return fallbackSeed;
  if (v.tintSource == TintSource.custom && v.customTintArgb != null) {
    return Color(v.customTintArgb!);
  }
  if (v.paintArgb != null) return Color(v.paintArgb!);
  return fallbackSeed;
}

/// True for paints with no meaningful hue (white, silver, grey, black).
bool isNeutralPaint(Color c) =>
    Hct.fromInt(c.toARGB32()).chroma < _neutralChromaLimit;

/// True for a colour that is already a pastel (light, with a real hue).
/// Used as-is for the light field.
bool isPastel(Color c) =>
    !isNeutralPaint(c) && Hct.fromInt(c.toARGB32()).tone > 86;

/// The strongest an accent gets in light mode.
const _fullChroma = 48.0;

/// The accent for a seed: its hue, and its strength and depth as far as text
/// on it stays readable, so that a darker blue gives a darker theme.
Color accentFor(Color seed, Brightness brightness) {
  final hct = Hct.fromInt(seed.toARGB32());
  final light = brightness == Brightness.light;
  final tone = light
      ? (26 + (hct.tone - 20) * 0.72).clamp(26.0, 46.0)
      : (56 + (hct.tone - 40) * (hct.tone < 40 ? 0.3 : 0.12)).clamp(50.0, 59.0);
  if (isNeutralPaint(seed)) {
    return Color(
      Hct.from(hct.hue, light ? 8 : 3, light ? tone : tone - 4).toInt(),
    );
  }
  final own = light
      ? hct.chroma.clamp(12.0, _fullChroma)
      : (hct.chroma < 40 ? 20 + hct.chroma / 2 : hct.chroma);
  // A pastel has little chroma left, but its accent shouldn't look grey.
  final pale = ((hct.tone - 60) / 25).clamp(0.0, 1.0);
  final chroma = own + (math.max(own, 36) - own) * pale;
  return Color(Hct.from(hct.hue, chroma, tone).toInt());
}

/// Material colour scheme for a seed. `primaryContainer` is the pastel
/// field; neutral paints get a neutral (greyish) scheme rather than a
/// random hue.
ColorScheme schemeFor(Color seed, Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: seed,
    brightness: brightness,
    dynamicSchemeVariant: isNeutralPaint(seed)
        ? DynamicSchemeVariant.neutral
        : DynamicSchemeVariant.tonalSpot,
  ).copyWith(primary: accentFor(seed, brightness), onPrimary: Colors.white);
  if (brightness == Brightness.dark || isNeutralPaint(seed)) return scheme;
  // A picked pastel is shown exactly as picked. The rest get a softer one than
  // Material's tone-90 container: quiet, Apple-like.
  if (isPastel(seed)) return scheme.copyWith(primaryContainer: seed);
  final hct = Hct.fromInt(seed.toARGB32());
  final chroma = (6 + hct.chroma * 0.2).clamp(8.0, 16.0);
  return scheme.copyWith(
    primaryContainer: Color(Hct.from(hct.hue, chroma, 92).toInt()),
  );
}

/// Hue names around the wheel, for screen readers and tooltips.
const _hues = [
  (25.0, 'red'),
  (55.0, 'orange'),
  (90.0, 'yellow'),
  (145.0, 'green'),
  (195.0, 'teal'),
  (255.0, 'blue'),
  (310.0, 'purple'),
  (350.0, 'pink'),
];

/// The hue a turn from [from] leads to: further on than one step, or green
/// would be offered "More green".
String _towards(double from, {required bool up}) {
  double ahead(double hue) => (up ? hue - from : from - hue) % 360;
  var best = _hues.first;
  var least = 720.0;
  for (final h in _hues) {
    final way = ahead(h.$1) < 22 ? ahead(h.$1) + 360 : ahead(h.$1);
    if (way < least) (best, least) = (h, way);
  }
  return best.$2;
}

/// The small steps away from a colour, with [color] itself in the middle under
/// the name ''. Every step changes the theme; the ones that no longer would,
/// such as darker than the darkest, are left out.
List<NamedColor> variationsOf(Color color) {
  final now = Hct.fromInt(color.toARGB32());
  final (hue, chroma, tone) = (now.hue, now.chroma, now.tone);
  final grey = isNeutralPaint(color);
  final pale = tone > 80;
  final strong = pale ? 28.0 : _fullChroma;
  final step = pale ? 7.0 : 14.0;

  Color? to(double h, double c, double t) {
    final next = Hct.from((h + 360) % 360, c, t);
    final turn = (next.hue - hue).abs();
    final same =
        (next.tone - tone).abs() < 3 &&
        (next.chroma - chroma).abs() < 4 &&
        (grey || math.min(turn, 360 - turn) < 8);
    return same ? null : Color(next.toInt());
  }

  // Lighter than mid can't be an accent under white text: on to a pastel.
  final darker = pale || tone > 56
      ? to(hue, grey ? chroma : math.max(chroma, 30), 46)
      : tone > 24
      ? to(hue, chroma, math.max(tone - 10, 22))
      : null;
  final lighter = pale
      ? null
      : tone < 46
      ? to(hue, chroma, math.max(tone, 16) + 10)
      : to(hue, math.min(chroma, 20), 90);
  final tintTone = tone.clamp(22.0, 90.0);

  return [
    if (darker != null) NamedColor('Darker', darker),
    if (!grey)
      if (to(hue, math.max(math.min(chroma, strong) - step, 0), tone)
          case final c?)
        NamedColor('Softer', c),
    if (grey)
      NamedColor('Cooler', Color(Hct.from(250, 14, tintTone).toInt()))
    else if (to(hue - 22, chroma, tone) case final c?)
      NamedColor('More ${_towards(hue, up: false)}', c),
    NamedColor('', color),
    if (grey)
      NamedColor('Warmer', Color(Hct.from(70, 14, tintTone).toInt()))
    else if (to(hue + 22, chroma, tone) case final c?)
      NamedColor('More ${_towards(hue, up: true)}', c),
    if (!grey && chroma < strong - 4)
      if (to(hue, math.min(chroma + step, strong), tone) case final c?)
        NamedColor('Richer', c),
    if (lighter != null) NamedColor('Lighter', lighter),
  ];
}
