import 'package:flutter/material.dart';
import '../theme/design_tokens.dart';

/// `10×10` animated dot waffle grid (`14dp` circles, `6dp` gap) with staggered
/// pop animation on score/accent changes.
class WaffleGrid extends StatefulWidget {
  /// Score out of 100 (determines how many of the 100 dots are filled).
  final int filledCount;
  final Color activeColor;
  final String? semanticLabel;
  final double dotSize;
  final double gap;

  const WaffleGrid({
    super.key,
    required this.filledCount,
    required this.activeColor,
    this.semanticLabel,
    this.dotSize = 14.0,
    this.gap = 6.0,
  });

  @override
  State<WaffleGrid> createState() => _WaffleGridState();
}

class _WaffleGridState extends State<WaffleGrid>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  // 450ms dot pop + 99 * 9ms stagger = 1341ms total
  static const int _totalMs = 1341;
  static const int _popMs = 450;
  static const int _staggerMs = 9;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _totalMs),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _startAnimation();
  }

  @override
  void didUpdateWidget(covariant WaffleGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filledCount != widget.filledCount ||
        oldWidget.activeColor != widget.activeColor) {
      _controller.reset();
      _startAnimation();
    }
  }

  void _startAnimation() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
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
    final clamped = widget.filledCount.clamp(0, 100);
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final gridWidth = widget.dotSize * 10 + widget.gap * 9;

    return Semantics(
      label: widget.semanticLabel ?? '$clamped out of 100',
      child: SizedBox(
        width: gridWidth,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final elapsedMs = _controller.value * _totalMs;
            return Wrap(
              spacing: widget.gap,
              runSpacing: widget.gap,
              children: List.generate(100, (index) {
                final isFilled = index < clamped;
                final double progress;
                if (disableAnim) {
                  progress = 1.0;
                } else {
                  final startMs = index * _staggerMs;
                  final raw = ((elapsedMs - startMs) / _popMs).clamp(0.0, 1.0);
                  progress = AppMotion.popCurve.transform(raw);
                }

                final scale = 0.2 + 0.8 * progress;
                return Opacity(
                  opacity: progress,
                  child: Transform.scale(
                    scale: scale,
                    child: Container(
                      width: widget.dotSize,
                      height: widget.dotSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isFilled
                            ? widget.activeColor
                            : v3.surfaceControl,
                        border: isFilled
                            ? null
                            : Border.all(color: v3.borderSubtle, width: 0.75),
                      ),
                    ),
                  ),
                );
              }),
            );
          },
        ),
      ),
    );
  }
}
