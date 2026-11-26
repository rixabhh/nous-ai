import 'package:flutter/material.dart';

/// The compact Nous product mark.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: const _NousMarkPainter(),
    );
  }
}

class _NousMarkPainter extends CustomPainter {
  const _NousMarkPainter();

  static const _background = Color(0xFF0D0D0F);

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(side * 0.22)),
      Paint()..color = _background,
    );

    final mark = Path()
      ..moveTo(size.width * 0.31, size.height * 0.72)
      ..lineTo(size.width * 0.31, size.height * 0.28)
      ..lineTo(size.width * 0.69, size.height * 0.72)
      ..lineTo(size.width * 0.69, size.height * 0.28);

    canvas.drawPath(
      mark,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = side * 0.095
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _NousMarkPainter oldDelegate) => false;
}
