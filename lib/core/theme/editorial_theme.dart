import 'package:flutter/material.dart';

class EditorialColors {
  EditorialColors._();

  static const Color canvas = Color(0xFFF7F6F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFEFEDE6);
  static const Color surfaceElevated = Color(0xFFFCFBF8);

  static const Color inkPrimary = Color(0xFF141413);
  static const Color inkSecondary = Color(0xFF53524E);
  static const Color inkMuted = Color(0xFF83817B);

  static const Color border = Color(0xFFE4E1D8);
  static const Color borderStrong = Color(0xFFCECABE);

  // Authoritative editorial accent (deep slate-cobalt, never neon or purple)
  static const Color accent = Color(0xFF163A4B);
  static const Color accentSoft = Color(0xFFE9F0F3);
  static const Color statusLive = Color(0xFF1E6F4E);
  static const Color statusLiveBg = Color(0xFFE7F3EE);
  static const Color gold = Color(0xFF9A6F1E);
  static const Color goldBg = Color(0xFFF7F1E3);
}

class EditorialLayout {
  EditorialLayout._();

  static const double maxWidth = 1180.0;
  static const double desktopBreakpoint = 1024.0;
  static const double tabletBreakpoint = 720.0;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktopBreakpoint;

  static bool isTablet(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= tabletBreakpoint && w < desktopBreakpoint;
  }

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < tabletBreakpoint;

  static double horizontalPadding(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= desktopBreakpoint) return 40;
    if (w >= tabletBreakpoint) return 28;
    return 20;
  }
}

class EditorialTheme {
  EditorialTheme._();

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: EditorialColors.canvas,
      colorScheme: const ColorScheme.light(
        primary: EditorialColors.accent,
        onPrimary: Colors.white,
        secondary: EditorialColors.inkPrimary,
        onSecondary: Colors.white,
        surface: EditorialColors.surface,
        onSurface: EditorialColors.inkPrimary,
        outline: EditorialColors.border,
      ),
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: 'Inter',
        bodyColor: EditorialColors.inkSecondary,
        displayColor: EditorialColors.inkPrimary,
      ),
      dividerColor: EditorialColors.border,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: EditorialColors.accent,
        selectionColor: EditorialColors.accent.withValues(alpha: 0.16),
        selectionHandleColor: EditorialColors.accent,
      ),
    );
  }

  static TextStyle display({
    required double size,
    FontWeight weight = FontWeight.w700,
    Color color = EditorialColors.inkPrimary,
    double height = 1.04,
    double letterSpacing = -0.035,
  }) {
    return TextStyle(
      fontFamily: 'Plus Jakarta Sans',
      fontFamilyFallback: const ['Inter', 'sans-serif'],
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: size * letterSpacing,
    );
  }

  static TextStyle heading({
    required double size,
    FontWeight weight = FontWeight.w600,
    Color color = EditorialColors.inkPrimary,
    double height = 1.2,
    double letterSpacing = -0.025,
  }) {
    return TextStyle(
      fontFamily: 'Plus Jakarta Sans',
      fontFamilyFallback: const ['Inter', 'sans-serif'],
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: size * letterSpacing,
    );
  }

  static TextStyle body({
    double size = 15,
    FontWeight weight = FontWeight.w400,
    Color color = EditorialColors.inkSecondary,
    double height = 1.62,
  }) {
    return TextStyle(
      fontFamily: 'Inter',
      fontFamilyFallback: const ['system-ui', 'sans-serif'],
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }

  static TextStyle mono({
    double size = 11.5,
    FontWeight weight = FontWeight.w500,
    Color color = EditorialColors.inkMuted,
    double letterSpacing = 0.08,
    double height = 1.35,
  }) {
    return TextStyle(
      fontFamily: 'JetBrains Mono',
      fontFamilyFallback: const ['monospace'],
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: size * letterSpacing,
      height: height,
    );
  }
}
