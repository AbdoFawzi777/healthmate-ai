import 'package:flutter/material.dart';
import 'design_tokens.dart';

class AppTheme {
  AppTheme._();

  static const String displayFont = 'Fraunces';
  static const String latinFont = 'Manrope';
  static const String arabicFont = 'IBMPlexSansArabic';

  /// Hero display headline style:
  /// - EN: `Fraunces` (w400, 35dp, height 1.08, -0.01em tracking; supports italic emphasis)
  /// - AR: `IBMPlexSansArabic` (w600, 32dp, height 1.3, non-italic)
  static TextStyle displayHero(
    bool isRtl, {
    Color? color,
    double? fontSize,
    double? height,
    FontWeight? fontWeight,
    bool italic = false,
  }) {
    if (isRtl) {
      return TextStyle(
        fontFamily: arabicFont,
        fontFamilyFallback: const [latinFont],
        fontSize: fontSize ?? 32,
        fontWeight: fontWeight ?? FontWeight.w600,
        height: height ?? 1.3,
        letterSpacing: 0,
        fontStyle: FontStyle.normal,
        color: color,
      );
    }
    final size = fontSize ?? 35;
    return TextStyle(
      fontFamily: displayFont,
      fontFamilyFallback: const [latinFont, arabicFont],
      fontSize: size,
      fontWeight: fontWeight ?? FontWeight.w400,
      height: height ?? 1.08,
      letterSpacing: -0.01 * size,
      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      color: color,
    );
  }

  /// Large numeric readout style (`Manrope` w800).
  static TextStyle metricHero({
    Color? color,
    double fontSize = 60,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: latinFont,
      fontFamilyFallback: const [arabicFont],
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      height: 1.0,
      letterSpacing: letterSpacing ?? (-0.03 * fontSize),
      color: color,
    );
  }

  /// Compact KPI tile / stepper numeric style (`Manrope` w800).
  static TextStyle metricTile({
    Color? color,
    double fontSize = 24,
  }) {
    return TextStyle(
      fontFamily: latinFont,
      fontFamilyFallback: const [arabicFont],
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      height: 1.1,
      letterSpacing: -0.02 * fontSize,
      color: color,
    );
  }

  static TextTheme _buildTextTheme(
    AppV3Tokens v3,
    String primaryFont, {
    required bool isRtl,
  }) {
    final fallbacks = [
      primaryFont == arabicFont ? latinFont : arabicFont,
    ];

    TextStyle base(
      double size,
      FontWeight weight,
      Color color, {
      double? height,
      double? letterSpacing,
    }) {
      return TextStyle(
        fontFamily: primaryFont,
        fontFamilyFallback: fallbacks,
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );
    }

    return TextTheme(
      displayLarge: displayHero(isRtl, color: v3.textPrimary),
      displayMedium: displayHero(
        isRtl,
        color: v3.textPrimary,
        fontSize: isRtl ? 28 : 29,
        height: isRtl ? 1.25 : 1.15,
      ),
      headlineMedium: base(22, FontWeight.w700, v3.textPrimary, height: 1.25),
      headlineSmall: base(18, FontWeight.w700, v3.textPrimary, height: 1.25),
      titleLarge: base(17, FontWeight.w700, v3.textPrimary, height: 1.3),
      titleMedium: base(15, FontWeight.w700, v3.textPrimary, height: 1.3),
      bodyLarge: base(15, FontWeight.w500, v3.textBodyWarm, height: 1.5),
      bodyMedium: base(13.5, FontWeight.w400, v3.textBodyWarm, height: 1.5),
      bodySmall: base(12.5, FontWeight.w400, v3.textSecondary, height: 1.45),
      labelLarge: base(15, FontWeight.w800, v3.textPrimary),
      labelMedium: base(12, FontWeight.w600, v3.textSecondary),
      labelSmall: base(11, FontWeight.w600, v3.textSecondary),
    );
  }

  static ThemeData buildTheme({
    required Brightness brightness,
    required Locale locale,
  }) {
    final isDark = brightness == Brightness.dark;
    final isRtl = locale.languageCode == 'ar';
    final colors = isDark ? AppColors.dark : AppColors.light;
    final v3 = isDark ? AppV3Tokens.dark : AppV3Tokens.light;
    final font = isRtl ? arabicFont : latinFont;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      secondary: colors.secondary,
      onSecondary: colors.onSecondary,
      error: colors.riskHigh,
      onError: isDark ? const Color(0xFF0B0D14) : Colors.white,
      surface: v3.bgCardSolid,
      onSurface: v3.textPrimary,
      surfaceContainerHighest: colors.surfaceVariant,
      onSurfaceVariant: v3.textSecondary,
      outline: v3.borderControl,
    );

    final textTheme = _buildTextTheme(v3, font, isRtl: isRtl);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: v3.bgCanvas,
      fontFamily: font,
      textTheme: textTheme,
      extensions: [colors, v3],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: v3.textPrimary,
        elevation: AppElevation.none,
        scrolledUnderElevation: AppElevation.none,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: v3.surfaceGlass,
        elevation: AppElevation.none,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.r24),
          side: BorderSide(color: v3.borderSubtle),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: v3.bgNavGlass,
        indicatorColor: v3.accentViolet.withValues(alpha: isDark ? 0.22 : 0.14),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelSmall!.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? v3.textPrimary : v3.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? v3.textPrimary : v3.textSecondary,
            size: 22,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: v3.surfaceControl,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.r16),
          borderSide: BorderSide(color: v3.borderControl),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.r16),
          borderSide: BorderSide(color: v3.borderControl),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.r16),
          borderSide: BorderSide(color: v3.accentLavender, width: 1.8),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: v3.accentViolet,
          foregroundColor: v3.ctaForeground,
          minimumSize: const Size(48, 56),
          elevation: AppElevation.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.r20),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: v3.textPrimary,
          minimumSize: const Size(48, 56),
          side: BorderSide(color: v3.borderControl),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.r20),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: v3.borderSubtle,
        thickness: 1,
        space: AppSpacing.xl,
      ),
    );
  }

  static ThemeData lightTheme = buildTheme(
    brightness: Brightness.light,
    locale: const Locale('en'),
  );

  static ThemeData darkTheme = buildTheme(
    brightness: Brightness.dark,
    locale: const Locale('en'),
  );
}
