// lib/utils/app_theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ── Brand Palette: Soft Purple + Light Pink ────────────────────
class AppColors {
  // Primary purple – soft, not too dark
  static const primary      = Color(0xFF7C3AED); // Violet 600
  static const primaryDark  = Color(0xFF5B21B6); // Violet 700
  static const primaryLight = Color(0xFFEDE9FE); // Violet 100
  static const primaryMid   = Color(0xFF8B5CF6); // Violet 500 (lighter)

  // Pink – subtle accent ONLY (never for text)
  static const pinkAccent   = Color(0xFFF472B6); // Pink 400 (light)
  static const pinkLight    = Color(0xFFFCE7F3); // Pink 100

  // Backgrounds
  static const bg           = Color(0xFFFAF8FF); // Near-white with lavender tint
  static const bgSecondary  = Color(0xFFF3F0FF); // Soft lavender tint

  // Cards
  static const card         = Color(0xFFFFFFFF);

  // Text – ALWAYS dark on light backgrounds
  static const textPrimary  = Color(0xFF1F1535); // Very dark purple-black
  static const textSub      = Color(0xFF6B7280); // Gray 500
  static const textHint     = Color(0xFFB8B0D0); // Muted lavender-gray

  // UI
  static const divider      = Color(0xFFE8E3F5); // Soft purple-tinted divider
  static const success      = Color(0xFF059669); // Emerald 600
  static const error        = Color(0xFFDC2626); // Red 600
  static const warning      = Color(0xFFD97706); // Amber 600
  static const gold         = Color(0xFFF59E0B); // Amber 500

  // ── Gradients: VERY minimal, only slight purple→pink ─────────
  // Used ONLY in AppBar / header containers / primary buttons
  static const gradHeader = LinearGradient(
    colors: [Color(0xFF7C3AED), Color(0xFF9D5CF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Slightly warmer version for banners/buttons
  static const gradPrimary = LinearGradient(
    colors: [Color(0xFF7C3AED), Color(0xFFAB6FF7)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Very subtle gradient for select banners (homepage)
  static const gradBannerWarm = LinearGradient(
    colors: [Color(0xFF7C3AED), Color(0xFFC084FC)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppTheme {
  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.pinkAccent,
      surface: AppColors.bg,
    ),
    scaffoldBackgroundColor: AppColors.bg,
    textTheme: GoogleFonts.poppinsTextTheme().apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.poppins(
        fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
      iconTheme: const IconThemeData(color: Colors.white),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary, width: 1.5),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.divider)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.divider)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 2)),
      errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error)),
      focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error, width: 2)),
      hintStyle: GoogleFonts.poppins(fontSize: 14, color: AppColors.textHint),
      labelStyle: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSub),
    ),
    cardTheme: CardThemeData(
      color: AppColors.card,
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.divider)),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textHint,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
    ),
  );
}

// ── Reusable Text Styles ─────────────────────────────────────
class AppText {
  static TextStyle heading(double size, {Color color = AppColors.textPrimary}) =>
      GoogleFonts.poppins(fontSize: size, fontWeight: FontWeight.w800, color: color);

  static TextStyle semi(double size, {Color color = AppColors.textPrimary}) =>
      GoogleFonts.poppins(fontSize: size, fontWeight: FontWeight.w600, color: color);

  static TextStyle body(double size, {Color color = AppColors.textSub}) =>
      GoogleFonts.poppins(fontSize: size, fontWeight: FontWeight.w400, color: color);

  static TextStyle label(double size, {Color color = AppColors.textSub}) =>
      GoogleFonts.poppins(fontSize: size, fontWeight: FontWeight.w500, color: color);
}
