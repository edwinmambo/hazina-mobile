import 'package:material_ui/material_ui.dart';

/// Mercury Fintech Design System (from DESIGN.md):
/// - Light World: Pale Canvas (#FBFCFD), Pure White Surface (#FFFFFF), Lavender Cards (#EDECFB),
///   Deep Ink (#28253B), Secondary Ink (#554E7B), and one confident Indigo Action Pill (#5266EB).
/// - Night World: Deep Ink-Violet (#171721), Raised Night (#1E1E2A), On-Dark (#EDEDF3),
///   Fog (#C3C3CC), Periwinkle (#9CB4E8), and Slate (#70707D).
/// - Quiet refined typography (400–500 weights) and tonal elevation instead of heavy borders/shadows.
abstract final class AppTheme {
  // Mercury Core Brand Tokens (kept aliases for backward compatibility across screens)
  static const Color mercuryIndigo = Color(0xFF5266EB);
  static const Color mercuryIndigoDeep = Color(0xFF3E50C9);
  static const Color mercuryPeriwinkle = Color(0xFF9CB4E8);
  static const Color mercuryCanvas = Color(0xFFFBFCFD);
  static const Color mercurySurfaceTint = Color(0xFFFBFBFF);
  static const Color mercuryLavender = Color(0xFFEDECFB);
  static const Color mercuryNight = Color(0xFF171721);
  static const Color mercuryNightRaised = Color(0xFF1E1E2A);
  static const Color mercuryInk = Color(0xFF28253B);
  static const Color mercuryInkSecondary = Color(0xFF554E7B);
  static const Color mercuryOnDark = Color(0xFFEDEDF3);
  static const Color mercuryFog = Color(0xFFC3C3CC);
  static const Color mercurySlate = Color(0xFF70707D);
  static const Color mercuryHairlineLight = Color(0xFFE3E3EE);
  static const Color mercuryHairlineDark = Color(0xFF303044);

  // Compatibility aliases mapped cleanly to Mercury tokens
  static const Color terracottaPrimary = mercuryIndigo;
  static const Color terracottaDeep = mercuryNight;
  static const Color terracottaContainer = mercuryIndigo;
  static const Color warmGoldAccent = mercuryPeriwinkle;

  // Semantic Status Tokens (quiet, high-contrast Mercury-tuned)
  static const Color success = Color(0xFF146C4B);
  static const Color successContainer = Color(0xFFE0F5EC);
  static const Color onSuccessContainer = Color(0xFF0A3D2A);
  static const Color warning = Color(0xFF8C5808);
  static const Color warningContainer = Color(0xFFFCF0DC);
  static const Color onWarningContainer = Color(0xFF4A2E00);

  static const List<FontFeature> tabularFigures = [FontFeature.tabularFigures()];

  /// Mercury Signature Night Spotlight Card gradient — guaranteed >= 11:1 text contrast
  /// in BOTH Light Mode and Dark Mode.
  static LinearGradient heroGradient(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF25243D), Color(0xFF191929)],
      );
    }
    return const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [mercuryNight, Color(0xFF26233E)],
    );
  }

  /// Theme-aware high-contrast `(backgroundColor, foregroundColor, borderColor)`
  /// for status pills and peer avatars in both Light and Dark modes.
  static (Color bg, Color fg, Color border) statusColors(String status, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return switch (status.toUpperCase()) {
      'PAID' =>
        isDark
            ? (const Color(0xFF12362B), const Color(0xFFA6F0D1), const Color(0xFF2A7A5E))
            : (successContainer, onSuccessContainer, success),
      'PARTIAL' =>
        isDark
            ? (const Color(0xFF3E2B11), const Color(0xFFFADCA8), const Color(0xFFA97524))
            : (warningContainer, onWarningContainer, warning),
      'NOT_OPTED_IN' =>
        isDark
            ? (const Color(0xFF282838), mercuryFog, mercuryHairlineDark)
            : (mercuryLavender, mercuryInkSecondary, mercuryHairlineLight),
      _ =>
        isDark
            ? (const Color(0xFF461C24), const Color(0xFFFFC5CC), const Color(0xFF9C404E))
            : (const Color(0xFFFCE4E7), const Color(0xFF7D1C28), const Color(0xFFD67A85)),
    };
  }

  static ThemeData get light {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: mercuryIndigo,
      onPrimary: Colors.white,
      primaryContainer: mercuryLavender,
      onPrimaryContainer: mercuryInk,
      secondary: mercuryInkSecondary,
      onSecondary: Colors.white,
      secondaryContainer: mercuryLavender,
      onSecondaryContainer: mercuryInk,
      tertiary: mercuryPeriwinkle,
      onTertiary: mercuryNight,
      tertiaryContainer: Color(0xFFE7EEFC),
      onTertiaryContainer: mercuryInk,
      error: Color(0xFFC03444),
      onError: Colors.white,
      errorContainer: Color(0xFFFCE4E7),
      onErrorContainer: Color(0xFF6B141F),
      surface: mercuryCanvas,
      onSurface: mercuryInk,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: mercurySurfaceTint,
      surfaceContainer: mercuryLavender,
      surfaceContainerHigh: Color(0xFFE4E3F6),
      surfaceContainerHighest: Color(0xFFD9D8EE),
      onSurfaceVariant: mercuryInkSecondary,
      outline: Color(0xFF9B9AB0),
      outlineVariant: mercuryHairlineLight,
      inverseSurface: mercuryNight,
      onInverseSurface: mercuryOnDark,
      inversePrimary: mercuryPeriwinkle,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: mercuryCanvas,
      dividerTheme: const DividerThemeData(color: mercuryHairlineLight, thickness: 1, space: 1),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: mercuryCanvas,
        foregroundColor: mercuryInk,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: mercuryHairlineLight),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        elevation: 0,
        height: 68,
        surfaceTintColor: Colors.transparent,
        indicatorColor: mercuryLavender,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: mercuryIndigo, size: 22);
          }
          return const IconThemeData(color: mercuryInkSecondary, size: 21);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: mercuryIndigo);
          }
          return const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: mercuryInkSecondary,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: mercurySurfaceTint,
        labelStyle: const TextStyle(color: mercuryInkSecondary, fontWeight: FontWeight.w500),
        hintStyle: TextStyle(color: mercuryInkSecondary.withValues(alpha: 0.65)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: mercuryHairlineLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: mercuryHairlineLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: mercuryIndigo, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 50),
          backgroundColor: mercuryIndigo,
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          backgroundColor: mercuryIndigo.withValues(alpha: 0.08),
          foregroundColor: mercuryInk,
          shape: const StadiumBorder(),
          side: BorderSide.none,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
          textStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
        ),
      ),
      chipTheme: const ChipThemeData(
        shape: StadiumBorder(),
        side: BorderSide(color: mercuryHairlineLight),
        backgroundColor: mercurySurfaceTint,
        disabledColor: mercuryLavender,
        selectedColor: mercuryIndigo,
        secondarySelectedColor: mercuryIndigo,
        checkmarkColor: Colors.white,
        iconTheme: IconThemeData(color: mercuryIndigo, size: 16),
        labelStyle: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: mercuryInk),
        secondaryLabelStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
    );
  }

  static ThemeData get dark {
    const darkField = Color(0xFF262636);

    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: mercuryIndigo,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFF2A2D4F),
      onPrimaryContainer: mercuryOnDark,
      secondary: mercuryPeriwinkle,
      onSecondary: mercuryNight,
      secondaryContainer: Color(0xFF2B2D44),
      onSecondaryContainer: mercuryOnDark,
      tertiary: mercuryPeriwinkle,
      onTertiary: mercuryNight,
      tertiaryContainer: Color(0xFF242B42),
      onTertiaryContainer: mercuryOnDark,
      error: Color(0xFFFFA8B2),
      onError: Color(0xFF56101B),
      errorContainer: Color(0xFF581D27),
      onErrorContainer: Color(0xFFFFD9DE),
      surface: mercuryNight,
      onSurface: mercuryOnDark,
      surfaceContainerLowest: Color(0xFF12121B),
      surfaceContainerLow: mercuryNightRaised,
      surfaceContainer: darkField,
      surfaceContainerHigh: Color(0xFF2F2F42),
      surfaceContainerHighest: Color(0xFF393950),
      onSurfaceVariant: mercuryFog,
      outline: mercurySlate,
      outlineVariant: mercuryHairlineDark,
      inverseSurface: mercuryOnDark,
      onInverseSurface: mercuryNight,
      inversePrimary: mercuryIndigo,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: mercuryNight,
      dividerTheme: const DividerThemeData(color: mercuryHairlineDark, thickness: 1, space: 1),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: mercuryNight,
        foregroundColor: mercuryOnDark,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: mercuryNightRaised,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: mercuryHairlineDark),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: mercuryNightRaised,
        elevation: 0,
        height: 68,
        surfaceTintColor: Colors.transparent,
        indicatorColor: mercuryPeriwinkle.withValues(alpha: 0.18),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: mercuryPeriwinkle, size: 22);
          }
          return const IconThemeData(color: mercuryFog, size: 21);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: mercuryPeriwinkle,
            );
          }
          return const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: mercuryFog);
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkField,
        labelStyle: const TextStyle(color: mercuryFog, fontWeight: FontWeight.w500),
        hintStyle: TextStyle(color: mercuryFog.withValues(alpha: 0.6)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: mercuryHairlineDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: mercuryHairlineDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: mercuryPeriwinkle, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 50),
          backgroundColor: mercuryIndigo,
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          backgroundColor: mercuryPeriwinkle.withValues(alpha: 0.16),
          foregroundColor: mercuryOnDark,
          shape: const StadiumBorder(),
          side: BorderSide.none,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
          textStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
        ),
      ),
      chipTheme: const ChipThemeData(
        shape: StadiumBorder(),
        side: BorderSide(color: mercuryHairlineDark),
        backgroundColor: darkField,
        selectedColor: mercuryIndigo,
        secondarySelectedColor: mercuryIndigo,
        checkmarkColor: Colors.white,
        iconTheme: IconThemeData(color: mercuryPeriwinkle, size: 16),
        labelStyle: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: mercuryOnDark),
        secondaryLabelStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
    );
  }
}
