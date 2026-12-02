import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NivaraTheme {
  // --- CORE COLOR PALETTE ---
  // Backgrounds & Whites
  static const Color warmWhite = Color(0xFFFAF9F6);
  static const Color cream = Color(0xFFFFFDD0);
  static const Color morningIvory = Color(0xFFFFFFF0);
  static const Color softPeach = Color(0xFFFFE5B4);
  static const Color morningBeige = Color(0xFFF5F5DC);
  static const Color glassWhite = Color(0x33FFFFFF);

  // Accents & Healing Colors
  static const Color healingOrange = Color(0xFFFF8C32);
  static const Color healingOrangeLight = Color(0xFFFFA53A);
  static const Color lightOrangeGlow = Color(0xFFFFDAB9);
  static const Color goldenSunrise = Color(0xFFFFCC99);

  // Nature Accents
  static const Color forestGreen = Color(0xFF2E8B57);
  static const Color softTeal = Color(0xFF5F9EA0);

  // Text Colors
  static const Color textDarkCharcoal = Color(0xFF243447);
  static const Color textSecondary = Color(0xFF546E7A);
  static const Color textLight = Color(0xFFFFFFFF);

  // Gradients
  static const List<Color> sunriseGradients = [
    warmWhite,
    cream,
    softPeach,
    lightOrangeGlow,
    goldenSunrise,
  ];

  // --- TYPOGRAPHY ---
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: healingOrange,
        primary: healingOrange,
        secondary: softTeal,
        surface: warmWhite,
      ),
      scaffoldBackgroundColor: Colors.transparent, // Background will be handled globally
      textTheme: GoogleFonts.outfitTextTheme().copyWith(
        displayLarge: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold, color: textDarkCharcoal),
        displayMedium: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.w600, color: textDarkCharcoal),
        titleLarge: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w600, color: textDarkCharcoal),
        titleMedium: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600, color: textDarkCharcoal),
        bodyLarge: GoogleFonts.outfit(fontSize: 16, color: textDarkCharcoal),
        bodyMedium: GoogleFonts.outfit(fontSize: 14, color: textSecondary),
        labelLarge: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: healingOrange,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          elevation: 0,
          textStyle: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withOpacity(0.4),
        hintStyle: GoogleFonts.outfit(color: textSecondary.withOpacity(0.7)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: healingOrange, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      ),
    );
  }

  // --- GLASSMORPHISM HELPERS ---
  static BoxDecoration get glassDecoration => BoxDecoration(
    color: Colors.white.withOpacity(0.92),
    borderRadius: BorderRadius.circular(24),
    border: Border.all(color: Colors.white, width: 2),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.12),
        blurRadius: 25,
        spreadRadius: 0,
        offset: const Offset(0, 10),
      ),
    ],
  );
}
