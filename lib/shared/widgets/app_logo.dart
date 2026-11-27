import 'package:flutter/material.dart';

import '../../app/theme/astryx_tokens.dart';

/// The compact Nous product mark.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _NousMarkPainter(
        background: context.astryx.interactive,
        foreground: context.astryx.textPrimary,
        border: context.astryx.border,
      ),
    );
  }
}

class _NousMarkPainter extends CustomPainter {
  const _NousMarkPainter({
    required this.background,
    required this.foreground,
    required this.border,
  });

  final Color background;
  final Color foreground;
  final Color border;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(side * 0.22)),
      Paint()..color = background,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(side * 0.22)),
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    final mark = Path()
      ..moveTo(size.width * 0.31, size.height * 0.72)
      ..lineTo(size.width * 0.31, size.height * 0.28)
      ..lineTo(size.width * 0.69, size.height * 0.72)
      ..lineTo(size.width * 0.69, size.height * 0.28);

    canvas.drawPath(
      mark,
      Paint()
        ..color = foreground
        ..style = PaintingStyle.stroke
        ..strokeWidth = side * 0.095
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _NousMarkPainter oldDelegate) {
    return background != oldDelegate.background ||
        foreground != oldDelegate.foreground ||
        border != oldDelegate.border;
  }
}
