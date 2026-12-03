import 'package:flutter/material.dart';

/// Brand colours that Material's ColorScheme has no slot for
/// (lime progress colour, the floating nav bar, soft chips).
///
/// A ThemeExtension lets every screen read them with
/// `Theme.of(context).extension<AppColors>()!` and they switch
/// automatically between light and dark.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.progress,
    required this.onProgress,
    required this.soft,
    required this.onSoft,
    required this.muted,
    required this.border,
    required this.nav,
    required this.navBorder,
    required this.navMuted,
  });

  final Color progress; // lime: rings, ticks, active nav pill
  final Color onProgress; // text on lime
  final Color soft; // pale berry chips and avatars
  final Color onSoft;
  final Color muted; // secondary text
  final Color border; // thin card borders
  final Color nav; // floating bottom bar
  final Color navBorder;
  final Color navMuted; // inactive nav icons

  // Values copied from the wireframes (light and dark).
  static const light = AppColors(
    progress: Color(0xFFB5D043),
    onProgress: Color(0xFF26300A),
    soft: Color(0xFFF0E3EA),
    onSoft: Color(0xFF7A1042),
    muted: Color(0xFF6E6269),
    border: Color(0xFFECE8E6),
    nav: Color(0xFF1B1118),
    navBorder: Color(0xFF1B1118),
    navMuted: Color(0xFFA3939B),
  );

  static const dark = AppColors(
    progress: Color(0xFFB5D043),
    onProgress: Color(0xFF26300A),
    soft: Color(0xFF2E1622),
    onSoft: Color(0xFFF2C6D8),
    muted: Color(0xFFA3939B),
    border: Color(0xFF2D2128),
    nav: Color(0xFF1A1217),
    navBorder: Color(0xFF2D2128),
    navMuted: Color(0xFFA3939B),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      progress: l(progress, other.progress),
      onProgress: l(onProgress, other.onProgress),
      soft: l(soft, other.soft),
      onSoft: l(onSoft, other.onSoft),
      muted: l(muted, other.muted),
      border: l(border, other.border),
      nav: l(nav, other.nav),
      navBorder: l(navBorder, other.navBorder),
      navMuted: l(navMuted, other.navMuted),
    );
  }
}

/// Builds the app theme. [arabic] swaps the fonts: Arabic text uses
/// Cairo (headings) and IBM Plex Sans Arabic (body).
ThemeData buildTheme(Brightness brightness, {required bool arabic}) {
  final dark = brightness == Brightness.dark;
  final extra = dark ? AppColors.dark : AppColors.light;

  final scheme = ColorScheme(
    brightness: brightness,
    primary: dark ? const Color(0xFFB8346F) : const Color(0xFF7A1042),
    onPrimary: Colors.white,
    secondary: extra.progress,
    onSecondary: extra.onProgress,
    error: const Color(0xFFB3261E),
    onError: Colors.white,
    surface: dark ? const Color(0xFF1A1217) : Colors.white,
    onSurface: dark ? const Color(0xFFF4EDF0) : const Color(0xFF1B1118),
    outline: extra.border,
    outlineVariant: extra.border,
  );
  final background = dark ? const Color(0xFF0F0A0D) : const Color(0xFFF6F5F4);

  final heading = arabic ? 'Cairo' : 'Syne';
  final body = arabic ? 'IBMPlexSansArabic' : 'Figtree';
  // Fallback: if a glyph is missing (e.g. Arabic name in English mode),
  // Flutter tries the other script's font.
  final fallback = arabic ? ['Figtree'] : ['IBMPlexSansArabic'];

  TextStyle h(double size, FontWeight w) =>
      _font(heading, size, w, fallback, scheme.onSurface);
  TextStyle b(double size, FontWeight w) =>
      _font(body, size, w, fallback, scheme.onSurface);

  final textTheme = TextTheme(
    displaySmall: h(34, FontWeight.w800),
    headlineMedium: h(30, FontWeight.w800),
    headlineSmall: h(24, FontWeight.w800),
    titleLarge: h(20, FontWeight.w700),
    titleMedium: b(16, FontWeight.w700),
    titleSmall: b(14, FontWeight.w600),
    bodyLarge: b(16, FontWeight.w400),
    bodyMedium: b(14, FontWeight.w400),
    bodySmall: b(12, FontWeight.w500),
    labelLarge: b(15, FontWeight.w700),
    labelMedium: b(13, FontWeight.w600),
    labelSmall: b(11, FontWeight.w700),
  );

  const radius = 20.0;

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: background,
    textTheme: textTheme,
    fontFamily: body,
    extensions: [extra],
    cardTheme: CardThemeData(
      color: scheme.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: extra.border),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        textStyle: textTheme.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: textTheme.headlineSmall,
    ),
    dividerTheme: DividerThemeData(color: extra.border, thickness: 1),
  );
}

/// Variable fonts (Syne, Figtree, Cairo) hold every weight in one file.
/// Setting `fontVariations` tells the font engine which weight to draw;
/// `fontWeight` alone is not always enough for variable fonts.
TextStyle _font(
  String family,
  double size,
  FontWeight weight,
  List<String> fallback,
  Color color,
) {
  const variable = {'Syne', 'Figtree', 'Cairo'};
  return TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: size,
    fontWeight: weight,
    fontVariations: variable.contains(family)
        ? [FontVariation.weight(weight.value.toDouble())]
        : null,
    color: color,
  );
}
