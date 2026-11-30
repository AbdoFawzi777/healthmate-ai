import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/design_tokens.dart';

/// v3 glass KPI stat tile (`surfaceGlass`, `borderSubtle`, `r20` radius,
/// `Manrope` w800 `24dp` numeric value).
class StatTile extends StatelessWidget {
  final String value;
  final String label;
  final Color? valueColor;
  final CrossAxisAlignment alignment;

  const StatTile({
    super.key,
    required this.value,
    required this.label,
    this.valueColor,
    this.alignment = CrossAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    final v3 = AppV3Tokens.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      container: true,
      label: '$label: $value',
      child: Container(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md + 2),
        decoration: BoxDecoration(
          color: v3.surfaceGlass,
          borderRadius: BorderRadius.circular(AppRadius.r20),
          border: Border.all(color: v3.borderSubtle, width: 1),
        ),
        child: Column(
          crossAxisAlignment: alignment,
          mainAxisSize: MainAxisSize.min,
          children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  value,
                  maxLines: 1,
                  style: AppTheme.metricTile(
                    color: valueColor ?? v3.textPrimary,
                    fontSize: 24,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              style: textTheme.bodySmall?.copyWith(
                color: v3.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
