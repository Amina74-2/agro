import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // =========================================================
  // Palette DARK
  // =========================================================

  static const Color backgroundPrimary   = Color(0xFF0E1A0F);
  static const Color backgroundSecondary = Color(0xFF162018);
  static const Color backgroundTertiary  = Color(0xFF1E2B1F);
  static const Color accentGreen         = Color(0xFFB5FF3E);
  static const Color accentGreenLight    = Color(0xFFC8FF6A);
  static const Color textPrimary         = Color(0xFFFFFFFF);
  static const Color textSecondary       = Color(0xFF8A9E8B);
  static const Color textTertiary        = Color(0xFF4E5F4F);

  // =========================================================
  // Palette LIGHT (blanc chaud / beige)
  // =========================================================

  static const Color lightBackgroundPrimary   = Color(0xFFF5F0E8);
  static const Color lightBackgroundSecondary = Color(0xFFEBE5D8);
  static const Color lightBackgroundTertiary  = Color(0xFFDDD7CA);
  static const Color lightAccentGreen         = Color(0xFF2E7D32);
  static const Color lightAccentGreenLight    = Color(0xFF388E3C);
  static const Color lightTextPrimary         = Color(0xFF1A2B1B);
  static const Color lightTextSecondary       = Color(0xFF4E6B50);
  static const Color lightTextTertiary        = Color(0xFF8A9E8B);

  // =========================================================
  // Couleurs communes
  // =========================================================

  static const Color error   = Color(0xFFFF5252);
  static const Color success = Color(0xFF69F0AE);
  static const Color warning = Color(0xFFFFD740);

  // =========================================================
  // Thème SOMBRE
  // =========================================================

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: backgroundPrimary,
      colorScheme: const ColorScheme.dark(
        primary: accentGreen,
        onPrimary: backgroundPrimary,
        secondary: accentGreenLight,
        onSecondary: backgroundPrimary,
        surface: backgroundSecondary,
        onSurface: textPrimary,
        error: error,
        onError: textPrimary,
      ),
      textTheme: _buildTextTheme(
        display: textPrimary,
        body: textSecondary,
        label: backgroundPrimary,
        labelMuted: textTertiary,
      ),
      elevatedButtonTheme: _elevatedButton(accentGreen, backgroundPrimary),
      outlinedButtonTheme: _outlinedButton(textPrimary, backgroundTertiary),
      inputDecorationTheme: _inputDecoration(
        fill: backgroundTertiary,
        enabled: textTertiary,
        focused: accentGreen,
        label: textSecondary,
        hint: textTertiary,
      ),
      appBarTheme: _appBar(textPrimary),
      bottomNavigationBarTheme: _bottomNav(backgroundSecondary, accentGreen, textTertiary),
      snackBarTheme: _snackBar(backgroundTertiary, textPrimary),
    );
  }

  // =========================================================
  // Thème CLAIR
  // =========================================================

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBackgroundPrimary,
      colorScheme: const ColorScheme.light(
        primary: lightAccentGreen,
        onPrimary: Colors.white,
        secondary: lightAccentGreenLight,
        onSecondary: Colors.white,
        surface: lightBackgroundSecondary,
        onSurface: lightTextPrimary,
        error: error,
        onError: Colors.white,
      ),
      textTheme: _buildTextTheme(
        display: lightTextPrimary,
        body: lightTextSecondary,
        label: Colors.white,
        labelMuted: lightTextTertiary,
      ),
      elevatedButtonTheme: _elevatedButton(lightAccentGreen, Colors.white),
      outlinedButtonTheme: _outlinedButton(lightTextPrimary, lightBackgroundTertiary),
      inputDecorationTheme: _inputDecoration(
        fill: lightBackgroundTertiary,
        enabled: lightTextTertiary,
        focused: lightAccentGreen,
        label: lightTextSecondary,
        hint: lightTextTertiary,
      ),
      appBarTheme: _appBar(lightTextPrimary),
      bottomNavigationBarTheme: _bottomNav(
          lightBackgroundSecondary, lightAccentGreen, lightTextTertiary),
      snackBarTheme: _snackBar(lightBackgroundTertiary, lightTextPrimary),
    );
  }

  // =========================================================
  // Builders partagés
  // =========================================================

  static TextTheme _buildTextTheme({
    required Color display,
    required Color body,
    required Color label,
    required Color labelMuted,
  }) {
    return TextTheme(
      displayLarge: GoogleFonts.playfairDisplay(
          fontSize: 40, fontWeight: FontWeight.w800, color: display, height: 1.1),
      displayMedium: GoogleFonts.playfairDisplay(
          fontSize: 32, fontWeight: FontWeight.w700, color: display, height: 1.2),
      headlineLarge: GoogleFonts.playfairDisplay(
          fontSize: 28, fontWeight: FontWeight.w700, color: display),
      headlineMedium: GoogleFonts.dmSans(
          fontSize: 22, fontWeight: FontWeight.w600, color: display),
      bodyLarge: GoogleFonts.dmSans(
          fontSize: 16, fontWeight: FontWeight.w400, color: body, height: 1.6),
      bodyMedium: GoogleFonts.dmSans(
          fontSize: 14, fontWeight: FontWeight.w400, color: body, height: 1.5),
      bodySmall: GoogleFonts.dmSans(
          fontSize: 12, fontWeight: FontWeight.w400, color: labelMuted),
      labelLarge: GoogleFonts.dmSans(
          fontSize: 16, fontWeight: FontWeight.w600, color: label, letterSpacing: 0.3),
      labelMedium: GoogleFonts.dmSans(
          fontSize: 12, fontWeight: FontWeight.w500, color: labelMuted, letterSpacing: 1.2),
    );
  }

  static ElevatedButtonThemeData _elevatedButton(Color bg, Color fg) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
        textStyle: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w600),
        elevation: 0,
      ),
    );
  }

  static OutlinedButtonThemeData _outlinedButton(Color fg, Color border) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: fg,
        minimumSize: const Size(double.infinity, 56),
        side: BorderSide(color: border, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
        textStyle: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w500),
      ),
    );
  }

  static InputDecorationTheme _inputDecoration({
    required Color fill,
    required Color enabled,
    required Color focused,
    required Color label,
    required Color hint,
  }) {
    return InputDecorationTheme(
      filled: true,
      fillColor: fill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: fill)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: enabled.withValues(alpha: 0.3))),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: focused, width: 1.5)),
      errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: error, width: 1.5)),
      focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: error, width: 1.5)),
      labelStyle: GoogleFonts.dmSans(color: label, fontSize: 14),
      hintStyle: GoogleFonts.dmSans(color: hint, fontSize: 14),
      prefixIconColor: label,
      suffixIconColor: label,
      errorStyle: GoogleFonts.dmSans(color: error, fontSize: 12),
    );
  }

  static AppBarTheme _appBar(Color iconAndTitle) {
    return AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: IconThemeData(color: iconAndTitle),
      titleTextStyle: GoogleFonts.dmSans(
          color: iconAndTitle, fontSize: 18, fontWeight: FontWeight.w600),
    );
  }

  static BottomNavigationBarThemeData _bottomNav(
      Color bg, Color selected, Color unselected) {
    return BottomNavigationBarThemeData(
      backgroundColor: bg,
      selectedItemColor: selected,
      unselectedItemColor: unselected,
      selectedLabelStyle:
          GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w500),
      unselectedLabelStyle: GoogleFonts.dmSans(fontSize: 11),
      type: BottomNavigationBarType.fixed,
    );
  }

  static SnackBarThemeData _snackBar(Color bg, Color text) {
    return SnackBarThemeData(
      backgroundColor: bg,
      contentTextStyle: GoogleFonts.dmSans(color: text),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      behavior: SnackBarBehavior.floating,
    );
  }
}

// =========================================================
// Extension BuildContext — résolution des couleurs à la volée
// =========================================================

extension ThemeColors on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get bgPrimary =>
      isDark ? AppTheme.backgroundPrimary : AppTheme.lightBackgroundPrimary;

  Color get bgSecondary =>
      isDark ? AppTheme.backgroundSecondary : AppTheme.lightBackgroundSecondary;

  Color get bgTertiary =>
      isDark ? AppTheme.backgroundTertiary : AppTheme.lightBackgroundTertiary;

  Color get accent =>
      isDark ? AppTheme.accentGreen : AppTheme.lightAccentGreen;

  Color get accentLight =>
      isDark ? AppTheme.accentGreenLight : AppTheme.lightAccentGreenLight;

  Color get textPrimary =>
      isDark ? AppTheme.textPrimary : AppTheme.lightTextPrimary;

  Color get textSecondary =>
      isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary;

  Color get textTertiary =>
      isDark ? AppTheme.textTertiary : AppTheme.lightTextTertiary;
}
