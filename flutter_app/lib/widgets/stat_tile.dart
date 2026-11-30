import 'package:flutter/material.dart';
import '../theme/design_tokens.dart';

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
    final c = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: c.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: alignment,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: textTheme.headlineSmall?.copyWith(
              color: valueColor ?? c.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(color: c.onSurfaceMuted),
          ),
        ],
      ),
    );
  }
}
