import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Brand Name
  static const String appName = 'Farm2Home';
  static const String appTaglineEn = 'From Fertile Soil Direct to Every Home';
  static const String appTaglineTa = 'விவசாயி முதல் இல்லம் வரை';

  // Light Palette (Farm2Home Design System)
  static const Color lightBg = Color(0xFFFFF8F3);
  static const Color lightSurfaceLow = Color(0xFFFCF2E8);
  static const Color lightSecondarySurface = Color(0xFFF6ECE2);
  static const Color lightSurfaceHigh = Color(0xFFF0E7DD);
  static const Color lightCardSurface = Color(0xFFFFFFFF);
  static const Color lightPrimary = Color(0xFF1B4D2E);
  static const Color lightPrimaryDark = Color(0xFF00361A);
  static const Color lightSecondary = Color(0xFF2E7D32);
  static const Color lightTertiary = Color(0xFFD97706);
  static const Color lightTextPrimary = Color(0xFF1F1B15);
  static const Color lightTextMuted = Color(0xFF717971);
  static const Color lightBorder = Color(0xFFE1D9CF);
  static const Color lightAiPurple = Color(0xFF3749A6);
  static const Color lightAiPurpleBg = Color(0xFFEEF2FF);

  // Dark Palette (Farm2Home Nocturnal Field Mode)
  static const Color darkBg = Color(0xFF121814);
  static const Color darkSecondarySurface = Color(0xFF1B241E);
  static const Color darkCardSurface = Color(0xFF243028);
  static const Color darkPrimaryGreen = Color(0xFF2E7D32);
  static const Color darkSecondaryGreen = Color(0xFF88D982);
  static const Color darkLightGreenAccent = Color(0xFFA3F69C);
  static const Color darkTextPrimary = Color(0xFFEDE6D8);
  static const Color darkTextMuted = Color(0xFFA6B0A8);
  static const Color darkBorder = Color(0xFF36453B);
  static const Color darkAiPurple = Color(0xFF9F86C0);
  static const Color darkAiPurpleBg = Color(0xFF201B30);

  // Status Colors
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFB91C1C);
  static const Color info = Color(0xFF1976D2);

  // Backward-compatible aliases
  static const Color primaryColor = lightPrimary;
  static const Color primaryGreen = lightPrimary;
  static const Color primaryLight = darkSecondaryGreen;
  static const Color textDark = lightTextPrimary;
  static const Color textMuted = lightTextMuted;
  static const Color successGreen = success;
  static const Color warningOrange = warning;
  static const Color accentAmber = lightTertiary;
  static const Color bgSurface = lightBg;
  static const Color cardSurface = lightCardSurface;

  // ─────────────────────────────────────────────
  // Multilingual font fallback list
  // Covers: Latin, Tamil, Devanagari, Malayalam,
  //         Telugu, Kannada
  // ─────────────────────────────────────────────
  static const List<String> _fontFallbacks = [
    'Noto Sans',
    'Noto Sans Tamil',
    'Noto Sans Devanagari',
    'Noto Sans Malayalam',
    'Noto Sans Telugu',
    'Noto Sans Kannada',
    'sans-serif',
  ];

  static TextTheme _buildTextTheme({required Color primaryColor, required Color mutedColor}) {
    // Base: Noto Sans — modern, readable, farmer-friendly weight
    final base = GoogleFonts.notoSans().copyWith(
      fontFamilyFallback: _fontFallbacks,
    );
    return TextTheme(
      displayLarge: base.copyWith(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: primaryColor,
        letterSpacing: -0.5,
        fontFamilyFallback: _fontFallbacks,
      ),
      displayMedium: base.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w600,
        color: primaryColor,
        fontFamilyFallback: _fontFallbacks,
      ),
      titleLarge: base.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: primaryColor,
        letterSpacing: 0.1,
        fontFamilyFallback: _fontFallbacks,
      ),
      titleMedium: base.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: primaryColor,
        fontFamilyFallback: _fontFallbacks,
      ),
      titleSmall: base.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: primaryColor,
        fontFamilyFallback: _fontFallbacks,
      ),
      bodyLarge: base.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: primaryColor,
        fontFamilyFallback: _fontFallbacks,
      ),
      bodyMedium: base.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: primaryColor,
        fontFamilyFallback: _fontFallbacks,
      ),
      bodySmall: base.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: mutedColor,
        fontFamilyFallback: _fontFallbacks,
      ),
      labelLarge: base.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: primaryColor,
        letterSpacing: 0.2,
        fontFamilyFallback: _fontFallbacks,
      ),
      labelMedium: base.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: mutedColor,
        fontFamilyFallback: _fontFallbacks,
      ),
      labelSmall: base.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: mutedColor,
        fontFamilyFallback: _fontFallbacks,
      ),
    );
  }

  // Light Theme
  static ThemeData get lightTheme {
    final textTheme = _buildTextTheme(
      primaryColor: lightTextPrimary,
      mutedColor: lightTextMuted,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBg,
      primaryColor: lightPrimary,
      textTheme: textTheme,
      colorScheme: const ColorScheme.light(
        primary: lightPrimary,
        onPrimary: Colors.white,
        secondary: lightSecondary,
        onSecondary: Colors.white,
        tertiary: lightTertiary,
        onTertiary: Colors.white,
        surface: lightCardSurface,
        onSurface: lightTextPrimary,
        error: error,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: lightPrimaryDark,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.notoSans(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: 0.3,
        ).copyWith(fontFamilyFallback: _fontFallbacks),
      ),
      cardTheme: CardThemeData(
        color: lightCardSurface,
        elevation: 1.5,
        shadowColor: const Color(0x1A1B4D2E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: lightBorder, width: 0.8),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: lightPrimary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          elevation: 1.5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.notoSans(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ).copyWith(fontFamilyFallback: _fontFallbacks),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: lightPrimary,
          side: const BorderSide(color: lightPrimary, width: 1.5),
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.notoSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ).copyWith(fontFamilyFallback: _fontFallbacks),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightCardSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: lightPrimary, width: 2),
        ),
        labelStyle: const TextStyle(color: lightTextMuted, fontSize: 14),
        hintStyle: const TextStyle(color: lightTextMuted, fontSize: 14),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: lightSecondarySurface,
        disabledColor: Colors.grey.shade300,
        selectedColor: lightPrimary,
        secondarySelectedColor: lightPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: lightBorder, width: 0.8),
        ),
        labelStyle: const TextStyle(color: lightTextPrimary, fontSize: 13),
        secondaryLabelStyle: const TextStyle(color: Colors.white, fontSize: 13),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: lightCardSurface,
        selectedItemColor: lightPrimary,
        unselectedItemColor: lightTextMuted,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        unselectedLabelStyle: TextStyle(fontSize: 11),
      ),
      dividerColor: lightBorder,
    );
  }

  // Dark Theme
  static ThemeData get darkTheme {
    final textTheme = _buildTextTheme(
      primaryColor: darkTextPrimary,
      mutedColor: darkTextMuted,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBg,
      primaryColor: darkPrimaryGreen,
      textTheme: textTheme,
      colorScheme: const ColorScheme.dark(
        primary: darkPrimaryGreen,
        onPrimary: darkTextPrimary,
        secondary: darkSecondaryGreen,
        onSecondary: Colors.black,
        tertiary: lightTertiary,
        surface: darkCardSurface,
        onSurface: darkTextPrimary,
        error: Color(0xFFEF5350),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: darkSecondarySurface,
        foregroundColor: darkTextPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.notoSans(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: darkTextPrimary,
          letterSpacing: 0.3,
        ).copyWith(fontFamilyFallback: _fontFallbacks),
      ),
      cardTheme: CardThemeData(
        color: darkCardSurface,
        elevation: 2,
        shadowColor: Colors.black54,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: darkBorder, width: 0.8),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: darkPrimaryGreen,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.notoSans(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ).copyWith(fontFamilyFallback: _fontFallbacks),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: darkLightGreenAccent,
          side: const BorderSide(color: darkPrimaryGreen, width: 1.5),
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.notoSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ).copyWith(fontFamilyFallback: _fontFallbacks),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSecondarySurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: darkSecondaryGreen, width: 2),
        ),
        labelStyle: const TextStyle(color: darkTextMuted, fontSize: 14),
        hintStyle: const TextStyle(color: darkTextMuted, fontSize: 14),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: darkSecondarySurface,
        selectedColor: darkPrimaryGreen,
        secondarySelectedColor: darkPrimaryGreen,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: darkBorder, width: 0.8),
        ),
        labelStyle: const TextStyle(color: darkTextPrimary, fontSize: 13),
        secondaryLabelStyle: const TextStyle(color: Colors.white, fontSize: 13),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: darkSecondarySurface,
        selectedItemColor: darkLightGreenAccent,
        unselectedItemColor: darkTextMuted,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        unselectedLabelStyle: TextStyle(fontSize: 11),
      ),
      dividerColor: darkBorder,
    );
  }
}
