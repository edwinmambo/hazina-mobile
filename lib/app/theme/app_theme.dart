import 'package:material_ui/material_ui.dart';

/// Exact Material 3 Design System translated from Stitch DESIGN.md:
/// Terracotta Clay (#882C0D), Warm Alabaster Cream (#FFF8F6), Deep Espresso (#241916),
/// and Cerulean Slate (#00516B) tertiary highlights.
abstract final class AppTheme {
  // Brand & Surface Tokens (Light)
  static const Color terracottaPrimary = Color(0xFF882C0D);
  static const Color terracottaContainer = Color(0xFFA84323);
  static const Color onTerracottaContainer = Color(0xFFFFD7CC);
  static const Color ceruleanTertiary = Color(0xFF00516B);
  static const Color ceruleanContainer = Color(0xFF006B8C);
  static const Color warmCreamSurface = Color(0xFFFFF8F6);
  static const Color surfaceLow = Color(0xFFFFF1ED);
  static const Color surfaceMid = Color(0xFFFEE9E4);
  static const Color surfaceHigh = Color(0xFFF9E4DE);
  static const Color surfaceHighest = Color(0xFFF3DED9);
  static const Color navIndicatorLight = Color(0xFFFBDCD3);
  static const Color espressoInk = Color(0xFF241916);
  static const Color espressoMuted = Color(0xFF57423C);
  static const Color outlineWarm = Color(0xFF8A726B);
  static const Color hairlineWarm = Color(0xFFDEC0B8);

  // Semantic Status Tokens (DESIGN.md)
  static const Color success = Color(0xFF1B6B52);
  static const Color successContainer = Color(0xFFD8F2E8);
  static const Color onSuccessContainer = Color(0xFF0B3B2C);
  static const Color warning = Color(0xFF9A5B00);
  static const Color warningContainer = Color(0xFFFFEED4);
  static const Color onWarningContainer = Color(0xFF4A2A00);

  static const List<FontFeature> tabularFigures = [FontFeature.tabularFigures()];

  static ThemeData get light {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: terracottaPrimary,
      onPrimary: Colors.white,
      primaryContainer: terracottaContainer,
      onPrimaryContainer: onTerracottaContainer,
      secondary: Color(0xFF865040),
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFFFB9A4),
      onSecondaryContainer: Color(0xFF7A4737),
      tertiary: ceruleanTertiary,
      onTertiary: Colors.white,
      tertiaryContainer: ceruleanContainer,
      onTertiaryContainer: Color(0xFFB9E6FF),
      error: Color(0xFFBA1A1A),
      onError: Colors.white,
      errorContainer: Color(0xFFFFDAD6),
      onErrorContainer: Color(0xFF93000A),
      surface: warmCreamSurface,
      onSurface: espressoInk,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: surfaceLow,
      surfaceContainer: surfaceMid,
      surfaceContainerHigh: surfaceHigh,
      surfaceContainerHighest: surfaceHighest,
      onSurfaceVariant: espressoMuted,
      outline: outlineWarm,
      outlineVariant: hairlineWarm,
      inverseSurface: Color(0xFF3A2E2A),
      onInverseSurface: Color(0xFFFFEDE8),
      inversePrimary: Color(0xFFFFB59F),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: warmCreamSurface,
      dividerTheme: const DividerThemeData(color: hairlineWarm, thickness: 1, space: 1),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: warmCreamSurface,
        foregroundColor: espressoInk,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: hairlineWarm),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surfaceLow,
        elevation: 0,
        height: 70,
        surfaceTintColor: Colors.transparent,
        indicatorColor: navIndicatorLight,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: terracottaPrimary, size: 23);
          }
          return const IconThemeData(color: espressoMuted, size: 22);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: terracottaPrimary,
            );
          }
          return const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: espressoMuted);
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceLow,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: hairlineWarm),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: hairlineWarm),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: terracottaPrimary, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: const StadiumBorder(),
          side: const BorderSide(color: hairlineWarm),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      chipTheme: const ChipThemeData(
        shape: StadiumBorder(),
        side: BorderSide(color: hairlineWarm),
        backgroundColor: surfaceLow,
        selectedColor: terracottaPrimary,
        labelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }

  static ThemeData get dark {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFFFFB59F),
      onPrimary: Color(0xFF5F1600),
      primaryContainer: Color(0xFFA84323),
      onPrimaryContainer: Color(0xFFFFD7CC),
      secondary: Color(0xFFFCB6A1),
      onSecondary: Color(0xFF4F2417),
      secondaryContainer: Color(0xFF6D3C2D),
      onSecondaryContainer: Color(0xFFECA894),
      tertiary: Color(0xFF84D0F5),
      onTertiary: Color(0xFF003547),
      tertiaryContainer: Color(0xFF006B8C),
      onTertiaryContainer: Color(0xFFB9E6FF),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      errorContainer: Color(0xFF93000A),
      onErrorContainer: Color(0xFFFFDAD6),
      surface: Color(0xFF1B110E),
      onSurface: Color(0xFFF3DED9),
      surfaceContainerLowest: Color(0xFF150C09),
      surfaceContainerLow: Color(0xFF241916),
      surfaceContainer: Color(0xFF281D1A),
      surfaceContainerHigh: Color(0xFF332724),
      surfaceContainerHighest: Color(0xFF3E322E),
      onSurfaceVariant: Color(0xFFDEC0B8),
      outline: Color(0xFFA58B84),
      outlineVariant: Color(0xFF57423C),
      inverseSurface: Color(0xFFF3DED9),
      onInverseSurface: Color(0xFF3A2E2A),
      inversePrimary: Color(0xFFA23E1F),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF1B110E),
      dividerTheme: const DividerThemeData(color: Color(0xFF57423C), thickness: 1, space: 1),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Color(0xFF1B110E),
        foregroundColor: Color(0xFFF3DED9),
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: const Color(0xFF241916),
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0xFF57423C)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF241916),
        elevation: 0,
        height: 70,
        surfaceTintColor: Colors.transparent,
        indicatorColor: const Color(0xFF57423C),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF281D1A),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF57423C)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF57423C)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFFFB59F), width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: const StadiumBorder(),
          side: const BorderSide(color: Color(0xFF57423C)),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
    );
  }
}
