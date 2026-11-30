import 'package:flutter/material.dart';
import '../theme/design_tokens.dart';

class FactorBar extends StatelessWidget {
  final String feature;
  final String value;
  final String impact;
  final String detail;

  const FactorBar({
    super.key,
    required this.feature,
    required this.value,
    required this.impact,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final lower = impact.toLowerCase();

    final (Color fg, Color bg, double fill, IconData icon) =
        lower.contains('high') || lower.contains('poor')
            ? (c.riskHigh, c.riskHighBg, 0.85, Icons.arrow_upward_rounded)
            : (lower.contains('moderate') ||
                    lower.contains('elevated') ||
                    lower.contains('low activity'))
                ? (c.riskMedium, c.riskMediumBg, 0.55, Icons.remove_rounded)
                : (c.riskLow, c.riskLowBg, 0.25, Icons.arrow_downward_rounded);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: c.outline.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(feature, style: textTheme.titleMedium),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 13, color: fg),
                    const SizedBox(width: 4),
                    Text(
                      impact,
                      style: textTheme.labelSmall?.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: LinearProgressIndicator(
                    value: fill,
                    minHeight: 6,
                    backgroundColor: c.surfaceVariant,
                    valueColor: AlwaysStoppedAnimation<Color>(fg),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                value,
                style: textTheme.labelMedium?.copyWith(color: c.onSurface),
              ),
            ],
          ),
          if (detail.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(detail, style: textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}
