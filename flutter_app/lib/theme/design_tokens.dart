import 'package:flutter/material.dart';

/// Spacing scale (4 / 8 / 12 / 16 / 24 / 32) plus v3 layout constants.
class AppSpacing {
  AppSpacing._();
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;

  // v3 screen & nav layout constants (1 px = 1.0 dp on 390x844 base)
  static const double screenHorizontal = 20.0;
  static const double navInset = 16.0;
  static const double navBottom = 18.0;
  static const double navHeight = 68.0;
  static const double topHome = 36.0;
  static const double topSub = 30.0;
}

/// Radius scale including exact v3 radii.
class AppRadius {
  AppRadius._();
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double pill = 999.0;

  // Exact v3 radii
  static const double r999 = 999.0;
  static const double r26 = 26.0;
  static const double r24 = 24.0;
  static const double r22 = 22.0;
  static const double r20 = 20.0;
  static const double r18 = 18.0;
  static const double r16 = 16.0;
  static const double r14 = 14.0;
  static const double r12 = 12.0;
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

  // v3 animation durations & curves
  static const Duration rise = Duration(milliseconds: 650);
  static const Curve riseCurve = Curves.ease;

  static const Duration pulse = Duration(milliseconds: 2000);
  static const Curve pulseCurve = Curves.linear;

  static const Duration arcfill = Duration(milliseconds: 1600);
  static const Curve arcfillCurve = Cubic(0.2, 0.8, 0.2, 1.0);

  static const Duration breathe = Duration(milliseconds: 6000);
  static const Curve breatheCurve = Curves.easeInOut;

  static const Duration grow = Duration(milliseconds: 1100);
  static const Curve growCurve = Curves.easeOut;

  static const Duration pop = Duration(milliseconds: 450);
  static const Curve popCurve = Curves.ease;

  static const Duration chevron = Duration(milliseconds: 250);
  static const Curve chevronCurve = Curves.ease;

  static const Duration orbDrift = Duration(seconds: 18);
  static const Curve orbDriftCurve = Curves.easeInOut;

  static const Duration press = Duration(milliseconds: 180);
  static const Curve pressCurve = Curves.ease;

  static Duration duration(BuildContext context, Duration base) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Duration.zero;
    }
    return base;
  }
}

/// HealthMate AI v3 design tokens (colors, gradients, shadows).
/// Light Mode accents and text pairs are verified >= 4.5:1 WCAG AA.
class AppV3Tokens extends ThemeExtension<AppV3Tokens> {
  // Surfaces & Canvas
  final Color bgCanvas;
  final Color bgCardSolid;
  final Color bgNavGlass;
  final Color surfaceGlass;
  final Color surfaceGlassHover;
  final Color surfaceControl;
  final Color surfaceControlHover;
  final Color borderSubtle;
  final Color borderControl;

  // Text
  final Color textPrimary;
  final Color textBodyWarm;
  final Color textSecondary;
  final Color ctaForeground;

  // Accents & Orbs
  final Color accentLavender;
  final Color accentViolet;
  final Color accentVioletSoft;
  final Color accentOrbViolet;
  final Color accentPeach;
  final Color accentOrbPeach;
  final Color accentMint;
  final Color accentOrbMint;
  final Color accentRose;

  // Gradients
  final LinearGradient gradPrimaryCta;
  final LinearGradient gradBorderFeatured;
  final LinearGradient gradNavActive;
  final LinearGradient gradTabActive;
  final LinearGradient gradGaugeArc;
  final LinearGradient gradProgressStep;
  final LinearGradient gradBarRaise;
  final LinearGradient gradBarLower;
  final LinearGradient gradIconDiabetes;
  final LinearGradient gradIconHeart;
  final LinearGradient gradIconSleep;
  final LinearGradient gradBottomFade;

  // Shadows
  final List<BoxShadow> shadowNav;
  final List<BoxShadow> shadowCta;
  final List<BoxShadow> shadowThumb;
  final List<BoxShadow> gaugeGlow;

  const AppV3Tokens({
    required this.bgCanvas,
    required this.bgCardSolid,
    required this.bgNavGlass,
    required this.surfaceGlass,
    required this.surfaceGlassHover,
    required this.surfaceControl,
    required this.surfaceControlHover,
    required this.borderSubtle,
    required this.borderControl,
    required this.textPrimary,
    required this.textBodyWarm,
    required this.textSecondary,
    required this.ctaForeground,
    required this.accentLavender,
    required this.accentViolet,
    required this.accentVioletSoft,
    required this.accentOrbViolet,
    required this.accentPeach,
    required this.accentOrbPeach,
    required this.accentMint,
    required this.accentOrbMint,
    required this.accentRose,
    required this.gradPrimaryCta,
    required this.gradBorderFeatured,
    required this.gradNavActive,
    required this.gradTabActive,
    required this.gradGaugeArc,
    required this.gradProgressStep,
    required this.gradBarRaise,
    required this.gradBarLower,
    required this.gradIconDiabetes,
    required this.gradIconHeart,
    required this.gradIconSleep,
    required this.gradBottomFade,
    required this.shadowNav,
    required this.shadowCta,
    required this.shadowThumb,
    required this.gaugeGlow,
  });

  static const dark = AppV3Tokens(
    bgCanvas: Color(0xFF0B0D14),
    bgCardSolid: Color(0xFF131624),
    bgNavGlass: Color(0xD6141723),
    surfaceGlass: Color(0x0BFFFFFF),
    surfaceGlassHover: Color(0x17FFFFFF),
    surfaceControl: Color(0x12FFFFFF),
    surfaceControlHover: Color(0x1FFFFFFF),
    borderSubtle: Color(0x17FFFFFF),
    borderControl: Color(0x24FFFFFF),
    textPrimary: Color(0xFFF3F1FA),
    textBodyWarm: Color(0xFFE4DFF2),
    textSecondary: Color(0xFFA4A9BE),
    ctaForeground: Color(0xFF0B0D14),
    accentLavender: Color(0xFFC9BEFF),
    accentViolet: Color(0xFF9B8CFF),
    accentVioletSoft: Color(0xFFB9A8FF),
    accentOrbViolet: Color(0xFF7B6CF0),
    accentPeach: Color(0xFFFFB48A),
    accentOrbPeach: Color(0xFFFF9E7A),
    accentMint: Color(0xFF6FD8C0),
    accentOrbMint: Color(0xFF3FC7AE),
    accentRose: Color(0xFFFF8FA3),
    gradPrimaryCta: LinearGradient(
      begin: Alignment(-0.86, -0.5),
      end: Alignment(0.86, 0.5),
      colors: [Color(0xFF9B8CFF), Color(0xFFFFB48A)],
    ),
    gradBorderFeatured: LinearGradient(
      begin: Alignment(-0.86, -0.5),
      end: Alignment(0.86, 0.5),
      stops: [0.0, 0.55, 1.0],
      colors: [Color(0xFF9B8CFF), Color(0xFFFFB48A), Color(0xFF6FD8C0)],
    ),
    gradNavActive: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0x4D9B8CFF), Color(0x2EFFB48A)],
    ),
    gradTabActive: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0x599B8CFF), Color(0x33FFB48A)],
    ),
    gradGaugeArc: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF9B8CFF), Color(0xFF6FD8C0)],
    ),
    gradProgressStep: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [Color(0xFF9B8CFF), Color(0xFFFFB48A)],
    ),
    gradBarRaise: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [Color(0xFFFFB48A), Color(0xFFFF8FA3)],
    ),
    gradBarLower: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [Color(0xFF6FD8C0), Color(0xFF9B8CFF)],
    ),
    gradIconDiabetes: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0x4D6FD8C0), Color(0x0D6FD8C0)],
    ),
    gradIconHeart: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0x4DFF8FA3), Color(0x0DFF8FA3)],
    ),
    gradIconSleep: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0x4DB9A8FF), Color(0x0DB9A8FF)],
    ),
    gradBottomFade: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0.0, 0.38],
      colors: [Color(0x000B0D14), Color(0xFF0B0D14)],
    ),
    shadowNav: [
      BoxShadow(
        color: Color(0x73000000),
        offset: Offset(0, 18),
        blurRadius: 40,
      ),
    ],
    shadowCta: [
      BoxShadow(
        color: Color(0x4D9B8CFF),
        offset: Offset(0, 10),
        blurRadius: 30,
      ),
    ],
    shadowThumb: [
      BoxShadow(
        color: Color(0x8C9B8CFF),
        offset: Offset(0, 4),
        blurRadius: 16,
      ),
    ],
    gaugeGlow: [
      BoxShadow(
        color: Color(0x526FD8C0),
        offset: Offset.zero,
        blurRadius: 26,
      ),
    ],
  );

  static const light = AppV3Tokens(
    bgCanvas: Color(0xFFF6F5FA),
    bgCardSolid: Color(0xFFFFFFFF),
    bgNavGlass: Color(0xE6FFFFFF),
    surfaceGlass: Color(0x99FFFFFF),
    surfaceGlassHover: Color(0xCCFFFFFF),
    surfaceControl: Color(0x0D141624),
    surfaceControlHover: Color(0x17141624),
    borderSubtle: Color(0x14141624),
    borderControl: Color(0x24141624),
    textPrimary: Color(0xFF141624),
    textBodyWarm: Color(0xFF2E3247),
    textSecondary: Color(0xFF565B73),
    ctaForeground: Color(0xFFFFFFFF),
    accentLavender: Color(0xFF5B46D6),
    accentViolet: Color(0xFF533EC8),
    accentVioletSoft: Color(0xFF5D46DC),
    accentOrbViolet: Color(0xFF8E7FF2),
    accentPeach: Color(0xFF9E430E),
    accentOrbPeach: Color(0xFFFFB48A),
    accentMint: Color(0xFF0C6E5A),
    accentOrbMint: Color(0xFF5AD2BA),
    accentRose: Color(0xFFB22241),
    gradPrimaryCta: LinearGradient(
      begin: Alignment(-0.86, -0.5),
      end: Alignment(0.86, 0.5),
      colors: [Color(0xFF533EC8), Color(0xFF9E430E)],
    ),
    gradBorderFeatured: LinearGradient(
      begin: Alignment(-0.86, -0.5),
      end: Alignment(0.86, 0.5),
      stops: [0.0, 0.55, 1.0],
      colors: [Color(0xFF533EC8), Color(0xFF9E430E), Color(0xFF0C6E5A)],
    ),
    gradNavActive: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0x26533EC8), Color(0x1F9E430E)],
    ),
    gradTabActive: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0x2E533EC8), Color(0x249E430E)],
    ),
    gradGaugeArc: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF533EC8), Color(0xFF0C6E5A)],
    ),
    gradProgressStep: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [Color(0xFF533EC8), Color(0xFF9E430E)],
    ),
    gradBarRaise: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [Color(0xFF9E430E), Color(0xFFB22241)],
    ),
    gradBarLower: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [Color(0xFF0C6E5A), Color(0xFF533EC8)],
    ),
    gradIconDiabetes: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0x290C6E5A), Color(0x0A0C6E5A)],
    ),
    gradIconHeart: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0x29B22241), Color(0x0AB22241)],
    ),
    gradIconSleep: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0x295D46DC), Color(0x0A5D46DC)],
    ),
    gradBottomFade: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0.0, 0.38],
      colors: [Color(0x00F6F5FA), Color(0xFFF6F5FA)],
    ),
    shadowNav: [
      BoxShadow(
        color: Color(0x1A141624),
        offset: Offset(0, 14),
        blurRadius: 32,
      ),
    ],
    shadowCta: [
      BoxShadow(
        color: Color(0x38533EC8),
        offset: Offset(0, 10),
        blurRadius: 24,
      ),
    ],
    shadowThumb: [
      BoxShadow(
        color: Color(0x52533EC8),
        offset: Offset(0, 4),
        blurRadius: 14,
      ),
    ],
    gaugeGlow: [
      BoxShadow(
        color: Color(0x330C6E5A),
        offset: Offset.zero,
        blurRadius: 22,
      ),
    ],
  );

  static AppV3Tokens of(BuildContext context) {
    return Theme.of(context).extension<AppV3Tokens>() ?? dark;
  }

  @override
  AppV3Tokens copyWith({
    Color? bgCanvas,
    Color? bgCardSolid,
    Color? bgNavGlass,
    Color? surfaceGlass,
    Color? surfaceGlassHover,
    Color? surfaceControl,
    Color? surfaceControlHover,
    Color? borderSubtle,
    Color? borderControl,
    Color? textPrimary,
    Color? textBodyWarm,
    Color? textSecondary,
    Color? ctaForeground,
    Color? accentLavender,
    Color? accentViolet,
    Color? accentVioletSoft,
    Color? accentOrbViolet,
    Color? accentPeach,
    Color? accentOrbPeach,
    Color? accentMint,
    Color? accentOrbMint,
    Color? accentRose,
    LinearGradient? gradPrimaryCta,
    LinearGradient? gradBorderFeatured,
    LinearGradient? gradNavActive,
    LinearGradient? gradTabActive,
    LinearGradient? gradGaugeArc,
    LinearGradient? gradProgressStep,
    LinearGradient? gradBarRaise,
    LinearGradient? gradBarLower,
    LinearGradient? gradIconDiabetes,
    LinearGradient? gradIconHeart,
    LinearGradient? gradIconSleep,
    LinearGradient? gradBottomFade,
    List<BoxShadow>? shadowNav,
    List<BoxShadow>? shadowCta,
    List<BoxShadow>? shadowThumb,
    List<BoxShadow>? gaugeGlow,
  }) {
    return AppV3Tokens(
      bgCanvas: bgCanvas ?? this.bgCanvas,
      bgCardSolid: bgCardSolid ?? this.bgCardSolid,
      bgNavGlass: bgNavGlass ?? this.bgNavGlass,
      surfaceGlass: surfaceGlass ?? this.surfaceGlass,
      surfaceGlassHover: surfaceGlassHover ?? this.surfaceGlassHover,
      surfaceControl: surfaceControl ?? this.surfaceControl,
      surfaceControlHover: surfaceControlHover ?? this.surfaceControlHover,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderControl: borderControl ?? this.borderControl,
      textPrimary: textPrimary ?? this.textPrimary,
      textBodyWarm: textBodyWarm ?? this.textBodyWarm,
      textSecondary: textSecondary ?? this.textSecondary,
      ctaForeground: ctaForeground ?? this.ctaForeground,
      accentLavender: accentLavender ?? this.accentLavender,
      accentViolet: accentViolet ?? this.accentViolet,
      accentVioletSoft: accentVioletSoft ?? this.accentVioletSoft,
      accentOrbViolet: accentOrbViolet ?? this.accentOrbViolet,
      accentPeach: accentPeach ?? this.accentPeach,
      accentOrbPeach: accentOrbPeach ?? this.accentOrbPeach,
      accentMint: accentMint ?? this.accentMint,
      accentOrbMint: accentOrbMint ?? this.accentOrbMint,
      accentRose: accentRose ?? this.accentRose,
      gradPrimaryCta: gradPrimaryCta ?? this.gradPrimaryCta,
      gradBorderFeatured: gradBorderFeatured ?? this.gradBorderFeatured,
      gradNavActive: gradNavActive ?? this.gradNavActive,
      gradTabActive: gradTabActive ?? this.gradTabActive,
      gradGaugeArc: gradGaugeArc ?? this.gradGaugeArc,
      gradProgressStep: gradProgressStep ?? this.gradProgressStep,
      gradBarRaise: gradBarRaise ?? this.gradBarRaise,
      gradBarLower: gradBarLower ?? this.gradBarLower,
      gradIconDiabetes: gradIconDiabetes ?? this.gradIconDiabetes,
      gradIconHeart: gradIconHeart ?? this.gradIconHeart,
      gradIconSleep: gradIconSleep ?? this.gradIconSleep,
      gradBottomFade: gradBottomFade ?? this.gradBottomFade,
      shadowNav: shadowNav ?? this.shadowNav,
      shadowCta: shadowCta ?? this.shadowCta,
      shadowThumb: shadowThumb ?? this.shadowThumb,
      gaugeGlow: gaugeGlow ?? this.gaugeGlow,
    );
  }

  @override
  AppV3Tokens lerp(ThemeExtension<AppV3Tokens>? other, double t) {
    if (other is! AppV3Tokens) return this;
    return AppV3Tokens(
      bgCanvas: Color.lerp(bgCanvas, other.bgCanvas, t)!,
      bgCardSolid: Color.lerp(bgCardSolid, other.bgCardSolid, t)!,
      bgNavGlass: Color.lerp(bgNavGlass, other.bgNavGlass, t)!,
      surfaceGlass: Color.lerp(surfaceGlass, other.surfaceGlass, t)!,
      surfaceGlassHover: Color.lerp(surfaceGlassHover, other.surfaceGlassHover, t)!,
      surfaceControl: Color.lerp(surfaceControl, other.surfaceControl, t)!,
      surfaceControlHover: Color.lerp(surfaceControlHover, other.surfaceControlHover, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      borderControl: Color.lerp(borderControl, other.borderControl, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textBodyWarm: Color.lerp(textBodyWarm, other.textBodyWarm, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      ctaForeground: Color.lerp(ctaForeground, other.ctaForeground, t)!,
      accentLavender: Color.lerp(accentLavender, other.accentLavender, t)!,
      accentViolet: Color.lerp(accentViolet, other.accentViolet, t)!,
      accentVioletSoft: Color.lerp(accentVioletSoft, other.accentVioletSoft, t)!,
      accentOrbViolet: Color.lerp(accentOrbViolet, other.accentOrbViolet, t)!,
      accentPeach: Color.lerp(accentPeach, other.accentPeach, t)!,
      accentOrbPeach: Color.lerp(accentOrbPeach, other.accentOrbPeach, t)!,
      accentMint: Color.lerp(accentMint, other.accentMint, t)!,
      accentOrbMint: Color.lerp(accentOrbMint, other.accentOrbMint, t)!,
      accentRose: Color.lerp(accentRose, other.accentRose, t)!,
      gradPrimaryCta: LinearGradient.lerp(gradPrimaryCta, other.gradPrimaryCta, t)!,
      gradBorderFeatured: LinearGradient.lerp(gradBorderFeatured, other.gradBorderFeatured, t)!,
      gradNavActive: LinearGradient.lerp(gradNavActive, other.gradNavActive, t)!,
      gradTabActive: LinearGradient.lerp(gradTabActive, other.gradTabActive, t)!,
      gradGaugeArc: LinearGradient.lerp(gradGaugeArc, other.gradGaugeArc, t)!,
      gradProgressStep: LinearGradient.lerp(gradProgressStep, other.gradProgressStep, t)!,
      gradBarRaise: LinearGradient.lerp(gradBarRaise, other.gradBarRaise, t)!,
      gradBarLower: LinearGradient.lerp(gradBarLower, other.gradBarLower, t)!,
      gradIconDiabetes: LinearGradient.lerp(gradIconDiabetes, other.gradIconDiabetes, t)!,
      gradIconHeart: LinearGradient.lerp(gradIconHeart, other.gradIconHeart, t)!,
      gradIconSleep: LinearGradient.lerp(gradIconSleep, other.gradIconSleep, t)!,
      gradBottomFade: LinearGradient.lerp(gradBottomFade, other.gradBottomFade, t)!,
      shadowNav: BoxShadow.lerpList(shadowNav, other.shadowNav, t)!,
      shadowCta: BoxShadow.lerpList(shadowCta, other.shadowCta, t)!,
      shadowThumb: BoxShadow.lerpList(shadowThumb, other.shadowThumb, t)!,
      gaugeGlow: BoxShadow.lerpList(gaugeGlow, other.gaugeGlow, t)!,
    );
  }
}

/// Semantic color tokens verified for WCAG AA (>= 4.5:1) contrast in Light and Dark modes.
/// Maintained for backward compatibility alongside [AppV3Tokens].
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
    background: Color(0xFFF6F5FA),
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFECEAF4),
    onSurface: Color(0xFF141624),
    onSurfaceMuted: Color(0xFF565B73),
    primary: Color(0xFF533EC8),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF0C6E5A),
    onSecondary: Color(0xFFFFFFFF),
    outline: Color(0x24141624),
    riskLow: Color(0xFF0C6E5A),
    riskLowBg: Color(0xFFE2EEEB),
    riskMedium: Color(0xFF9E430E),
    riskMediumBg: Color(0xFFF3E8E2),
    riskHigh: Color(0xFFB22241),
    riskHighBg: Color(0xFFF6E4E8),
    info: Color(0xFF5B46D6),
    infoBg: Color(0xFFEBE9FA),
  );

  static const dark = AppColors(
    background: Color(0xFF0B0D14),
    surface: Color(0xFF131624),
    surfaceVariant: Color(0xFF1B1F32),
    onSurface: Color(0xFFF3F1FA),
    onSurfaceMuted: Color(0xFFA4A9BE),
    primary: Color(0xFF9B8CFF),
    onPrimary: Color(0xFF0B0D14),
    secondary: Color(0xFF6FD8C0),
    onSecondary: Color(0xFF0B0D14),
    outline: Color(0x24FFFFFF),
    riskLow: Color(0xFF6FD8C0),
    riskLowBg: Color(0x1F6FD8C0),
    riskMedium: Color(0xFFFFB48A),
    riskMediumBg: Color(0x1FFFB48A),
    riskHigh: Color(0xFFFF8FA3),
    riskHighBg: Color(0x1FFF8FA3),
    info: Color(0xFFC9BEFF),
    infoBg: Color(0x1FC9BEFF),
  );

  static AppColors of(BuildContext context) {
    return Theme.of(context).extension<AppColors>() ?? dark;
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
