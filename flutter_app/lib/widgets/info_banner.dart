import 'package:flutter/material.dart';
import '../theme/design_tokens.dart';

enum InfoBannerVariant { info, warning, danger, success }

class InfoBanner extends StatelessWidget {
  final InfoBannerVariant variant;
  final String title;
  final String? subtitle;
  final IconData? icon;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool compact;

  const InfoBanner({
    super.key,
    required this.variant,
    required this.title,
    this.subtitle,
    this.icon,
    this.onTap,
    this.trailing,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    final (Color fg, Color bg, IconData defaultIcon) = switch (variant) {
      InfoBannerVariant.info => (c.info, c.infoBg, Icons.info_outline_rounded),
      InfoBannerVariant.warning => (c.riskMedium, c.riskMediumBg, Icons.warning_amber_rounded),
      InfoBannerVariant.danger => (c.riskHigh, c.riskHighBg, Icons.error_outline_rounded),
      InfoBannerVariant.success => (c.riskLow, c.riskLowBg, Icons.check_circle_outline_rounded),
    };

    return Semantics(
      container: true,
      button: onTap != null,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: compact ? AppSpacing.sm : AppSpacing.md,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: fg.withValues(alpha: 0.28)),
            ),
            child: Row(
              crossAxisAlignment: subtitle != null
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.center,
              children: [
                Icon(icon ?? defaultIcon, color: fg, size: compact ? 18 : 20),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: textTheme.labelLarge?.copyWith(
                          color: fg,
                          fontSize: compact ? 12.5 : 13.5,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          subtitle!,
                          style: textTheme.bodySmall?.copyWith(color: fg),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  trailing!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
