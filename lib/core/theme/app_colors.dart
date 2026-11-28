import 'package:flutter/material.dart';

enum AppThemeType {
  dark,
  light,
  emerald, // Nubank / Modern Emerald
  purple,  // Revolut / Neon Royal Purple
}

class ThemeColors {
  final Color primary;
  final Color primaryLight;
  final Color primaryDark;
  final Color secondary;
  final Color background;
  final Color surface;
  final Color card;
  final Color cardElevation;
  final LinearGradient gradient;
  final LinearGradient cardGradient;

  const ThemeColors({
    required this.primary,
    required this.primaryLight,
    required this.primaryDark,
    required this.secondary,
    required this.background,
    required this.surface,
    required this.card,
    required this.cardElevation,
    required this.gradient,
    required this.cardGradient,
  });
}

class AppColors {
  // Global semantic feedback
  static const Color success = Color(0xFF10B981); // Emerald
  static const Color warning = Color(0xFFF59E0B); // Amber
  static const Color error = Color(0xFFEF4444); // Crimson
  static const Color info = Color(0xFF3B82F6);

  // Paleta Dark (Royal Dark)
  static const ThemeColors darkPalette = ThemeColors(
    primary: Color(0xFF2563EB),
    primaryLight: Color(0xFF60A5FA),
    primaryDark: Color(0xFF1D4ED8),
    secondary: Color(0xFF06B6D4),
    background: Color(0xFF0A0E1A),
    surface: Color(0xFF131A2A),
    card: Color(0xFF1E293B),
    cardElevation: Color(0xFF243248),
    gradient: LinearGradient(
      colors: [Color(0xFF2563EB), Color(0xFF06B6D4)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    cardGradient: LinearGradient(
      colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  // Paleta Light (Clean Minimal)
  static const ThemeColors lightPalette = ThemeColors(
    primary: Color(0xFF2563EB),
    primaryLight: Color(0xFF60A5FA),
    primaryDark: Color(0xFF1D4ED8),
    secondary: Color(0xFF06B6D4),
    background: Color(0xFFF8FAFC),
    surface: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    cardElevation: Color(0xFFF1F5F9),
    gradient: LinearGradient(
      colors: [Color(0xFF2563EB), Color(0xFF06B6D4)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    cardGradient: LinearGradient(
      colors: [Colors.white, Color(0xFFF8FAFC)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  // Paleta Emerald (Green Wealth)
  static const ThemeColors emeraldPalette = ThemeColors(
    primary: Color(0xFF10B981),
    primaryLight: Color(0xFF34D399),
    primaryDark: Color(0xFF059669),
    secondary: Color(0xFF06B6D4),
    background: Color(0xFF061A14),
    surface: Color(0xFF0A291F),
    card: Color(0xFF11382B),
    cardElevation: Color(0xFF184A3A),
    gradient: LinearGradient(
      colors: [Color(0xFF10B981), Color(0xFF059669)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    cardGradient: LinearGradient(
      colors: [Color(0xFF11382B), Color(0xFF0A291F)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  // Paleta Purple (Royal Neon)
  static const ThemeColors purplePalette = ThemeColors(
    primary: Color(0xFF8B5CF6),
    primaryLight: Color(0xFFA78BFA),
    primaryDark: Color(0xFF6D28D9),
    secondary: Color(0xFFEC4899),
    background: Color(0xFF0F081D),
    surface: Color(0xFF1A0F30),
    card: Color(0xFF261645),
    cardElevation: Color(0xFF35205F),
    gradient: LinearGradient(
      colors: [Color(0xFF8B5CF6), Color(0xFF6366F1)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    cardGradient: LinearGradient(
      colors: [Color(0xFF261645), Color(0xFF1A0F30)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  static ThemeColors of(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;

    if (!isDark) {
      return lightPalette;
    }
    if (primaryColor == emeraldPalette.primary) {
      return emeraldPalette;
    }
    if (primaryColor == purplePalette.primary) {
      return purplePalette;
    }
    return darkPalette;
  }

  // Dynamic getters from current active context helper
  static Color darkBackgroundOf(BuildContext context) => of(context).background;
  static Color darkSurfaceOf(BuildContext context) => of(context).surface;
  static Color darkCardOf(BuildContext context) => of(context).card;
  static Color darkCardElevationOf(BuildContext context) => of(context).cardElevation;
  static Color primaryOf(BuildContext context) => of(context).primary;

  // Static constants (fallback & constants)
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryLight = Color(0xFF60A5FA);
  static const Color secondary = Color(0xFF06B6D4);
  static const Color secondaryLight = Color(0xFF67E8F9);

  static const Color darkBackground = Color(0xFF0A0E1A);
  static const Color darkSurface = Color(0xFF131A2A);
  static const Color darkCard = Color(0xFF1E293B);
  static const Color darkCardElevation = Color(0xFF243248);

  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFF1F5F9);

  static const Color emeraldPrimary = Color(0xFF10B981);
  static const Color purplePrimary = Color(0xFF8B5CF6);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF2563EB), Color(0xFF06B6D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
