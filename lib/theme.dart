import 'package:material_ui/material_ui.dart';

import 'design/tint.dart';

/// Corner radius of every card and grouped list.
const double kCardRadius = 24;

/// Every card's outline: corners that ease into the curve, as on iOS,
/// instead of a straight edge meeting an arc.
const kCardShape = RoundedSuperellipseBorder(
  borderRadius: BorderRadius.all(Radius.circular(kCardRadius)),
);

/// Corner radius of small icon badges.
const double kBadgeRadius = 8;

/// Minimal, Apple-like look: grouped inset
/// lists on a soft grey ground, hairline separators, Inter, and one quiet
/// accent, the active car's paint, with its pastel for fills.

/// Grouped-list grounds and cards, as on iOS.
const _groundLight = Color(0xFFF2F2F7);
const _cardLight = Color(0xFFFFFFFF);
const _groundDark = Color(0xFF000000);
const _cardDark = Color(0xFF1C1C1E);

/// Extra colours Material's roles don't cover.
@immutable
class MilewardColors extends ThemeExtension<MilewardColors> {
  const MilewardColors({
    required this.due,
    required this.onDue,
    required this.card,
    required this.glass,
    required this.separator,
    required this.secondaryLabel,
    required this.danger,
    this.ok = const Color(0xFF3A8A5F),
    this.caution = const Color(0xFFB7791F),
  });

  /// Reserved for the single next-due item. Nothing else may use it.
  final Color due;
  final Color onDue;

  /// Grouped-list cell background.
  final Color card;

  /// See-through face of the bento cards, over [TintGlow]'s colour.
  final Color glass;

  /// Hairline between rows.
  final Color separator;

  /// Subtitles, captions, trailing values.
  final Color secondaryLabel;

  /// Overdue and expired only.
  final Color danger;

  /// Status dots: fine, and coming up.
  final Color ok;
  final Color caution;

  /// The app theme's colours; a neutral fallback where a screen is shown
  /// under another theme (e.g. a bare MaterialApp in tests).
  static MilewardColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<MilewardColors>() ??
        MilewardColors(
          due: const Color(0xFFF6D9A8),
          onDue: const Color(0xFF5C3B00),
          card: theme.colorScheme.surfaceContainerLowest,
          glass: theme.colorScheme.surfaceContainerLowest,
          separator: theme.colorScheme.outlineVariant,
          secondaryLabel: theme.colorScheme.onSurfaceVariant,
          danger: theme.colorScheme.error,
        );
  }

  @override
  MilewardColors copyWith({
    Color? due,
    Color? onDue,
    Color? card,
    Color? glass,
    Color? separator,
    Color? secondaryLabel,
    Color? danger,
  }) => MilewardColors(
    due: due ?? this.due,
    onDue: onDue ?? this.onDue,
    card: card ?? this.card,
    glass: glass ?? this.glass,
    separator: separator ?? this.separator,
    secondaryLabel: secondaryLabel ?? this.secondaryLabel,
    danger: danger ?? this.danger,
  );

  @override
  MilewardColors lerp(MilewardColors? other, double t) => other == null
      ? this
      : MilewardColors(
          due: Color.lerp(due, other.due, t)!,
          onDue: Color.lerp(onDue, other.onDue, t)!,
          card: Color.lerp(card, other.card, t)!,
          glass: Color.lerp(glass, other.glass, t)!,
          separator: Color.lerp(separator, other.separator, t)!,
          secondaryLabel: Color.lerp(secondaryLabel, other.secondaryLabel, t)!,
          danger: Color.lerp(danger, other.danger, t)!,
          ok: Color.lerp(ok, other.ok, t)!,
          caution: Color.lerp(caution, other.caution, t)!,
        );
}

/// Apple's text sizes on Material's roles, in Inter.
TextTheme _textTheme(Color label, Color secondary) {
  TextStyle s(double size, FontWeight w, {double ls = 0, double h = 1.25}) =>
      TextStyle(
        fontFamily: 'Inter',
        fontSize: size,
        fontWeight: w,
        letterSpacing: ls,
        height: h,
        color: label,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
  return TextTheme(
    displayLarge: s(56, FontWeight.w300, ls: -1.6, h: 1.05),
    displayMedium: s(44, FontWeight.w300, ls: -1.2, h: 1.05),
    displaySmall: s(36, FontWeight.w400, ls: -0.8, h: 1.1),
    headlineLarge: s(34, FontWeight.w700, ls: -0.6, h: 1.12), // large title
    headlineMedium: s(28, FontWeight.w700, ls: -0.4),
    headlineSmall: s(22, FontWeight.w600, ls: -0.3),
    titleLarge: s(20, FontWeight.w600, ls: -0.3),
    titleMedium: s(17, FontWeight.w600, ls: -0.2),
    titleSmall: s(15, FontWeight.w600, ls: -0.1),
    bodyLarge: s(17, FontWeight.w400, ls: -0.2, h: 1.3),
    bodyMedium: s(15, FontWeight.w400, ls: -0.1, h: 1.3),
    bodySmall: s(13, FontWeight.w400, h: 1.3).copyWith(color: secondary),
    labelLarge: s(15, FontWeight.w600, ls: -0.1),
    labelMedium: s(13, FontWeight.w500),
    labelSmall: s(11, FontWeight.w500, ls: 0.1),
  );
}

/// App theme for the active vehicle's tint seed.
ThemeData buildTheme(Color seed, Brightness brightness) {
  final light = brightness == Brightness.light;
  final ground = light ? _groundLight : _groundDark;
  final card = light ? _cardLight : _cardDark;
  final label = light ? const Color(0xFF1C1C1E) : const Color(0xFFF5F5F7);
  final secondary = light
      ? const Color(
          0xC23C3C43,
        ) // darker than iOS's 62%: it sits on tinted glass
      : const Color(0x99EBEBF5);
  final separator = light ? const Color(0x293C3C43) : const Color(0x66545458);
  final glass = light ? const Color(0x99FFFFFF) : const Color(0x1CFFFFFF);
  final danger = light ? const Color(0xFFD1372A) : const Color(0xFFFF6A5C);

  final scheme = schemeFor(seed, brightness).copyWith(
    surface: ground,
    onSurface: label,
    onSurfaceVariant: secondary,
    surfaceContainerLowest: card,
    surfaceContainerLow: card,
    surfaceContainer: light ? const Color(0xFFEDEDF2) : const Color(0xFF2C2C2E),
    surfaceContainerHigh: light
        ? const Color(0xFFE5E5EA)
        : const Color(0xFF2C2C2E),
    surfaceContainerHighest: light
        ? const Color(0xFFE5E5EA)
        : const Color(0xFF3A3A3C),
    outlineVariant: separator,
    error: danger,
  );
  final text = _textTheme(label, secondary);
  const r12 = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
  );

  return ThemeData(
    colorScheme: scheme,
    fontFamily: 'Inter',
    textTheme: text,
    scaffoldBackgroundColor: ground,
    // Chips paint this behind their own colour, which hid the glass.
    canvasColor: Colors.transparent,
    extensions: [
      MilewardColors(
        due: light ? const Color(0xFFF6D9A8) : const Color(0xFF5C4210),
        onDue: light ? const Color(0xFF5C3B00) : const Color(0xFFFFDDA8),
        card: card,
        glass: glass,
        separator: separator,
        secondaryLabel: secondary,
        danger: danger,
        ok: light ? const Color(0xFF3A8A5F) : const Color(0xFF5FBF8A),
        caution: light ? const Color(0xFFB7791F) : const Color(0xFFE0A84A),
      ),
    ],
    appBarTheme: AppBarTheme(
      centerTitle: true,
      backgroundColor: ground,
      foregroundColor: label,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: text.titleMedium,
    ),
    cardTheme: CardThemeData(color: card, elevation: 0, shape: kCardShape),
    dividerTheme: DividerThemeData(
      color: separator,
      thickness: 0.5,
      space: 0.5,
    ),
    listTileTheme: ListTileThemeData(
      titleTextStyle: text.bodyLarge,
      subtitleTextStyle: text.bodySmall,
      iconColor: scheme.primary,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: glass,
      selectedColor: scheme.primaryContainer,
      // Glass on a glass card needs an edge to read as a button.
      side: BorderSide(color: separator, width: 0.5),
      shape: const StadiumBorder(),
      labelStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w500),
      showCheckmark: false,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: const StadiumBorder(),
        textStyle: text.titleMedium,
        minimumSize: const Size(64, 50),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: const StadiumBorder(),
        side: BorderSide(color: separator),
        textStyle: text.labelLarge,
        minimumSize: const Size(64, 48),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(textStyle: text.labelLarge),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: card,
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide.none,
      ),
      // Large text wraps instead of ending in "…".
      helperMaxLines: 4,
      errorMaxLines: 4,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: ground,
      indicatorColor: scheme.primaryContainer,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: r12,
      contentTextStyle: text.bodyMedium?.copyWith(
        color: light ? Colors.white : label,
      ),
      backgroundColor: light
          ? const Color(0xF21C1C1E)
          : const Color(0xFF3A3A3C),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
    ),
  );
}
