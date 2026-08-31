import 'package:flutter/material.dart';

class AiSparklesIcon extends StatelessWidget {
  const AiSparklesIcon({this.size = 24, this.filled = false, super.key});

  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final color =
        IconTheme.of(context).color ?? Theme.of(context).colorScheme.primary;
    return Semantics(
      image: true,
      label: '小万',
      child: CustomPaint(
        size: Size.square(size),
        painter: _AiSparklesPainter(color: color, filled: filled),
      ),
    );
  }
}

class _AiSparklesPainter extends CustomPainter {
  const _AiSparklesPainter({required this.color, required this.filled});

  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = size.width * 0.075
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      _sparklePath(
        center: Offset(size.width * 0.43, size.height * 0.46),
        horizontalRadius: size.width * 0.26,
        verticalRadius: size.height * 0.34,
      ),
      paint,
    );
    canvas.drawPath(
      _sparklePath(
        center: Offset(size.width * 0.78, size.height * 0.22),
        horizontalRadius: size.width * 0.1,
        verticalRadius: size.height * 0.13,
      ),
      paint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.78, size.height * 0.74),
      size.width * 0.045,
      Paint()..color = color,
    );
  }

  Path _sparklePath({
    required Offset center,
    required double horizontalRadius,
    required double verticalRadius,
  }) {
    return Path()
      ..moveTo(center.dx, center.dy - verticalRadius)
      ..quadraticBezierTo(
        center.dx + horizontalRadius * 0.22,
        center.dy - verticalRadius * 0.18,
        center.dx + horizontalRadius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx + horizontalRadius * 0.22,
        center.dy + verticalRadius * 0.18,
        center.dx,
        center.dy + verticalRadius,
      )
      ..quadraticBezierTo(
        center.dx - horizontalRadius * 0.22,
        center.dy + verticalRadius * 0.18,
        center.dx - horizontalRadius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx - horizontalRadius * 0.22,
        center.dy - verticalRadius * 0.18,
        center.dx,
        center.dy - verticalRadius,
      )
      ..close();
  }

  @override
  bool shouldRepaint(_AiSparklesPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.filled != filled;
}
