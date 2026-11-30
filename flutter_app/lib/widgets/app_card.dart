import 'package:flutter/material.dart';
import '../theme/design_tokens.dart';
import 'v3_icons.dart';

/// Standard v3 glassmorphism card (`surfaceGlass` fill, `borderSubtle` 1dp border,
/// `AppRadius.r24` default radius).
class AppGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderRadius;
  final String? semanticLabel;

  const AppGlassCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius = AppRadius.r24,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final v3 = AppV3Tokens.of(context);
    final radius = BorderRadius.circular(borderRadius);

    final card = Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? v3.surfaceGlass,
        borderRadius: radius,
        border: Border.all(color: borderColor ?? v3.borderSubtle, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          hoverColor: v3.surfaceGlassHover,
          splashColor: v3.surfaceControlHover,
          child: Padding(
            padding: padding ?? const EdgeInsetsDirectional.all(AppSpacing.lg),
            child: child,
          ),
        ),
      ),
    );

    if (semanticLabel != null) {
      return Semantics(
        label: semanticLabel,
        button: onTap != null,
        container: true,
        child: card,
      );
    }
    return card;
  }
}

/// Backward-compatible alias for [AppGlassCard].
class AppCard extends AppGlassCard {
  const AppCard({
    super.key,
    required super.child,
    super.padding,
    super.onTap,
    super.backgroundColor,
    super.borderColor,
    super.borderRadius = AppRadius.r24,
    super.semanticLabel,
  });
}

/// Featured card with a 1dp `gradBorderFeatured` gradient border over
/// `bgCardSolid` (`#131624` dark / `#FFFFFF` light) and `r26` radius.
class FeaturedGradientCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final double borderRadius;
  final String? semanticLabel;

  const FeaturedGradientCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.borderRadius = AppRadius.r26,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final v3 = AppV3Tokens.of(context);
    final outerRadius = BorderRadius.circular(borderRadius);
    final innerRadius = BorderRadius.circular(borderRadius - 1);

    final card = DecoratedBox(
      decoration: BoxDecoration(
        gradient: v3.gradBorderFeatured,
        borderRadius: outerRadius,
      ),
      child: Padding(
        padding: const EdgeInsets.all(1),
        child: Container(
          decoration: BoxDecoration(
            color: v3.bgCardSolid,
            borderRadius: innerRadius,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: innerRadius,
            child: InkWell(
              onTap: onTap,
              borderRadius: innerRadius,
              hoverColor: v3.surfaceGlassHover,
              splashColor: v3.surfaceControlHover,
              child: Padding(
                padding:
                    padding ?? const EdgeInsetsDirectional.all(AppSpacing.lg),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );

    if (semanticLabel != null) {
      return Semantics(
        label: semanticLabel,
        button: onTap != null,
        container: true,
        child: card,
      );
    }
    return card;
  }
}

/// Smooth collapsible accordion card with `AnimatedSize` and a 250ms
/// `AnimatedRotation` chevron (`About this form`, `How reliable is this?`,
/// `Technical details`).
class CollapsibleAccordionCard extends StatefulWidget {
  final String title;
  final Widget? leading;
  final Widget? badge;
  final Widget child;
  final bool initiallyExpanded;
  final ValueChanged<bool>? onExpansionChanged;
  final double borderRadius;
  final EdgeInsetsGeometry? contentPadding;

  const CollapsibleAccordionCard({
    super.key,
    required this.title,
    required this.child,
    this.leading,
    this.badge,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.borderRadius = AppRadius.r22,
    this.contentPadding,
  });

  @override
  State<CollapsibleAccordionCard> createState() =>
      _CollapsibleAccordionCardState();
}

class _CollapsibleAccordionCardState extends State<CollapsibleAccordionCard> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  void _toggle() {
    setState(() => _expanded = !_expanded);
    widget.onExpansionChanged?.call(_expanded);
  }

  @override
  Widget build(BuildContext context) {
    final v3 = AppV3Tokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(widget.borderRadius);
    final duration = AppMotion.duration(context, AppMotion.chevron);

    return Container(
      decoration: BoxDecoration(
        color: v3.surfaceGlass,
        borderRadius: radius,
        border: Border.all(color: v3.borderSubtle, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            button: true,
            expanded: _expanded,
            label: widget.title,
            child: Material(
              color: Colors.transparent,
              borderRadius: radius,
              child: InkWell(
                onTap: _toggle,
                borderRadius: radius,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    child: Row(
                      children: [
                        if (widget.leading != null) ...[
                          widget.leading!,
                          const SizedBox(width: AppSpacing.sm),
                        ],
                        Expanded(
                          child: Text(
                            widget.title,
                            style: textTheme.titleMedium?.copyWith(
                              color: v3.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (widget.badge != null) ...[
                          const SizedBox(width: AppSpacing.sm),
                          widget.badge!,
                        ],
                        const SizedBox(width: AppSpacing.sm),
                        AnimatedRotation(
                          turns: _expanded ? 0.5 : 0.0,
                          duration: duration,
                          curve: AppMotion.chevronCurve,
                          child: V3Icon.chevronDown(
                            size: 18,
                            color: v3.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          ClipRect(
            child: AnimatedSize(
              duration: duration,
              curve: AppMotion.chevronCurve,
              alignment: AlignmentDirectional.topStart,
              child: _expanded
                  ? Padding(
                      padding: widget.contentPadding ??
                          const EdgeInsetsDirectional.fromSTEB(
                            AppSpacing.lg,
                            0,
                            AppSpacing.lg,
                            AppSpacing.lg,
                          ),
                      child: widget.child,
                    )
                  : const SizedBox(width: double.infinity, height: 0),
            ),
          ),
        ],
      ),
    );
  }
}
