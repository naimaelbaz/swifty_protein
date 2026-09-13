import 'dart:math' as math;
import 'package:flutter/material.dart';

class AtomLogoWidget extends StatelessWidget {
  final Animation<double> animation;
  final double width;
  final double height;

  const AtomLogoWidget({
    super.key,
    required this.animation,
    this.width = 200,
    this.height = 200,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return CustomPaint(
          size: Size(width, height),
          painter: AtomLogoPainter(progress: animation.value),
        );
      },
    );
  }
}

class AtomLogoPainter extends CustomPainter {
  final double progress;

  AtomLogoPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    // Scaled coordinates based on the 200x200 viewBox from Figma
    final center = Offset(size.width / 2, size.height / 2);
    final scale = size.width / 200.0;

    final rx = 72.0 * scale;
    final ry = 24.0 * scale;
    final electronR = 7.0 * scale;
    final nucleusR = 18.0 * scale;
    final strokeWidth = 2.5 * scale;

    final rotations = [
      30.0 * math.pi / 180,
      150.0 * math.pi / 180,
      270.0 * math.pi / 180,
    ];


    const cyanColor = Color(0xFF00C8B1);
    const tealColor = Color(0xFF007A8E);
    const darkTeal = Color(0xFF005F6B);
    const lightCyan = Color(0xFF7FFFF0);


    final ringPaint = Paint()
      ..color = tealColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    for (var angle in rotations) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2),
        ringPaint,
      );
      canvas.restore();
    }

    canvas.drawCircle(
      center + Offset(2 * scale, 3 * scale),
      nucleusR,
      Paint()
        ..color = const Color(0xFF003D47).withOpacity(0.45)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3 * scale),
    );


    final nucleusPaint = Paint()
      ..shader = RadialGradient(
        colors: const [lightCyan, cyanColor, darkTeal],
        stops: const [0.0, 0.45, 1.0],
        center: const Alignment(-0.3, -0.4),
      ).createShader(Rect.fromCircle(center: center, radius: nucleusR));

    canvas.drawCircle(center, nucleusR, nucleusPaint);


    canvas.drawOval(
      Rect.fromCenter(
        center: center - Offset(5 * scale, 7 * scale),
        width: 12 * scale,
        height: 8 * scale,
      ),
      Paint()..color = Colors.white.withOpacity(0.35),
    );


    for (int i = 0; i < rotations.length; i++) {
      final ringAngle = rotations[i];

      // Dynamic parametric angle along ellipse t = progress * 2*PI + offset
      final t = (progress * 2 * math.pi) + (i * 2 * math.pi / 3);

      // Ellipse parametric position before rotation
      final localX = rx * math.cos(t);
      final localY = ry * math.sin(t);

      // Rotate around nucleus center
      final rotatedX = center.dx + (localX * math.cos(ringAngle) - localY * math.sin(ringAngle));
      final rotatedY = center.dy + (localX * math.sin(ringAngle) + localY * math.cos(ringAngle));
      final electronPos = Offset(rotatedX, rotatedY);

      // Electron Drop Shadow
      canvas.drawCircle(
        electronPos + Offset(1.5 * scale, 2 * scale),
        electronR,
        Paint()
          ..color = const Color(0xFF003D47).withOpacity(0.4)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2 * scale),
      );

      // Electron Radial Gradient
      final electronPaint = Paint()
        ..shader = RadialGradient(
          colors: const [lightCyan, cyanColor, darkTeal],
          stops: const [0.0, 0.45, 1.0],
          center: const Alignment(-0.3, -0.4),
        ).createShader(Rect.fromCircle(center: electronPos, radius: electronR));

      canvas.drawCircle(electronPos, electronR, electronPaint);
    }
  }

  @override
  bool shouldRepaint(covariant AtomLogoPainter oldDelegate) =>
      oldDelegate.progress != progress;
}