import 'package:flutter/material.dart';
import 'design_tokens.dart';

class AppTheme {
  AppTheme._();

  static const String latinFont = 'Inter';
  static const String arabicFont = 'IBMPlexSansArabic';

  static TextTheme _buildTextTheme(AppColors c, String primaryFont) {
    final fallbacks = [
      primaryFont == arabicFont ? latinFont : arabicFont,
    ];

    TextStyle base(double size, FontWeight weight, Color color, {double? height}) {
      return TextStyle(
        fontFamily: primaryFont,
        fontFamilyFallback: fallbacks,
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
      );
    }

    return TextTheme(
      displayLarge: base(32, FontWeight.w700, c.onSurface, height: 1.2),
      displayMedium: base(26, FontWeight.w700, c.onSurface, height: 1.25),
      headlineMedium: base(22, FontWeight.w700, c.onSurface, height: 1.25),
      headlineSmall: base(18, FontWeight.w700, c.onSurface, height: 1.3),
      titleLarge: base(17, FontWeight.w600, c.onSurface, height: 1.35),
      titleMedium: base(15, FontWeight.w600, c.onSurface, height: 1.35),
      bodyLarge: base(15, FontWeight.w400, c.onSurface, height: 1.45),
      bodyMedium: base(13.5, FontWeight.w400, c.onSurface, height: 1.45),
      bodySmall: base(12, FontWeight.w400, c.onSurfaceMuted, height: 1.4),
      labelLarge: base(14, FontWeight.w600, c.onSurface),
      labelMedium: base(12, FontWeight.w600, c.onSurfaceMuted),
      labelSmall: base(11, FontWeight.w500, c.onSurfaceMuted),
    );
  }

  static ThemeData buildTheme({
    required Brightness brightness,
    required Locale locale,
  }) {
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;
    final font = locale.languageCode == 'ar' ? arabicFont : latinFont;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      secondary: colors.secondary,
      onSecondary: colors.onSecondary,
      error: colors.riskHigh,
      onError: isDark ? const Color(0xFF1F0A0C) : Colors.white,
      surface: colors.surface,
      onSurface: colors.onSurface,
      surfaceContainerHighest: colors.surfaceVariant,
      onSurfaceVariant: colors.onSurfaceMuted,
      outline: colors.outline,
    );

    final textTheme = _buildTextTheme(colors, font);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.background,
      fontFamily: font,
      textTheme: textTheme,
      extensions: [colors],
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.onSurface,
        elevation: AppElevation.none,
        scrolledUnderElevation: AppElevation.low,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: AppElevation.none,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: colors.outline.withValues(alpha: 0.7)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surface,
        indicatorColor: colors.primary.withValues(alpha: isDark ? 0.22 : 0.14),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelSmall!.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? colors.primary : colors.onSurfaceMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? colors.primary : colors.onSurfaceMuted,
            size: 22,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: colors.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: colors.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: colors.primary, width: 1.8),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          minimumSize: const Size(48, 48),
          elevation: AppElevation.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primary,
          minimumSize: const Size(48, 48),
          side: BorderSide(color: colors.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.outline.withValues(alpha: 0.6),
        thickness: 1,
        space: AppSpacing.xl,
      ),
    );
  }

  // Compatibility helpers for widget_test or callers
  static ThemeData lightTheme = buildTheme(
    brightness: Brightness.light,
    locale: const Locale('en'),
  );

  static ThemeData darkTheme = buildTheme(
    brightness: Brightness.dark,
    locale: const Locale('en'),
  );
}
