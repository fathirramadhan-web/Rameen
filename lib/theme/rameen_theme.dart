import 'package:flutter/material.dart';

/// Ramen Warm Terracotta Design System
/// Inspired by handcrafted Japanese pottery, warm washi paper, and ramen broth tones.
class RameenColors {
  // Brand Vermilion / Terracotta
  static const Color primary = Color(0xFFD94826);
  static const Color primaryDark = Color(0xFFB33618);
  static const Color primaryLight = Color(0xFFFDECE7);
  static const Color primarySoft = Color(0xFFF59D86);

  // Warm Washi & Charcoal Surfaces (Light)
  static const Color bgLight = Color(0xFFFFFBF5);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceWarm = Color(0xFFF6EFE6);
  static const Color borderLight = Color(0xFFE7DDD0);
  static const Color inkDark = Color(0xFF1C1917);
  static const Color inkMuted = Color(0xFF6B625B);

  // Dark Obsidian Surfaces
  static const Color bgDark = Color(0xFF141210);
  static const Color surfaceDark = Color(0xFF201C19);
  static const Color surfaceDarkElevated = Color(0xFF2B2521);
  static const Color borderDark = Color(0xFF3A322C);
  static const Color inkLight = Color(0xFFFAF5EE);
  static const Color inkLightMuted = Color(0xFFA89E96);

  // Semantic Accents
  static const Color amber = Color(0xFFE89B2D);
  static const Color amberLight = Color(0xFFFEF4E2);
  static const Color jade = Color(0xFF267D52);
  static const Color jadeLight = Color(0xFFE5F4EC);
  static const Color crimson = Color(0xFFC7332A);
  static const Color crimsonLight = Color(0xFFFCE9E8);
  static const Color indigo = Color(0xFF38579A);
  static const Color skySunsetTop = Color(0xFFEB7D4B);
  static const Color skySunsetMid = Color(0xFFF6B57A);
  static const Color hillFar = Color(0xFFE8C8A8);
  static const Color hillNear = Color(0xFFF4DFC8);

  // Retro Arcade Cabinet Palette (Warm Amber CRT)
  static const Color arcadeBg = Color(0xFF1B1412);
  static const Color arcadePanel = Color(0xFF291D1A);
  static const Color arcadeAccent = Color(0xFFFFB84D);
  static const Color arcadeMint = Color(0xFF6CE5B1);
  static const Color arcadeCoral = Color(0xFFFF6B57);
}

class RameenTheme {
  static ThemeData light({double textScale = 1.0}) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: RameenColors.bgLight,
      colorScheme: const ColorScheme.light(
        primary: RameenColors.primary,
        onPrimary: Colors.white,
        primaryContainer: RameenColors.primaryLight,
        onPrimaryContainer: RameenColors.primaryDark,
        secondary: RameenColors.amber,
        onSecondary: RameenColors.inkDark,
        surface: RameenColors.surfaceLight,
        onSurface: RameenColors.inkDark,
        error: RameenColors.crimson,
        outline: RameenColors.borderLight,
      ),
      cardTheme: CardThemeData(
        color: RameenColors.surfaceLight,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: RameenColors.borderLight, width: 1.2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: RameenColors.primary,
          foregroundColor: Colors.white,
          iconColor: Colors.white,
          elevation: 0,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: RameenColors.inkDark,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(color: RameenColors.borderLight, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: RameenColors.bgLight,
        foregroundColor: RameenColors.inkDark,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dividerColor: RameenColors.borderLight,
    );
    return base;
  }

  static ThemeData dark({double textScale = 1.0}) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: RameenColors.bgDark,
      colorScheme: const ColorScheme.dark(
        primary: RameenColors.primary,
        onPrimary: Colors.white,
        primaryContainer: Color(0xFF471E13),
        onPrimaryContainer: RameenColors.primarySoft,
        secondary: RameenColors.amber,
        onSecondary: RameenColors.inkDark,
        surface: RameenColors.surfaceDark,
        onSurface: RameenColors.inkLight,
        error: Color(0xFFFF6B63),
        outline: RameenColors.borderDark,
      ),
      cardTheme: CardThemeData(
        color: RameenColors.surfaceDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: RameenColors.borderDark, width: 1.2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: RameenColors.primary,
          foregroundColor: Colors.white,
          iconColor: Colors.white,
          elevation: 0,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: RameenColors.inkLight,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(color: RameenColors.borderDark, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: RameenColors.bgDark,
        foregroundColor: RameenColors.inkLight,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dividerColor: RameenColors.borderDark,
    );
    return base;
  }
}
