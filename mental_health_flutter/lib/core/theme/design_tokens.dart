import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Unified NIVARA color palette — Deep Calming Teal, Warm Ivory, Restrained Coral.
class NivaraColors {
  NivaraColors._();

  // Brand & Primary
  static const Color primary = Color(0xFF176B67);
  static const Color primaryDark = Color(0xFF104F4C);
  static const Color primaryLight = Color(0xFFE0F2F0);
  static const Color secondary = Color(0xFF2A9D8F);
  static const Color secondarySoft = Color(0xFFDDF3EF);

  // Accent (important CTAs, warm human touch)
  static const Color accent = Color(0xFFF27C68);
  static const Color accentDark = Color(0xFFD9614E);
  static const Color accentSoft = Color(0xFFFDECE9);

  // Neutrals & Surfaces
  static const Color background = Color(0xFFF7F9F7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF1F5F3);
  static const Color border = Color(0xFFE2EAE7);
  static const Color divider = Color(0xFFEDF2F0);

  // Text
  static const Color textPrimary = Color(0xFF1E2B33);
  static const Color textSecondary = Color(0xFF62737D);
  static const Color textMuted = Color(0xFF8C9BA5);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Semantic
  static const Color success = Color(0xFF2E8B57);
  static const Color successSoft = Color(0xFFE6F4EC);
  static const Color warning = Color(0xFFD9822B);
  static const Color warningSoft = Color(0xFFFDF3E7);
  static const Color error = Color(0xFFD64550);
  static const Color errorSoft = Color(0xFFFDECEE);
  static const Color info = Color(0xFF2B6CB0);
  static const Color infoSoft = Color(0xFFEBF4FF);

  // Dark Theme
  static const Color darkBackground = Color(0xFF101919);
  static const Color darkSurface = Color(0xFF182424);
  static const Color darkBorder = Color(0xFF263636);
}

/// Spacing scale (4pt grid).
class NivaraSpacing {
  NivaraSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
}

/// Border radii scale.
class NivaraRadii {
  NivaraRadii._();

  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 24;
  static const double pill = 999;
}

/// Subtle, restrained elevation shadows.
class NivaraShadows {
  NivaraShadows._();

  static List<BoxShadow> get card => [
        BoxShadow(
          color: const Color(0xFF104F4C).withValues(alpha: 0.05),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get elevated => [
        BoxShadow(
          color: const Color(0xFF104F4C).withValues(alpha: 0.10),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ];
}

/// Unified Typography: Manrope for headings + DM Sans for body & controls.
class NivaraTypography {
  NivaraTypography._();

  static TextStyle display(BuildContext context, {Color? color}) =>
      GoogleFonts.manrope(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        height: 1.2,
        color: color ?? NivaraColors.textPrimary,
      );

  static TextStyle h1({Color? color}) => GoogleFonts.manrope(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        height: 1.25,
        color: color ?? NivaraColors.textPrimary,
      );

  static TextStyle h2({Color? color}) => GoogleFonts.manrope(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        height: 1.3,
        color: color ?? NivaraColors.textPrimary,
      );

  static TextStyle h3({Color? color}) => GoogleFonts.manrope(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: color ?? NivaraColors.textPrimary,
      );

  static TextStyle body({Color? color, FontWeight? weight}) =>
      GoogleFonts.dmSans(
        fontSize: 15,
        fontWeight: weight ?? FontWeight.w400,
        height: 1.45,
        color: color ?? NivaraColors.textPrimary,
      );

  static TextStyle bodySmall({Color? color, FontWeight? weight}) =>
      GoogleFonts.dmSans(
        fontSize: 13,
        fontWeight: weight ?? FontWeight.w400,
        height: 1.4,
        color: color ?? NivaraColors.textSecondary,
      );

  static TextStyle label({Color? color}) => GoogleFonts.dmSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: color ?? NivaraColors.textPrimary,
      );

  static TextStyle caption({Color? color}) => GoogleFonts.dmSans(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: color ?? NivaraColors.textSecondary,
      );
}
