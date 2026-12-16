import 'package:flutter/material.dart';

/// Design tokens matching the Joggie User Mobile App UI (Frames 01–07).
class JoggieColors {
  const JoggieColors._();

  static const Color lime = Color(0xFF8CE043);
  static const Color limePressed = Color(0xFF79CC32);
  static const Color limeSoft = Color(0xFFEDF9E2);
  static const Color limeMuted = Color(0xFFC8F0A0);

  static const Color dark = Color(0xFF181A1F);
  static const Color darkCard = Color(0xFF14161B);
  static const Color darkChip = Color(0xFF181A1F);

  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF4F5F7);
  static const Color surfaceAlt = Color(0xFFF8F9FA);
  static const Color border = Color(0xFFE5E7EB);

  static const Color textPrimary = Color(0xFF14161A);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textMuted = Color(0xFF9CA3AF);
  static const Color silhouette = Color(0xFFD1D5DB);
}

class JoggieTheme {
  const JoggieTheme._();

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: JoggieColors.background,
      colorScheme: const ColorScheme.light(
        primary: JoggieColors.lime,
        onPrimary: JoggieColors.textPrimary,
        secondary: JoggieColors.dark,
        onSecondary: Colors.white,
        surface: JoggieColors.background,
        onSurface: JoggieColors.textPrimary,
      ),
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: JoggieColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: JoggieColors.textPrimary),
      ),
      textTheme: base.textTheme.copyWith(
        headlineLarge: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.6,
          height: 1.08,
          color: JoggieColors.textPrimary,
        ),
        headlineMedium: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.4,
          height: 1.15,
          color: JoggieColors.textPrimary,
        ),
        titleMedium: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: JoggieColors.textPrimary,
        ),
        bodyMedium: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
          height: 1.45,
          color: JoggieColors.textSecondary,
        ),
        labelSmall: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.9,
          color: JoggieColors.textSecondary,
        ),
      ),
    );
  }
}
