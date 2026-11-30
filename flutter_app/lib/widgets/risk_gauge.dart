import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/design_tokens.dart';

class RiskGauge extends StatelessWidget {
  final double riskScore; // 0 to 100
  final String riskLevel; // Low | Medium | High
  final String riskLevelLabel;
  final String scoreCaption;

  const RiskGauge({
    super.key,
    required this.riskScore,
    required this.riskLevel,
    required this.riskLevelLabel,
    required this.scoreCaption,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final norm = (riskScore / 100.0).clamp(0.0, 1.0);
    final lower = riskLevel.toLowerCase();

    final (Color fg, Color bg, IconData icon) = switch (lower) {
      'high' => (c.riskHigh, c.riskHighBg, Icons.warning_rounded),
      'medium' => (c.riskMedium, c.riskMediumBg, Icons.info_rounded),
      _ => (c.riskLow, c.riskLowBg, Icons.check_circle_rounded),
    };

    return Semantics(
      label: '$scoreCaption: ${riskScore.toStringAsFixed(1)}%, $riskLevelLabel',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: norm),
            duration: AppMotion.duration(context, AppMotion.slow),
            curve: AppMotion.standardCurve,
            builder: (context, value, _) {
              return SizedBox(
                width: 176,
                height: 176,
                child: CustomPaint(
                  painter: _GaugePainter(
                    progress: value,
                    activeColor: fg,
                    trackColor: c.surfaceVariant,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${(value * 100).toStringAsFixed(1)}%',
                          style: textTheme.displayLarge?.copyWith(
                            color: fg,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          scoreCaption,
                          style: textTheme.bodySmall?.copyWith(
                            color: c.onSurfaceMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs + 2,
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(color: fg.withValues(alpha: 0.4)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: fg, size: 18),
                const SizedBox(width: 6),
                Text(
                  riskLevelLabel,
                  style: textTheme.labelLarge?.copyWith(color: fg),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double progress;
  final Color activeColor;
  final Color trackColor;

  _GaugePainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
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
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}
