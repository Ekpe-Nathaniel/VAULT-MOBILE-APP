import 'package:flutter/material.dart';

/// Vault Logo Painter
/// Draws the VAULT shield logo programmatically
class VaultLogoPainter extends CustomPainter {
  final Color primaryColor;
  final Color accentColor;

  VaultLogoPainter({
    this.primaryColor = const Color(0xFF1E3A6D),
    this.accentColor = const Color(0xFFFFFFFF),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final scale = size.width / 200; // Base size is 200x200

    // Draw shield body (dark navy)
    paint.color = primaryColor;

    // Left half of shield
    final leftPath = Path()
      ..moveTo(centerX, centerY - 70 * scale)
      ..lineTo(centerX, centerY + 70 * scale)
      ..cubicTo(
        centerX - 30 * scale,
        centerY + 60 * scale,
        centerX - 40 * scale,
        centerY + 40 * scale,
        centerX - 40 * scale,
        centerY + 10 * scale,
      )
      ..lineTo(centerX - 40 * scale, centerY - 20 * scale)
      ..cubicTo(
        centerX - 40 * scale,
        centerY - 30 * scale,
        centerX - 20 * scale,
        centerY - 50 * scale,
        centerX,
        centerY - 70 * scale,
      )
      ..close();

    canvas.drawPath(leftPath, paint);

    // Right half of shield
    final rightPath = Path()
      ..moveTo(centerX, centerY - 70 * scale)
      ..lineTo(centerX, centerY + 70 * scale)
      ..cubicTo(
        centerX + 30 * scale,
        centerY + 60 * scale,
        centerX + 40 * scale,
        centerY + 40 * scale,
        centerX + 40 * scale,
        centerY + 10 * scale,
      )
      ..lineTo(centerX + 40 * scale, centerY - 20 * scale)
      ..cubicTo(
        centerX + 40 * scale,
        centerY - 30 * scale,
        centerX + 20 * scale,
        centerY - 50 * scale,
        centerX,
        centerY - 70 * scale,
      )
      ..close();

    canvas.drawPath(rightPath, paint);

    // Draw white accents
    paint.color = accentColor;

    // Top-right white quarter
    final topRightPath = Path()
      ..moveTo(centerX, centerY - 70 * scale)
      ..lineTo(centerX, centerY - 20 * scale)
      ..lineTo(centerX + 30 * scale, centerY - 20 * scale)
      ..cubicTo(
        centerX + 30 * scale,
        centerY - 45 * scale,
        centerX + 20 * scale,
        centerY - 60 * scale,
        centerX,
        centerY - 70 * scale,
      )
      ..close();

    canvas.drawPath(topRightPath, paint);

    // Bottom-left white quarter
    final bottomLeftPath = Path()
      ..moveTo(centerX, centerY - 20 * scale)
      ..lineTo(centerX - 30 * scale, centerY - 20 * scale)
      ..lineTo(centerX, centerY + 30 * scale)
      ..close();

    canvas.drawPath(bottomLeftPath, paint);

    // Draw lock icon in center
    _drawLock(canvas, centerX, centerY + 20 * scale, 15 * scale, paint);
  }

  /// Draw lock icon
  void _drawLock(
    Canvas canvas,
    double centerX,
    double centerY,
    double size,
    Paint paint,
  ) {
    // Lock body
    paint.color = accentColor;
    canvas.drawRRect(
      RRect.fromLTRBR(
        centerX - size,
        centerY - size / 3,
        centerX + size,
        centerY + size,
        Radius.circular(size / 5),
      ),
      paint,
    );

    // Lock shackle (curved top)
    final shackleWidth = 3.0;
    paint.color = primaryColor;
    paint.strokeWidth = shackleWidth;
    paint.style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(centerX - size + shackleWidth, centerY - size / 3)
      ..cubicTo(
        centerX - size + shackleWidth,
        centerY - size - 5,
        centerX + size - shackleWidth,
        centerY - size - 5,
        centerX + size - shackleWidth,
        centerY - size / 3,
      );

    canvas.drawPath(path, paint);

    // Lock keyhole
    paint.style = PaintingStyle.fill;
    paint.color = primaryColor;
    canvas.drawCircle(Offset(centerX, centerY + size / 3), size / 6, paint);
  }

  @override
  bool shouldRepaint(VaultLogoPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor;
  }
}
