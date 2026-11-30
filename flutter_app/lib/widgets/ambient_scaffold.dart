import 'package:flutter/material.dart';
import '../theme/design_tokens.dart';

/// Ambient v3 scaffold with `bgCanvas` background and 2–3 soft radial-blurred
/// ambient orbs that gently drift unless reduced motion is enabled.
/// Orb positions automatically mirror in RTL (`EdgeInsetsDirectional` /
/// `Directionality.of(context)`).
class AmbientScaffold extends StatefulWidget {
  final Widget body;
  final Widget? bottomNavigationBar;
  final PreferredSizeWidget? appBar;
  final bool showMintOrb;
  final bool extendBody;

  const AmbientScaffold({
    super.key,
    required this.body,
    this.bottomNavigationBar,
    this.appBar,
    this.showMintOrb = true,
    this.extendBody = true,
  });

  @override
  State<AmbientScaffold> createState() => _AmbientScaffoldState();
}

class _AmbientScaffoldState extends State<AmbientScaffold>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.orbDrift,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    if (disableAnim) {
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
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      backgroundColor: v3.bgCanvas,
      extendBody: widget.extendBody,
      appBar: widget.appBar,
      bottomNavigationBar: widget.bottomNavigationBar,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Ambient blurred orbs (non-interactive background layer)
          IgnorePointer(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final t = disableAnim
                      ? 0.0
                      : AppMotion.orbDriftCurve.transform(_controller.value);
                  final dx = (t - 0.5) * 26.0 * (isRtl ? -1 : 1);
                  final dy = (t - 0.5) * 20.0;
                  final scaleA = 1.0 + 0.14 * t;
                  final scaleB = 1.10 - 0.14 * t;

                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      // Orb 1: Violet top-start
                      PositionedDirectional(
                        top: -90 + dy,
                        start: -70 + dx,
                        child: Transform.scale(
                          scale: scaleA,
                          child: _AmbientOrb(
                            size: 280,
                            color: v3.accentOrbViolet.withValues(alpha: 0.24),
                          ),
                        ),
                      ),
                      // Orb 2: Peach mid-end
                      PositionedDirectional(
                        top: 190 - dy,
                        end: -95 - dx,
                        child: Transform.scale(
                          scale: scaleB,
                          child: _AmbientOrb(
                            size: 260,
                            color: v3.accentOrbPeach.withValues(alpha: 0.20),
                          ),
                        ),
                      ),
                      // Orb 3: Mint bottom-start
                      if (widget.showMintOrb)
                        PositionedDirectional(
                          bottom: -70 + dy * 0.7,
                          start: -60 - dx * 0.6,
                          child: Transform.scale(
                            scale: scaleA,
                            child: _AmbientOrb(
                              size: 250,
                              color: v3.accentOrbMint.withValues(alpha: 0.18),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
          // Foreground content
          widget.body,
        ],
      ),
    );
  }
}

class _AmbientOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _AmbientOrb({
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color,
            color.withValues(alpha: color.a * 0.45),
            color.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.45, 1.0],
        ),
      ),
    );
  }
}
