import 'package:flutter/material.dart';
import '../theme/design_tokens.dart';
import 'app_buttons.dart';
import 'v3_icons.dart';

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final v3 = AppV3Tokens.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: v3.surfaceControl,
                shape: BoxShape.circle,
                border: Border.all(color: v3.borderSubtle, width: 1),
              ),
              child: Icon(icon, size: 36, color: v3.accentLavender),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              style: textTheme.titleLarge?.copyWith(color: v3.textPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              subtitle,
              style: textTheme.bodyMedium?.copyWith(color: v3.textSecondary),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: 220,
                child: PrimaryGradientButton(
                  label: actionLabel!,
                  onPressed: onAction,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ErrorState extends StatefulWidget {
  final String title;
  final String message;
  final String? technicalDetails;
  final String retryLabel;
  final String detailsLabel;
  final VoidCallback onRetry;

  const ErrorState({
    super.key,
    required this.title,
    required this.message,
    this.technicalDetails,
    required this.retryLabel,
    this.detailsLabel = 'Details',
    required this.onRetry,
  });

  @override
  State<ErrorState> createState() => _ErrorStateState();
}

class _ErrorStateState extends State<ErrorState> {
  bool _showDetails = false;

  @override
  Widget build(BuildContext context) {
    final v3 = AppV3Tokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final duration = AppMotion.duration(context, AppMotion.chevron);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: v3.accentRose.withValues(alpha: 0.14),
                shape: BoxShape.circle,
                border: Border.all(
                  color: v3.accentRose.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Icon(
                Icons.cloud_off_rounded,
                size: 36,
                color: v3.accentRose,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              widget.title,
              style: textTheme.titleLarge?.copyWith(color: v3.textPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              widget.message,
              style: textTheme.bodyMedium?.copyWith(color: v3.textSecondary),
              textAlign: TextAlign.center,
            ),
            if (widget.technicalDetails != null &&
                widget.technicalDetails!.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Semantics(
                button: true,
                expanded: _showDetails,
                label: widget.detailsLabel,
                child: TextButton(
                  onPressed: () => setState(() => _showDetails = !_showDetails),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    foregroundColor: v3.accentLavender,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(widget.detailsLabel),
                      const SizedBox(width: 6),
                      AnimatedRotation(
                        turns: _showDetails ? 0.5 : 0.0,
                        duration: duration,
                        curve: AppMotion.chevronCurve,
                        child: V3Icon.chevronDown(
                          size: 16,
                          color: v3.accentLavender,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ClipRect(
                child: AnimatedSize(
                  duration: duration,
                  curve: AppMotion.chevronCurve,
                  child: _showDetails
                      ? Container(
                          width: double.infinity,
                          margin: const EdgeInsetsDirectional.only(
                            top: AppSpacing.xs,
                          ),
                          padding: const EdgeInsetsDirectional.all(
                            AppSpacing.md,
                          ),
                          decoration: BoxDecoration(
                            color: v3.surfaceGlass,
                            borderRadius: BorderRadius.circular(AppRadius.r16),
                            border: Border.all(
                              color: v3.borderSubtle,
                              width: 1,
                            ),
                          ),
                          child: Text(
                            widget.technicalDetails!,
                            style: textTheme.bodySmall?.copyWith(
                              color: v3.textBodyWarm,
                            ),
                          ),
                        )
                      : const SizedBox(width: double.infinity, height: 0),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: 220,
              child: PrimaryGradientButton(
                label: widget.retryLabel,
                icon: Icons.refresh_rounded,
                onPressed: widget.onRetry,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SkeletonLoader extends StatefulWidget {
  final double height;
  final double? width;
  final double borderRadius;

  const SkeletonLoader({
    super.key,
    this.height = 80,
    this.width,
    this.borderRadius = AppRadius.r24,
  });

  @override
  State<SkeletonLoader> createState() => _SkeletonLoaderState();
}

class _SkeletonLoaderState extends State<SkeletonLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v3 = AppV3Tokens.of(context);
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = disableAnim ? 0.5 : _controller.value;
        return Container(
          height: widget.height,
          width: widget.width ?? double.infinity,
          decoration: BoxDecoration(
            color: Color.lerp(
              v3.surfaceGlass,
              v3.surfaceControlHover,
              t,
            ),
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: Border.all(color: v3.borderSubtle, width: 1),
          ),
        );
      },
    );
  }
}
