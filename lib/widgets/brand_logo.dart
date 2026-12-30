import 'package:flutter/material.dart';

/// GreenPay logo: a rounded triangle mark plus wordmark.
class BrandLogo extends StatelessWidget {
  final double size;
  final Color color;

  const BrandLogo({super.key, this.size = 40, this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: Size(size * 1.1, size),
          painter: _TrianglePainter(color),
        ),
        SizedBox(width: size * 0.25),
        Text(
          'GreenPay',
          style: TextStyle(
            color: color,
            fontSize: size * 0.8,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}

class _TrianglePainter extends CustomPainter {
  final Color color;
  _TrianglePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.height * 0.16
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(size.width / 2, size.height * 0.12)
      ..lineTo(size.width * 0.94, size.height * 0.88)
      ..lineTo(size.width * 0.06, size.height * 0.88)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TrianglePainter oldDelegate) =>
      oldDelegate.color != color;
}
