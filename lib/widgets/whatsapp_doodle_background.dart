import 'package:flutter/material.dart';

/// A custom painter that draws WhatsApp-style doodle icons as a tiled background.
class WhatsAppDoodlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1A2C1A).withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    const double spacing = 55.0;
    const double iconSize = 18.0;

    for (double y = 10; y < size.height; y += spacing) {
      for (double x = 10; x < size.width; x += spacing) {
        // Offset every other row
        final offsetX = (y ~/ spacing).isOdd ? spacing / 2 : 0.0;
        final px = x + offsetX;
        if (px >= size.width) continue;

        final iconIndex = ((px + y * 7).toInt()) % 12;
        _drawIcon(canvas, paint, Offset(px, y), iconSize, iconIndex);
      }
    }
  }

  void _drawIcon(Canvas canvas, Paint paint, Offset center, double size, int index) {
    final half = size / 2;
    switch (index) {
      case 0: // Phone
        final rect = RRect.fromRectAndRadius(
          Rect.fromCenter(center: center, width: size * 0.6, height: size * 0.9),
          const Radius.circular(3),
        );
        canvas.drawRRect(rect, paint);
        canvas.drawCircle(center.translate(0, size * 0.25), 2, paint);
        break;
      case 1: // Clock
        canvas.drawCircle(center, half * 0.7, paint);
        canvas.drawLine(center, center.translate(0, -half * 0.4), paint);
        canvas.drawLine(center, center.translate(half * 0.3, 0), paint);
        break;
      case 2: // Camera
        final body = RRect.fromRectAndRadius(
          Rect.fromCenter(center: center.translate(0, 2), width: size * 0.9, height: size * 0.6),
          const Radius.circular(2),
        );
        canvas.drawRRect(body, paint);
        canvas.drawCircle(center.translate(0, 2), half * 0.25, paint);
        // Flash bump
        final path = Path()
          ..moveTo(center.dx - 4, center.dy - size * 0.2)
          ..lineTo(center.dx - 2, center.dy - size * 0.35)
          ..lineTo(center.dx + 2, center.dy - size * 0.35)
          ..lineTo(center.dx + 4, center.dy - size * 0.2);
        canvas.drawPath(path, paint);
        break;
      case 3: // Music note
        canvas.drawCircle(center.translate(-2, half * 0.3), 3, paint);
        canvas.drawLine(
          center.translate(-2 + 3, half * 0.3),
          center.translate(-2 + 3, -half * 0.6),
          paint,
        );
        // Flag on the note
        final flag = Path()
          ..moveTo(center.dx - 2 + 3, center.dy - half * 0.6)
          ..lineTo(center.dx + 6, center.dy - half * 0.4)
          ..lineTo(center.dx - 2 + 3, center.dy - half * 0.2);
        canvas.drawPath(flag, paint);
        break;
      case 4: // Heart
        final heartPath = Path();
        final cx = center.dx;
        final cy = center.dy;
        heartPath.moveTo(cx, cy + half * 0.5);
        heartPath.cubicTo(
          cx - half, cy, cx - half, cy - half * 0.6, cx, cy - half * 0.3,
        );
        heartPath.cubicTo(
          cx + half, cy - half * 0.6, cx + half, cy, cx, cy + half * 0.5,
        );
        canvas.drawPath(heartPath, paint);
        break;
      case 5: // Star
        final starPath = Path();
        for (int i = 0; i < 5; i++) {
          final angle = (i * 144 - 90) * 3.14159 / 180;
          final px = center.dx + half * 0.6 * _cos(angle);
          final py = center.dy + half * 0.6 * _sin(angle);
          if (i == 0) {
            starPath.moveTo(px, py);
          } else {
            starPath.lineTo(px, py);
          }
        }
        starPath.close();
        canvas.drawPath(starPath, paint);
        break;
      case 6: // Chat bubble
        final bubbleRect = RRect.fromRectAndRadius(
          Rect.fromCenter(center: center, width: size * 0.8, height: size * 0.6),
          const Radius.circular(4),
        );
        canvas.drawRRect(bubbleRect, paint);
        // Tail
        final tail = Path()
          ..moveTo(center.dx + size * 0.2, center.dy + size * 0.15)
          ..lineTo(center.dx + size * 0.4, center.dy + size * 0.35)
          ..lineTo(center.dx + size * 0.1, center.dy + size * 0.25);
        canvas.drawPath(tail, paint);
        break;
      case 7: // Smiley
        canvas.drawCircle(center, half * 0.7, paint);
        // Eyes
        canvas.drawCircle(center.translate(-half * 0.25, -half * 0.15), 1.2, paint..style = PaintingStyle.fill);
        canvas.drawCircle(center.translate(half * 0.25, -half * 0.15), 1.2, paint..style = PaintingStyle.fill);
        paint.style = PaintingStyle.stroke;
        // Smile arc
        final smileRect = Rect.fromCenter(
          center: center.translate(0, half * 0.05),
          width: half * 0.7,
          height: half * 0.5,
        );
        canvas.drawArc(smileRect, 0.2, 2.7, false, paint);
        break;
      case 8: // Envelope / mail
        final envRect = Rect.fromCenter(center: center, width: size * 0.8, height: size * 0.55);
        canvas.drawRect(envRect, paint);
        canvas.drawLine(envRect.topLeft, envRect.center, paint);
        canvas.drawLine(envRect.topRight, envRect.center, paint);
        break;
      case 9: // Location pin
        final pinPath = Path()
          ..moveTo(center.dx, center.dy + half * 0.6)
          ..quadraticBezierTo(center.dx - half * 0.7, center.dy - half * 0.1, center.dx, center.dy - half * 0.7)
          ..quadraticBezierTo(center.dx + half * 0.7, center.dy - half * 0.1, center.dx, center.dy + half * 0.6);
        canvas.drawPath(pinPath, paint);
        canvas.drawCircle(center.translate(0, -half * 0.2), 2, paint);
        break;
      case 10: // Lock
        final lockBody = Rect.fromCenter(
          center: center.translate(0, 2),
          width: size * 0.5,
          height: size * 0.4,
        );
        canvas.drawRect(lockBody, paint);
        final lockArc = Path()
          ..addArc(
            Rect.fromCenter(center: center.translate(0, -size * 0.05), width: size * 0.35, height: size * 0.35),
            3.14,
            3.14,
          );
        canvas.drawPath(lockArc, paint);
        break;
      case 11: // Paper plane
        final planePath = Path()
          ..moveTo(center.dx - half * 0.6, center.dy)
          ..lineTo(center.dx + half * 0.6, center.dy - half * 0.4)
          ..lineTo(center.dx, center.dy + half * 0.1)
          ..lineTo(center.dx + half * 0.6, center.dy - half * 0.4)
          ..moveTo(center.dx, center.dy + half * 0.1)
          ..lineTo(center.dx - half * 0.1, center.dy + half * 0.5);
        canvas.drawPath(planePath, paint);
        break;
    }
  }

  double _cos(double radians) => _cosApprox(radians);
  double _sin(double radians) => _sinApprox(radians);

  double _cosApprox(double x) {
    // Using dart:math would be cleaner but keeping it simple
    return _taylorCos(x);
  }

  double _sinApprox(double x) {
    return _taylorCos(x - 1.5708);
  }

  double _taylorCos(double x) {
    // Normalize x
    while (x > 3.14159) { x -= 6.28318; }
    while (x < -3.14159) { x += 6.28318; }
    final x2 = x * x;
    return 1 - x2 / 2 + x2 * x2 / 24 - x2 * x2 * x2 / 720;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// WhatsApp doodle background widget.
class WhatsAppDoodleBackground extends StatelessWidget {
  const WhatsAppDoodleBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: CustomPaint(
        painter: WhatsAppDoodlePainter(),
      ),
    );
  }
}
