import 'package:flutter/material.dart';

/// Design tokens from design/css/design-system.css
abstract final class AppColors {
  static const teal = Color(0xFF0437F2);
  static const tealMid = Color(0xFF032CD8);
  static const tealDark = Color(0xFF011AA7);
  static const navy = Color(0xFF0F172A);

  static const bgTop = Colors.white;
  static const bgMid = Color(0xFFF8FAFC);
  static const bgSoft = Color(0xFFF1F5F9);
  static const bgBottom = Color(0xFFF8FAFC);

  static const surface = Colors.white;
  static const text = Color(0xFF0F172A);
  static const textMuted = Color(0xFF475569);
  static const textLight = Color(0xFF64748B);
  static const borderInput = Color(0xFFE2E8F0);
  static const primarySoft = Color(0x100437F2);
  static const danger = Color(0xFFEF4444);

  static const pageGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgTop, bgMid, bgSoft, bgBottom],
    stops: [0.0, 0.22, 0.58, 1.0],
  );

  static const buttonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFF0437F2),
      Color(0xFF1E50FF),
      Color(0xFF032CD8),
      Color(0xFF021B93),
    ],
    stops: [0.0, 0.38, 0.68, 1.0],
  );

  static const logoGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4C6FFF), Color(0xFF0437F2), Color(0xFF011AA7)],
    stops: [0.0, 0.5, 1.0],
  );

  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 30,
          offset: const Offset(0, 10),
        ),
      ];

  static List<BoxShadow> get modalShadow => [
        BoxShadow(
          color: const Color(0xFF0F172A).withValues(alpha: 0.14),
          blurRadius: 48,
          offset: const Offset(0, 16),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ];
}
