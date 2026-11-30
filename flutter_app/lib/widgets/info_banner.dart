import 'package:flutter/material.dart';
import '../theme/design_tokens.dart';
import 'v3_icons.dart';

enum InfoBannerVariant {
  info,
  warning,
  danger,
  success,
  peach,
  mint,
  rose,
}

/// v3 glass info/disclaimer banner with `peach`, `mint`, and `rose` accent
/// variants (plus backward-compatible `info`, `warning`, `danger`, `success`).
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
    final v3 = AppV3Tokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(AppRadius.r16);

    final (Color fg, Color bg, V3IconType defaultV3Icon) = switch (variant) {
      InfoBannerVariant.peach || InfoBannerVariant.warning => (
          v3.accentPeach,
          v3.accentPeach.withValues(alpha: 0.09),
          V3IconType.infoCircle,
        ),
      InfoBannerVariant.mint || InfoBannerVariant.success => (
          v3.accentMint,
          v3.accentMint.withValues(alpha: 0.09),
          V3IconType.checkmark,
        ),
      InfoBannerVariant.rose || InfoBannerVariant.danger => (
          v3.accentRose,
          v3.accentRose.withValues(alpha: 0.09),
          V3IconType.infoCircle,
        ),
      InfoBannerVariant.info => (
          v3.accentLavender,
          v3.surfaceGlass,
          V3IconType.infoCircle,
        ),
    };

    final iconWidget = icon != null
        ? Icon(icon, color: fg, size: compact ? 18 : 20)
        : V3Icon(defaultV3Icon, color: fg, size: compact ? 16 : 18);

    return Semantics(
      container: true,
      button: onTap != null,
      label: subtitle != null ? '$title. $subtitle' : title,
      child: Material(
        color: bg,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          hoverColor: v3.surfaceGlassHover,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: onTap != null ? 48 : 0),
            child: Container(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.md + 2,
                vertical: compact ? AppSpacing.sm + 2 : AppSpacing.md + 2,
              ),
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(
                  color: variant == InfoBannerVariant.info
                      ? v3.borderSubtle
                      : fg.withValues(alpha: 0.24),
                  width: 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: subtitle != null
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      top: subtitle != null ? 2 : 0,
                    ),
                    child: iconWidget,
                  ),
                  const SizedBox(width: AppSpacing.sm + 2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: textTheme.bodyMedium?.copyWith(
                            color: v3.textBodyWarm,
                            fontWeight: FontWeight.w600,
                            fontSize: compact ? 12.5 : 13.5,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            subtitle!,
                            style: textTheme.bodySmall?.copyWith(
                              color: v3.textSecondary,
                            ),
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
      ),
    );
  }
}
