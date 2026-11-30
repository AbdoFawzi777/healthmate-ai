import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Stroke-based vector icons matching the HealthMate AI v3 HTML inline SVGs
/// (`viewBox="0 0 24 24"`, `stroke-linecap="round"`, `stroke-linejoin="round"`).
enum V3IconType {
  droplet,
  heart,
  moon,
  shield,
  flask,
  infoCircle,
  checkmark,
  arrowDirectional,
  chevronDown,
  minus,
  plus,
  share,
  navHome,
  navModels,
  navHistory,
  navSettings,
}

class V3Icon extends StatelessWidget {
  final V3IconType type;
  final double size;
  final Color? color;
  final double strokeWidth;
  final bool? matchTextDirection;

  const V3Icon(
    this.type, {
    super.key,
    this.size = 22,
    this.color,
    this.strokeWidth = 1.8,
    this.matchTextDirection,
  });

  const V3Icon.droplet({
    super.key,
    this.size = 24,
    this.color,
    this.strokeWidth = 1.8,
  })  : type = V3IconType.droplet,
        matchTextDirection = false;

  const V3Icon.heart({
    super.key,
    this.size = 24,
    this.color,
    this.strokeWidth = 1.8,
  })  : type = V3IconType.heart,
        matchTextDirection = false;

  const V3Icon.moon({
    super.key,
    this.size = 24,
    this.color,
    this.strokeWidth = 1.8,
  })  : type = V3IconType.moon,
        matchTextDirection = false;

  const V3Icon.shield({
    super.key,
    this.size = 19,
    this.color,
    this.strokeWidth = 1.8,
  })  : type = V3IconType.shield,
        matchTextDirection = false;

  const V3Icon.flask({
    super.key,
    this.size = 19,
    this.color,
    this.strokeWidth = 1.8,
  })  : type = V3IconType.flask,
        matchTextDirection = false;

  const V3Icon.infoCircle({
    super.key,
    this.size = 18,
    this.color,
    this.strokeWidth = 1.8,
  })  : type = V3IconType.infoCircle,
        matchTextDirection = false;

  const V3Icon.checkmark({
    super.key,
    this.size = 14,
    this.color,
    this.strokeWidth = 2.6,
  })  : type = V3IconType.checkmark,
        matchTextDirection = false;

  const V3Icon.arrowDirectional({
    super.key,
    this.size = 20,
    this.color,
    this.strokeWidth = 2.0,
    this.matchTextDirection = true,
  }) : type = V3IconType.arrowDirectional;

  const V3Icon.chevronDown({
    super.key,
    this.size = 18,
    this.color,
    this.strokeWidth = 2.0,
  })  : type = V3IconType.chevronDown,
        matchTextDirection = false;

  const V3Icon.minus({
    super.key,
    this.size = 18,
    this.color,
    this.strokeWidth = 2.2,
  })  : type = V3IconType.minus,
        matchTextDirection = false;

  const V3Icon.plus({
    super.key,
    this.size = 18,
    this.color,
    this.strokeWidth = 2.2,
  })  : type = V3IconType.plus,
        matchTextDirection = false;

  const V3Icon.share({
    super.key,
    this.size = 19,
    this.color,
    this.strokeWidth = 1.8,
  })  : type = V3IconType.share,
        matchTextDirection = false;

  const V3Icon.navHome({
    super.key,
    this.size = 22,
    this.color,
    this.strokeWidth = 1.8,
  })  : type = V3IconType.navHome,
        matchTextDirection = false;

  const V3Icon.navModels({
    super.key,
    this.size = 22,
    this.color,
    this.strokeWidth = 1.8,
  })  : type = V3IconType.navModels,
        matchTextDirection = false;

  const V3Icon.navHistory({
    super.key,
    this.size = 22,
    this.color,
    this.strokeWidth = 1.8,
  })  : type = V3IconType.navHistory,
        matchTextDirection = false;

  const V3Icon.navSettings({
    super.key,
    this.size = 22,
    this.color,
    this.strokeWidth = 1.8,
  })  : type = V3IconType.navSettings,
        matchTextDirection = false;

  @override
  Widget build(BuildContext context) {
    final resolvedColor =
        color ?? IconTheme.of(context).color ?? Theme.of(context).colorScheme.onSurface;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final shouldFlip =
        (matchTextDirection ?? (type == V3IconType.arrowDirectional)) && isRtl;

    Widget painter = CustomPaint(
      size: Size.square(size),
      painter: _V3IconPainter(
        type: type,
        color: resolvedColor,
        strokeWidth: strokeWidth,
      ),
    );

    if (shouldFlip) {
      painter = Transform(
        alignment: Alignment.center,
        transform: Matrix4.diagonal3Values(-1.0, 1.0, 1.0),
        child: painter,
      );
    }

    return SizedBox(
      width: size,
      height: size,
      child: painter,
    );
  }
}

class _V3IconPainter extends CustomPainter {
  final V3IconType type;
  final Color color;
  final double strokeWidth;

  const _V3IconPainter({
    required this.type,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 24.0;
    final scaleY = size.height / 24.0;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (type) {
      case V3IconType.droplet:
        final path = Path()
          ..moveTo(12, 2.69)
          ..lineTo(17.66, 8.35)
          ..arcToPoint(
            const Offset(6.34, 8.35),
            radius: const Radius.circular(8),
            clockwise: true,
            largeArc: true,
          )
          ..close();
        canvas.drawPath(path, paint);

      case V3IconType.heart:
        final path = Path()
          ..moveTo(20.84, 4.61)
          ..cubicTo(19.77, 3.54, 18.02, 3.54, 16.95, 4.61)
          ..lineTo(12, 9.56)
          ..lineTo(7.05, 4.61)
          ..cubicTo(5.98, 3.54, 4.23, 3.54, 3.16, 4.61)
          ..cubicTo(2.09, 5.68, 2.09, 7.43, 3.16, 8.50)
          ..lineTo(12, 17.34)
          ..lineTo(20.84, 8.50)
          ..cubicTo(21.91, 7.43, 21.91, 5.68, 20.84, 4.61)
          ..close();
        // Normalize vertical centering to match Lucide heart (19.5 bottom)
        canvas.save();
        canvas.translate(0, 1.5);
        canvas.drawPath(path, paint);
        canvas.restore();

      case V3IconType.moon:
        final path = Path()
          ..moveTo(21, 12.79)
          ..arcToPoint(
            const Offset(11.21, 3),
            radius: const Radius.circular(9),
            clockwise: true,
            largeArc: true,
          )
          ..arcToPoint(
            const Offset(21, 12.79),
            radius: const Radius.circular(7),
            clockwise: false,
            largeArc: false,
          )
          ..close();
        canvas.drawPath(path, paint);

      case V3IconType.shield:
        final path = Path()
          ..moveTo(12, 22)
          ..cubicTo(12, 22, 20, 18, 20, 12)
          ..lineTo(20, 5)
          ..lineTo(12, 2)
          ..lineTo(4, 5)
          ..lineTo(4, 12)
          ..cubicTo(4, 18, 12, 22, 12, 22)
          ..close();
        canvas.drawPath(path, paint);

      case V3IconType.flask:
        final path = Path()
          ..moveTo(9, 3)
          ..lineTo(15, 3)
          ..moveTo(10, 3)
          ..lineTo(10, 8.5)
          ..lineTo(4.7, 17.8)
          ..arcToPoint(
            const Offset(6.4, 21),
            radius: const Radius.circular(2.1),
            clockwise: false,
          )
          ..lineTo(17.6, 21)
          ..arcToPoint(
            const Offset(19.3, 17.8),
            radius: const Radius.circular(2.1),
            clockwise: false,
          )
          ..lineTo(14, 8.5)
          ..lineTo(14, 3);
        canvas.drawPath(path, paint);

      case V3IconType.infoCircle:
        canvas.drawCircle(const Offset(12, 12), 10, paint);
        canvas.drawLine(const Offset(12, 16), const Offset(12, 12), paint);
        canvas.drawCircle(
          const Offset(12, 8),
          0.5,
          paint..style = PaintingStyle.fill,
        );

      case V3IconType.checkmark:
        final path = Path()
          ..moveTo(5, 13)
          ..lineTo(9.5, 17.5)
          ..lineTo(19, 7);
        canvas.drawPath(path, paint);

      case V3IconType.arrowDirectional:
        final path = Path()
          ..moveTo(5, 12)
          ..lineTo(19, 12)
          ..moveTo(13, 6)
          ..lineTo(19, 12)
          ..lineTo(13, 18);
        canvas.drawPath(path, paint);

      case V3IconType.chevronDown:
        final path = Path()
          ..moveTo(6, 9)
          ..lineTo(12, 15)
          ..lineTo(18, 9);
        canvas.drawPath(path, paint);

      case V3IconType.minus:
        canvas.drawLine(const Offset(5, 12), const Offset(19, 12), paint);

      case V3IconType.plus:
        canvas.drawLine(const Offset(12, 5), const Offset(12, 19), paint);
        canvas.drawLine(const Offset(5, 12), const Offset(19, 12), paint);

      case V3IconType.share:
        final path = Path()
          ..moveTo(4, 12)
          ..lineTo(4, 20)
          ..arcToPoint(const Offset(6, 22), radius: const Radius.circular(2), clockwise: false)
          ..lineTo(18, 22)
          ..arcToPoint(const Offset(20, 20), radius: const Radius.circular(2), clockwise: false)
          ..lineTo(20, 12)
          ..moveTo(16, 6)
          ..lineTo(12, 2)
          ..lineTo(8, 6)
          ..moveTo(12, 2)
          ..lineTo(12, 15);
        canvas.drawPath(path, paint);

      case V3IconType.navHome:
        final path = Path()
          ..moveTo(3, 10)
          ..lineTo(12, 3)
          ..lineTo(21, 10)
          ..lineTo(21, 20)
          ..arcToPoint(const Offset(19, 22), radius: const Radius.circular(2))
          ..lineTo(5, 22)
          ..arcToPoint(const Offset(3, 20), radius: const Radius.circular(2))
          ..close();
        canvas.drawPath(path, paint);
        final door = Path()
          ..moveTo(9, 22)
          ..lineTo(9, 13)
          ..lineTo(15, 13)
          ..lineTo(15, 22);
        canvas.drawPath(door, paint);

      case V3IconType.navModels:
        canvas.drawLine(const Offset(18, 20), const Offset(18, 10), paint);
        canvas.drawLine(const Offset(12, 20), const Offset(12, 4), paint);
        canvas.drawLine(const Offset(6, 20), const Offset(6, 14), paint);

      case V3IconType.navHistory:
        final arc = Path()
          ..moveTo(3, 12)
          ..arcTo(
            Rect.fromCircle(center: const Offset(12, 12), radius: 9),
            math.pi,
            math.pi * 1.65,
            false,
          );
        canvas.drawPath(arc, paint);
        final arrow = Path()
          ..moveTo(3, 7)
          ..lineTo(3, 12)
          ..lineTo(8, 12);
        canvas.drawPath(arrow, paint);
        final hands = Path()
          ..moveTo(12, 7)
          ..lineTo(12, 12)
          ..lineTo(15.5, 14);
        canvas.drawPath(hands, paint);

      case V3IconType.navSettings:
        // Three horizontal sliders matching HTML Sliders icon
        canvas.drawLine(const Offset(4, 21), const Offset(4, 14), paint);
        canvas.drawLine(const Offset(4, 10), const Offset(4, 3), paint);
        canvas.drawLine(const Offset(12, 21), const Offset(12, 12), paint);
        canvas.drawLine(const Offset(12, 8), const Offset(12, 3), paint);
        canvas.drawLine(const Offset(20, 21), const Offset(20, 16), paint);
        canvas.drawLine(const Offset(20, 12), const Offset(20, 3), paint);
        canvas.drawLine(const Offset(1, 14), const Offset(7, 14), paint);
        canvas.drawLine(const Offset(9, 8), const Offset(15, 8), paint);
        canvas.drawLine(const Offset(17, 16), const Offset(23, 16), paint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _V3IconPainter oldDelegate) {
    return oldDelegate.type != type ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
