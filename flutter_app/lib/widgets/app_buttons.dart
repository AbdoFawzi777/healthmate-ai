import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/design_tokens.dart';

/// Primary v3 gradient CTA button (`56dp` height, `r20` radius, `gradPrimaryCta`,
/// `shadowCta`, `ctaForeground`, `16dp` `800` weight).
class PrimaryGradientButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final Widget? leading;
  final VoidCallback? onPressed;
  final bool isLoading;
  final String? loadingLabel;

  const PrimaryGradientButton({
    super.key,
    required this.label,
    this.icon,
    this.leading,
    this.onPressed,
    this.isLoading = false,
    this.loadingLabel,
  });

  @override
  State<PrimaryGradientButton> createState() => _PrimaryGradientButtonState();
}

class _PrimaryGradientButtonState extends State<PrimaryGradientButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final v3 = AppV3Tokens.of(context);
    final disabled = widget.onPressed == null || widget.isLoading;
    final radius = BorderRadius.circular(AppRadius.r20);

    return Semantics(
      button: true,
      enabled: !disabled,
      label: widget.isLoading ? (widget.loadingLabel ?? widget.label) : widget.label,
      child: AnimatedScale(
        scale: _pressed && !disabled ? 0.98 : 1.0,
        duration: AppMotion.duration(context, AppMotion.press),
        curve: AppMotion.pressCurve,
        child: Listener(
          onPointerDown: (_) {
            if (!disabled) setState(() => _pressed = true);
          },
          onPointerUp: (_) => setState(() => _pressed = false),
          onPointerCancel: (_) => setState(() => _pressed = false),
          child: Opacity(
            opacity: disabled ? 0.55 : 1.0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: v3.gradPrimaryCta,
                borderRadius: radius,
                boxShadow: disabled ? null : v3.shadowCta,
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: radius,
                child: InkWell(
                  onTap: disabled
                      ? null
                      : () {
                          HapticFeedback.lightImpact();
                          widget.onPressed!();
                        },
                  borderRadius: radius,
                  child: Container(
                    width: double.infinity,
                    height: 56,
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    alignment: Alignment.center,
                    child: widget.isLoading
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: v3.ctaForeground,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Flexible(
                                child: Text(
                                  widget.loadingLabel ?? widget.label,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelLarge
                                      ?.copyWith(
                                        color: v3.ctaForeground,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                              ),
                            ],
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (widget.leading != null) ...[
                                widget.leading!,
                                const SizedBox(width: AppSpacing.sm),
                              ] else if (widget.icon != null) ...[
                                Icon(
                                  widget.icon,
                                  size: 20,
                                  color: v3.ctaForeground,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                              ],
                              Flexible(
                                child: Text(
                                  widget.label,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelLarge
                                      ?.copyWith(
                                        color: v3.ctaForeground,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Backward-compatible alias for [PrimaryGradientButton].
class PrimaryButton extends PrimaryGradientButton {
  const PrimaryButton({
    super.key,
    required super.label,
    super.icon,
    super.leading,
    super.onPressed,
    super.isLoading = false,
    super.loadingLabel,
  });
}

/// Secondary v3 glass outlined button (`56dp` height, `r20` radius, `borderControl`).
class SecondaryGlassButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Widget? leading;
  final VoidCallback? onPressed;

  const SecondaryGlassButton({
    super.key,
    required this.label,
    this.icon,
    this.leading,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final v3 = AppV3Tokens.of(context);
    final radius = BorderRadius.circular(AppRadius.r20);

    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: v3.surfaceGlass,
          borderRadius: radius,
          border: Border.all(color: v3.borderControl, width: 1),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            onTap: onPressed == null
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    onPressed!();
                  },
            borderRadius: radius,
            hoverColor: v3.surfaceGlassHover,
            child: Container(
              width: double.infinity,
              height: 56,
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.lg,
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (leading != null) ...[
                    leading!,
                    const SizedBox(width: AppSpacing.sm),
                  ] else if (icon != null) ...[
                    Icon(icon, size: 18, color: v3.textPrimary),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: v3.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Backward-compatible alias for [SecondaryGlassButton].
class SecondaryButton extends SecondaryGlassButton {
  const SecondaryButton({
    super.key,
    required super.label,
    super.icon,
    super.leading,
    super.onPressed,
  });
}

/// `44dp` visual circle icon button with `48×48dp` minimum hit target,
/// `surfaceControl` fill and `borderControl` border (Back / Share / Action).
class CircleIconButton extends StatelessWidget {
  final Widget icon;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final Color? backgroundColor;
  final Color? borderColor;

  const CircleIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    this.onPressed,
    this.backgroundColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final v3 = AppV3Tokens.of(context);

    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticLabel,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onPressed == null
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    onPressed!();
                  },
            customBorder: const CircleBorder(),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: backgroundColor ?? v3.surfaceControl,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: borderColor ?? v3.borderControl,
                    width: 1,
                  ),
                ),
                alignment: Alignment.center,
                child: icon,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// `44×44dp` visual `r14` rounded-square stepper button with `48×48dp` hit
/// target, `surfaceControl` fill, and `scale(0.92)` press feedback.
class StepperButton extends StatefulWidget {
  final Widget icon;
  final VoidCallback? onPressed;
  final String semanticLabel;

  const StepperButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    this.onPressed,
  });

  @override
  State<StepperButton> createState() => _StepperButtonState();
}

class _StepperButtonState extends State<StepperButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final v3 = AppV3Tokens.of(context);
    final disabled = widget.onPressed == null;
    final radius = BorderRadius.circular(AppRadius.r14);

    return Semantics(
      button: true,
      enabled: !disabled,
      label: widget.semanticLabel,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) {
            if (!disabled) setState(() => _pressed = true);
          },
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: disabled
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  widget.onPressed!();
                },
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: AnimatedScale(
              scale: _pressed && !disabled ? 0.92 : 1.0,
              duration: AppMotion.duration(context, AppMotion.press),
              curve: AppMotion.pressCurve,
              child: Opacity(
                opacity: disabled ? 0.45 : 1.0,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _pressed
                        ? v3.surfaceControlHover
                        : v3.surfaceControl,
                    borderRadius: radius,
                    border: Border.all(color: v3.borderControl, width: 1),
                  ),
                  alignment: Alignment.center,
                  child: widget.icon,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
