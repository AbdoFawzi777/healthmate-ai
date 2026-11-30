import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/design_tokens.dart';
import 'v3_icons.dart';

/// Compact `68×68dp` circular progress ring for the Home `Last check` card.
/// `7dp` stroke, `1600ms` `ringfill` animation, risk-level accent color,
/// and LTR-locked percentage readout.
class RiskRingMini extends StatelessWidget {
  final double riskScore; // 0 to 100
  final String riskLevel; // Low | Medium | High
  final double size;

  const RiskRingMini({
    super.key,
    required this.riskScore,
    required this.riskLevel,
    this.size = 68.0,
  });

  @override
  Widget build(BuildContext context) {
    final v3 = AppV3Tokens.of(context);
    final norm = (riskScore / 100.0).clamp(0.0, 1.0);
    final lower = riskLevel.toLowerCase();

    final Color ringColor = switch (lower) {
      'high' => v3.accentRose,
      'medium' => v3.accentPeach,
      _ => v3.accentMint,
    };

    return Semantics(
      label: '${riskScore.round()}%',
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: norm),
        duration: AppMotion.duration(context, AppMotion.arcfill),
        curve: Curves.easeOut,
        builder: (context, value, _) {
          return SizedBox(
            width: size,
            height: size,
            child: CustomPaint(
              painter: _RingMiniPainter(
                progress: value,
                activeColor: ringColor,
                trackColor: v3.surfaceControl,
              ),
              child: Center(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    '${(value * 100).round()}%',
                    style: AppTheme.metricTile(
                      color: v3.textPrimary,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RingMiniPainter extends CustomPainter {
  final double progress;
  final Color activeColor;
  final Color trackColor;

  const _RingMiniPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 7.0;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    const startAngle = -math.pi / 2;
    const sweepTotal = math.pi * 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, sweepTotal, false, trackPaint);
    if (progress > 0) {
      canvas.drawArc(rect, startAngle, sweepTotal * progress, false, activePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RingMiniPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}

/// `236×236dp` 270° SVG-style arc gauge for the Result screen with `14dp`
/// stroke, `gradGaugeArc`, breathing mint glow, `1600ms` `Cubic(0.2, 0.8, 0.2, 1)`
/// arc + count-up animation, and optional alert threshold tick.
class RiskGauge extends StatefulWidget {
  final double riskScore; // 0 to 100
  final String riskLevel; // Low | Medium | High
  final String riskLevelLabel;
  final String scoreCaption;
  final double? alertThreshold; // e.g. 29.0
  final String? alertThresholdLabel;
  final bool showCategoryPill;
  final bool enableBreathingGlow;

  const RiskGauge({
    super.key,
    required this.riskScore,
    required this.riskLevel,
    required this.riskLevelLabel,
    required this.scoreCaption,
    this.alertThreshold,
    this.alertThresholdLabel,
    this.showCategoryPill = true,
    this.enableBreathingGlow = true,
  });

  @override
  State<RiskGauge> createState() => _RiskGaugeState();
}

class _RiskGaugeState extends State<RiskGauge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breatheController;

  @override
  void initState() {
    super.initState();
    _breatheController = AnimationController(
      vsync: this,
      duration: AppMotion.breathe,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnim =
        MediaQuery.disableAnimationsOf(context) || !widget.enableBreathingGlow;
    if (disableAnim) {
      _breatheController.stop();
    } else if (!_breatheController.isAnimating) {
      _breatheController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _breatheController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v3 = AppV3Tokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final norm = (widget.riskScore / 100.0).clamp(0.0, 1.0);
    final thresholdNorm = widget.alertThreshold != null
        ? (widget.alertThreshold! / 100.0).clamp(0.0, 1.0)
        : null;
    final lower = widget.riskLevel.toLowerCase();
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    final (Color fg, V3IconType iconType) = switch (lower) {
      'high' => (v3.accentRose, V3IconType.infoCircle),
      'medium' => (v3.accentPeach, V3IconType.infoCircle),
      _ => (v3.accentMint, V3IconType.checkmark),
    };

    return Semantics(
      label:
          '${widget.scoreCaption}: ${widget.riskScore.toStringAsFixed(1)}%, ${widget.riskLevelLabel}',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              // Breathing glow behind gauge
              if (widget.enableBreathingGlow)
                AnimatedBuilder(
                  animation: _breatheController,
                  builder: (context, _) {
                    final t = disableAnim
                        ? 0.5
                        : AppMotion.breatheCurve
                            .transform(_breatheController.value);
                    final opacity = 0.55 + 0.45 * t;
                    final scale = 1.0 + 0.06 * t;
                    return Transform.scale(
                      scale: scale,
                      child: Opacity(
                        opacity: opacity,
                        child: Container(
                          width: 210,
                          height: 210,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                v3.accentOrbMint.withValues(alpha: 0.28),
                                v3.accentOrbMint.withValues(alpha: 0.0),
                              ],
                              stops: const [0.15, 1.0],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.0, end: norm),
                duration: AppMotion.duration(context, AppMotion.arcfill),
                curve: AppMotion.arcfillCurve,
                builder: (context, value, _) {
                  return SizedBox(
                    width: 236,
                    height: 236,
                    child: CustomPaint(
                      painter: _GaugePainter(
                        progress: value,
                        gradientColors: v3.gradGaugeArc.colors,
                        trackColor: v3.surfaceControl,
                        thresholdProgress: thresholdNorm,
                        thresholdColor: v3.accentPeach,
                      ),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    '${(value * 100).toStringAsFixed(1)}%',
                                    style: AppTheme.metricHero(
                                      color: v3.textPrimary,
                                      fontSize: 54,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  widget.scoreCaption.toUpperCase(),
                                  style: textTheme.labelSmall?.copyWith(
                                    color: v3.textSecondary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          if (widget.alertThresholdLabel != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 3,
                  decoration: BoxDecoration(
                    color: v3.accentPeach,
                    borderRadius: BorderRadius.circular(AppRadius.r999),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  widget.alertThresholdLabel!,
                  style: textTheme.bodySmall?.copyWith(
                    color: v3.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
          if (widget.showCategoryPill) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs + 2,
              ),
              decoration: BoxDecoration(
                color: fg.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(AppRadius.r999),
                border: Border.all(color: fg.withValues(alpha: 0.38)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  V3Icon(iconType, color: fg, size: 15, strokeWidth: 2.4),
                  const SizedBox(width: 6),
                  Text(
                    widget.riskLevelLabel,
                    style: textTheme.labelLarge?.copyWith(
                      color: fg,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double progress;
  final List<Color> gradientColors;
  final Color trackColor;
  final double? thresholdProgress;
  final Color thresholdColor;

  const _GaugePainter({
    required this.progress,
    required this.gradientColors,
    required this.trackColor,
    this.thresholdProgress,
    required this.thresholdColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 14.0;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    const startAngle = math.pi * 0.75;
    const sweepTotal = math.pi * 1.5;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, sweepTotal, false, trackPaint);

    if (progress > 0) {
      final activePaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        rect,
        startAngle,
        sweepTotal * progress,
        false,
        activePaint,
      );
    }

    if (thresholdProgress != null) {
      final angle = startAngle + sweepTotal * thresholdProgress!;
      final center = Offset(size.width / 2, size.height / 2);
      final radius = (size.width - stroke) / 2;
      final inner = Offset(
        center.dx + (radius - stroke * 0.65) * math.cos(angle),
        center.dy + (radius - stroke * 0.65) * math.sin(angle),
      );
      final outer = Offset(
        center.dx + (radius + stroke * 0.65) * math.cos(angle),
        center.dy + (radius + stroke * 0.65) * math.sin(angle),
      );

      final tickPaint = Paint()
        ..color = thresholdColor
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(inner, outer, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.gradientColors != gradientColors ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.thresholdProgress != thresholdProgress ||
        oldDelegate.thresholdColor != thresholdColor;
  }
}
