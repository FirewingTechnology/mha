import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'design_tokens.dart';

/// Backwards-compatible alias exposing the unified NIVARA Design System.
class NivaraTheme {
  static const Color warmWhite = NivaraColors.background;
  static const Color cream = NivaraColors.secondarySoft;
  static const Color morningIvory = NivaraColors.background;
  static const Color softPeach = NivaraColors.accentSoft;
  static const Color morningBeige = NivaraColors.surfaceMuted;
  static const Color glassWhite = Color(0xCCFFFFFF);

  // Unified primary & accent aliases
  static const Color healingOrange = NivaraColors.primary;
  static const Color healingOrangeLight = NivaraColors.secondary;
  static const Color lightOrangeGlow = NivaraColors.primaryLight;
  static const Color goldenSunrise = NivaraColors.accentSoft;

  static const Color forestGreen = NivaraColors.success;
  static const Color softTeal = NivaraColors.primary;

  static const Color textDarkCharcoal = NivaraColors.textPrimary;
  static const Color textSecondary = NivaraColors.textSecondary;
  static const Color textLight = Colors.white;

  static const List<Color> sunriseGradients = [
    NivaraColors.background,
    NivaraColors.secondarySoft,
    NivaraColors.primaryLight,
  ];

  static ThemeData get lightTheme => AppTheme.lightTheme;

  static BoxDecoration get glassDecoration => BoxDecoration(
        color: NivaraColors.surface,
        borderRadius: BorderRadius.circular(NivaraRadii.xl),
        border: Border.all(color: NivaraColors.border, width: 1.2),
        boxShadow: NivaraShadows.card,
      );
}
