import 'package:flutter/material.dart';
import '../theme/design_tokens.dart';

/// Animated `8dp` horizontal factor bar (`grow` animation, `gradBarRaise` /
/// `gradBarLower`, `r999` radius) with factor name, value/pct, and direction pill.
class FactorBar extends StatelessWidget {
  final String feature;
  final String value;
  final String impact;
  final String detail;
  final double? percentage; // 0..100 or 0..1
  final bool? raisesRisk;

  const FactorBar({
    super.key,
    required this.feature,
    required this.value,
    required this.impact,
    required this.detail,
    this.percentage,
    this.raisesRisk,
  });

  @override
  Widget build(BuildContext context) {
    final v3 = AppV3Tokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final lower = impact.toLowerCase();

    final bool isRaise = raisesRisk ??
        (lower.contains('high') ||
            lower.contains('poor') ||
            lower.contains('raise') ||
            lower.contains('up') ||
            lower.contains('moderate') ||
            lower.contains('elevated') ||
            lower.contains('low activity'));

    final double targetFill;
    if (percentage != null) {
      targetFill = (percentage! > 1.0 ? percentage! / 100.0 : percentage!)
          .clamp(0.05, 1.0);
    } else if (lower.contains('high') || lower.contains('poor')) {
      targetFill = 0.78;
    } else if (lower.contains('moderate') ||
        lower.contains('elevated') ||
        lower.contains('low activity')) {
      targetFill = 0.52;
    } else {
      targetFill = 0.30;
    }

    final Color pillColor = isRaise ? v3.accentPeach : v3.accentMint;
    final LinearGradient barGradient =
        isRaise ? v3.gradBarRaise : v3.gradBarLower;
    final IconData dirIcon =
        isRaise ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded;

    return Semantics(
      container: true,
      label: '$feature, $value, $impact',
      child: Container(
        margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: v3.surfaceGlass,
          borderRadius: BorderRadius.circular(AppRadius.r18),
          border: Border.all(color: v3.borderSubtle, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    feature,
                    style: textTheme.titleMedium?.copyWith(
                      color: v3.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  value,
                  style: textTheme.labelMedium?.copyWith(
                    color: v3.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: pillColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppRadius.r999),
                    border: Border.all(color: pillColor.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(dirIcon, size: 12, color: pillColor),
                      const SizedBox(width: 3),
                      Text(
                        impact,
                        style: textTheme.labelSmall?.copyWith(
                          color: pillColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: targetFill),
              duration: AppMotion.duration(context, AppMotion.grow),
              curve: AppMotion.growCurve,
              builder: (context, fill, _) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.r999),
                  child: Container(
                    height: 8,
                    width: double.infinity,
                    color: v3.surfaceControl,
                    alignment: AlignmentDirectional.centerStart,
                    child: FractionallySizedBox(
                      widthFactor: fill,
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          gradient: barGradient,
                          borderRadius: BorderRadius.circular(AppRadius.r999),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            if (detail.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs + 2),
              Text(
                detail,
                style: textTheme.bodySmall?.copyWith(color: v3.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
