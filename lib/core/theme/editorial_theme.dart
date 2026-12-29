import 'package:flutter/material.dart';

class EditorialColors {
  EditorialColors._();

  // Pure obsidian dark studio canvas
  static const Color canvas = Color(0xFF0A0A0C);
  static const Color surface = Color(0xFF131418);
  static const Color surfaceGlass = Color(0x9916181F); // translucent frosted card
  static const Color surfaceSubtle = Color(0xFF1B1D24);
  static const Color surfaceElevated = Color(0xFF1F222B);

  // Calm & refined ink hierarchy (understated luxury, not harsh stark contrast)
  static const Color inkPrimary = Color(0xFFEDF0F5);
  static const Color inkSecondary = Color(0xFFA6AEBA);
  static const Color inkMuted = Color(0xFF6F7785);

  // Silver / chrome metallic hairline highlights
  static const Color chrome = Color(0xFFC8CFD8);
  static const Color border = Color(0x26C8CFD8); // ~15% silver hairline
  static const Color borderStrong = Color(0x47DCE2EA); // ~28% brushed chrome
  static const Color glassSheen = Color(0x14FFFFFF); // soft inner sheen

  // Primary accent: Electric cyan / ice blue (sharp Flutter & tech vibe)
  static const Color accent = Color(0xFF22D3EE);
  static const Color accentDeep = Color(0xFF0EA5E9);
  static const Color accentSoft = Color(0x1A22D3EE);

  // Status / metallic companion tones (kept restrained & refined)
  static const Color statusLive = Color(0xFF67E8F9);
  static const Color statusLiveBg = Color(0x1822D3EE);
  static const Color gold = Color(0xFFD8B467);
  static const Color goldBg = Color(0x1CD8B467);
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

  static ThemeData dark() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: EditorialColors.canvas,
      colorScheme: const ColorScheme.dark(
        primary: EditorialColors.accent,
        onPrimary: Color(0xFF061318),
        secondary: EditorialColors.chrome,
        onSecondary: EditorialColors.canvas,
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
        selectionColor: EditorialColors.accent.withValues(alpha: 0.24),
        selectionHandleColor: EditorialColors.accent,
      ),
    );
  }

  /// Compatibility alias pointing to the active obsidian dark theme.
  static ThemeData light() => dark();

  static TextStyle display({
    required double size,
    FontWeight weight = FontWeight.w700,
    Color color = EditorialColors.inkPrimary,
    double height = 1.04,
    double letterSpacing = -0.035,
  }) {
    return TextStyle(
      fontFamily: 'Space Grotesk',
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
      fontFamily: 'Space Grotesk',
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
