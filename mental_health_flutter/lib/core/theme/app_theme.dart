import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'design_tokens.dart';

class AppTheme {
  static const Color primaryColor = NivaraColors.primary;
  static const Color secondaryColor = NivaraColors.secondary;
  static const Color accentColor = NivaraColors.accent;
  static const Color backgroundLight = NivaraColors.background;
  static const Color textPrimary = NivaraColors.textPrimary;
  static const Color textSecondary = NivaraColors.textSecondary;
  static const Color errorColor = NivaraColors.error;
  static const Color successColor = NivaraColors.success;
  static const Color backgroundDark = NivaraColors.darkBackground;

  static List<BoxShadow> get cardShadow => NivaraShadows.card;

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: NivaraColors.primary,
        primary: NivaraColors.primary,
        secondary: NivaraColors.secondary,
        surface: NivaraColors.surface,
        error: NivaraColors.error,
      ),
      scaffoldBackgroundColor: NivaraColors.background,
      appBarTheme: AppBarTheme(
        backgroundColor: NivaraColors.background,
        foregroundColor: NivaraColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: NivaraTypography.h2(),
      ),
      textTheme: GoogleFonts.dmSansTextTheme().copyWith(
        displayLarge: GoogleFonts.manrope(fontSize: 30, fontWeight: FontWeight.w800, color: NivaraColors.textPrimary),
        displayMedium: GoogleFonts.manrope(fontSize: 24, fontWeight: FontWeight.w700, color: NivaraColors.textPrimary),
        titleLarge: GoogleFonts.manrope(fontSize: 20, fontWeight: FontWeight.w700, color: NivaraColors.textPrimary),
        titleMedium: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w700, color: NivaraColors.textPrimary),
        bodyLarge: NivaraTypography.body(),
        bodyMedium: NivaraTypography.bodySmall(),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: NivaraColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(NivaraRadii.md)),
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 24),
          textStyle: GoogleFonts.manrope(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: NivaraColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(NivaraRadii.md),
          borderSide: const BorderSide(color: NivaraColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(NivaraRadii.md),
          borderSide: const BorderSide(color: NivaraColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(NivaraRadii.md),
          borderSide: const BorderSide(color: NivaraColors.primary, width: 1.8),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      ),
      cardTheme: CardThemeData(
        color: NivaraColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NivaraRadii.lg),
          side: const BorderSide(color: NivaraColors.border),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        brightness: Brightness.dark,
        seedColor: NivaraColors.primary,
        primary: NivaraColors.secondary,
        secondary: NivaraColors.accent,
        surface: NivaraColors.darkSurface,
      ),
      scaffoldBackgroundColor: NivaraColors.darkBackground,
      textTheme: GoogleFonts.dmSansTextTheme(ThemeData.dark().textTheme),
    );
  }
}
