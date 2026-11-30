import 'package:flutter/material.dart';
import '../theme/design_tokens.dart';

/// `Connected` / `Offline` status pill (`surfaceControl`, `borderSubtle`,
/// pulsing `accentMint` halo dot when connected, `accentRose` when offline).
class StatusDot extends StatefulWidget {
  final bool isOnline;
  final bool isWaking;
  final String label;

  const StatusDot({
    super.key,
    required this.isOnline,
    this.isWaking = false,
    required this.label,
  });

  @override
  State<StatusDot> createState() => _StatusDotState();
}

class _StatusDotState extends State<StatusDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: AppMotion.pulse,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant StatusDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isOnline != widget.isOnline ||
        oldWidget.isWaking != widget.isWaking) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    if ((widget.isOnline || widget.isWaking) && !disableAnim) {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat();
      }
    } else {
      _pulseController.stop();
      _pulseController.value = 0.0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v3 = AppV3Tokens.of(context);
    final dotColor = widget.isWaking
        ? v3.accentPeach
        : (widget.isOnline ? v3.accentMint : v3.accentRose);
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      label: widget.label,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.md,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: v3.surfaceControl,
          borderRadius: BorderRadius.circular(AppRadius.r999),
          border: Border.all(color: v3.borderSubtle, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if ((widget.isOnline || widget.isWaking) && !disableAnim)
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, _) {
                        final t = _pulseController.value;
                        final scale = 1.0 + 0.9 * t;
                        final opacity = (1.0 - t) * 0.6;
                        return Transform.scale(
                          scale: scale,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: dotColor.withValues(alpha: opacity),
                            ),
                          ),
                        );
                      },
                    ),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Text(
              widget.label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: v3.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
