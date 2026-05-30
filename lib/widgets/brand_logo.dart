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
    final awning = Paint()..color = Colors.white.withValues(alpha: 0.95);
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.12, h * 0.32)
        ..lineTo(w * 0.88, h * 0.32)
        ..lineTo(w * 0.82, h * 0.48)
        ..lineTo(w * 0.18, h * 0.48)
        ..close(),
      awning,
    );
    final stripe = Paint()..color = Colors.white.withValues(alpha: 0.35);
    for (var i = 0; i < 4; i++) {
      final x = w * (0.22 + i * 0.16);
      canvas.drawRect(Rect.fromLTWH(x, h * 0.47, w * 0.09, h * 0.06), stripe);
    }
    final ear = Paint()..color = const Color(0xFF1A1A1A);
    canvas.drawCircle(Offset(w * 0.32, h * 0.34), w * 0.08, ear);
    canvas.drawCircle(Offset(w * 0.68, h * 0.34), w * 0.08, ear);
    final face = Paint()..color = Colors.white;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.66), width: w * 0.4, height: h * 0.34),
      face,
    );
    final eye = Paint()..color = const Color(0xFF1A1A1A);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.38, h * 0.62), width: w * 0.09, height: h * 0.1),
      eye,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.62, h * 0.62), width: w * 0.09, height: h * 0.1),
      eye,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.74), width: w * 0.12, height: h * 0.08),
      eye,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
