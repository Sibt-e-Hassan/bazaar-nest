import 'package:flutter/material.dart';
import 'package:shop_pandaa/theme/app_colors.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 72, this.borderRadius = 20});

  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: AppColors.logoGradient,
        boxShadow: [
          BoxShadow(
            color: AppColors.tealDark.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: CustomPaint(painter: _PandaShopPainter()),
    );
  }
}

class _PandaShopPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Draw Shopping Bag Handle at the top (thick white stroke arc)
    final handlePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.065
      ..strokeCap = StrokeCap.round;

    final handlePath = Path()
      ..moveTo(w * 0.38, h * 0.42)
      ..cubicTo(w * 0.38, h * 0.20, w * 0.62, h * 0.20, w * 0.62, h * 0.42);
    canvas.drawPath(handlePath, handlePaint);

    // 2. Draw Deep Navy Panda Ears overlapping the bag top
    final earPaint = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.33, h * 0.38), w * 0.085, earPaint);
    canvas.drawCircle(Offset(w * 0.67, h * 0.38), w * 0.085, earPaint);

    // 3. Draw Shopping Bag Body (solid white shape)
    final bagPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
      
    final bagPath = Path()
      ..moveTo(w * 0.28, h * 0.40)
      ..lineTo(w * 0.72, h * 0.40)
      ..lineTo(w * 0.76, h * 0.76)
      ..quadraticBezierTo(w * 0.76, h * 0.82, w * 0.70, h * 0.82)
      ..lineTo(w * 0.30, h * 0.82)
      ..quadraticBezierTo(w * 0.24, h * 0.82, w * 0.24, h * 0.76)
      ..close();
    canvas.drawPath(bagPath, bagPaint);

    // 4. Draw Panda Face Details on the white bag (navy eye patches, nose, mouth)
    // Left eye patch (tilted oval)
    canvas.save();
    canvas.translate(w * 0.41, h * 0.59);
    canvas.rotate(0.25); // ~14 degrees
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: w * 0.08, height: h * 0.12),
      earPaint,
    );
    // Left pupil (white dot)
    final pupilPaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(w * 0.005, -h * 0.015), w * 0.022, pupilPaint);
    canvas.restore();

    // Right eye patch (tilted oval)
    canvas.save();
    canvas.translate(w * 0.59, h * 0.59);
    canvas.rotate(-0.25); // ~ -14 degrees
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: w * 0.08, height: h * 0.12),
      earPaint,
    );
    // Right pupil (white dot)
    canvas.drawCircle(Offset(-w * 0.005, -h * 0.015), w * 0.022, pupilPaint);
    canvas.restore();

    // Nose (small rounded triangle/oval in center)
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.50, h * 0.68), width: w * 0.065, height: h * 0.04),
      earPaint,
    );

    // Mouth smile
    final mouthPaint = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.016
      ..strokeCap = StrokeCap.round;
      
    final mouthPath = Path()
      ..moveTo(w * 0.45, h * 0.72)
      ..quadraticBezierTo(w * 0.475, h * 0.75, w * 0.50, h * 0.72)
      ..quadraticBezierTo(w * 0.525, h * 0.75, w * 0.55, h * 0.72);
    canvas.drawPath(mouthPath, mouthPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
