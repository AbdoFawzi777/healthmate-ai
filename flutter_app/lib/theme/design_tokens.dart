import 'package:flutter/material.dart';

/// Spacing scale (4 / 8 / 12 / 16 / 24 / 32)
class AppSpacing {
  AppSpacing._();
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
}

/// Radius scale
class AppRadius {
  AppRadius._();
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double pill = 999.0;
}

/// Elevation scale
class AppElevation {
  AppElevation._();
  static const double none = 0.0;
  static const double low = 1.0;
  static const double medium = 2.0;
  static const double high = 4.0;
}

/// Motion durations and curves, respecting system reduce-motion settings.
class AppMotion {
  AppMotion._();
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration normal = Duration(milliseconds: 260);
  static const Duration slow = Duration(milliseconds: 550);
  static const Curve standardCurve = Curves.easeOutCubic;

  static Duration duration(BuildContext context, Duration base) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Duration.zero;
    }
    return base;
  }
}

/// Semantic color tokens verified for WCAG AA (>= 4.5:1) contrast in Light and Dark modes.
class AppColors extends ThemeExtension<AppColors> {
  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color onSurface;
  final Color onSurfaceMuted;
  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color onSecondary;
  final Color outline;
  final Color riskLow;
  final Color riskLowBg;
  final Color riskMedium;
  final Color riskMediumBg;
  final Color riskHigh;
  final Color riskHighBg;
  final Color info;
  final Color infoBg;

  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.onSurface,
    required this.onSurfaceMuted,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.outline,
    required this.riskLow,
    required this.riskLowBg,
    required this.riskMedium,
    required this.riskMediumBg,
    required this.riskHigh,
    required this.riskHighBg,
    required this.info,
    required this.infoBg,
  });

  static const light = AppColors(
    background: Color(0xFFF7F9FA),
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFEEF2F5),
    onSurface: Color(0xFF111827),
    onSurfaceMuted: Color(0xFF4B5563),
    primary: Color(0xFF0D6E6E),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF2B5B84),
    onSecondary: Color(0xFFFFFFFF),
    outline: Color(0xFFD1D9E0),
    riskLow: Color(0xFF157347),
    riskLowBg: Color(0xFFE8F5EE),
    riskMedium: Color(0xFF8A4F00),
    riskMediumBg: Color(0xFFFFF4E0),
    riskHigh: Color(0xFFB42318),
    riskHighBg: Color(0xFFFEECEB),
    info: Color(0xFF1D4ED8),
    infoBg: Color(0xFFEFF6FF),
  );

  static const dark = AppColors(
    background: Color(0xFF0B1218),
    surface: Color(0xFF131D26),
    surfaceVariant: Color(0xFF1C2A36),
    onSurface: Color(0xFFF1F5F9),
    onSurfaceMuted: Color(0xFF94A3B8),
    primary: Color(0xFF4FD1C5),
    onPrimary: Color(0xFF082022),
    secondary: Color(0xFF7FB3D5),
    onSecondary: Color(0xFF0A1926),
    outline: Color(0xFF2A3A4A),
    riskLow: Color(0xFF4ADE80),
    riskLowBg: Color(0xFF122D21),
    riskMedium: Color(0xFFFBBF24),
    riskMediumBg: Color(0xFF2C2210),
    riskHigh: Color(0xFFF87171),
    riskHighBg: Color(0xFF311619),
    info: Color(0xFF60A5FA),
    infoBg: Color(0xFF14233B),
  );

  static AppColors of(BuildContext context) {
    return Theme.of(context).extension<AppColors>() ?? light;
  }

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceVariant,
    Color? onSurface,
    Color? onSurfaceMuted,
    Color? primary,
    Color? onPrimary,
    Color? secondary,
    Color? onSecondary,
    Color? outline,
    Color? riskLow,
    Color? riskLowBg,
    Color? riskMedium,
    Color? riskMediumBg,
    Color? riskHigh,
    Color? riskHighBg,
    Color? info,
    Color? infoBg,
  }) {
    return AppColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      onSurface: onSurface ?? this.onSurface,
      onSurfaceMuted: onSurfaceMuted ?? this.onSurfaceMuted,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      outline: outline ?? this.outline,
      riskLow: riskLow ?? this.riskLow,
      riskLowBg: riskLowBg ?? this.riskLowBg,
      riskMedium: riskMedium ?? this.riskMedium,
      riskMediumBg: riskMediumBg ?? this.riskMediumBg,
      riskHigh: riskHigh ?? this.riskHigh,
      riskHighBg: riskHighBg ?? this.riskHighBg,
      info: info ?? this.info,
      infoBg: infoBg ?? this.infoBg,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      onSurfaceMuted: Color.lerp(onSurfaceMuted, other.onSurfaceMuted, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      onSecondary: Color.lerp(onSecondary, other.onSecondary, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      riskLow: Color.lerp(riskLow, other.riskLow, t)!,
      riskLowBg: Color.lerp(riskLowBg, other.riskLowBg, t)!,
      riskMedium: Color.lerp(riskMedium, other.riskMedium, t)!,
      riskMediumBg: Color.lerp(riskMediumBg, other.riskMediumBg, t)!,
      riskHigh: Color.lerp(riskHigh, other.riskHigh, t)!,
      riskHighBg: Color.lerp(riskHighBg, other.riskHighBg, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoBg: Color.lerp(infoBg, other.infoBg, t)!,
    );
  }
}
