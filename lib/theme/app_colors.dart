import 'package:flutter/material.dart';

/// Design tokens from design/css/design-system.css
abstract final class AppColors {
  static const teal = Color(0xFF2D7A7B);
  static const tealMid = Color(0xFF1E5C5E);
  static const tealDark = Color(0xFF0D3D40);
  static const navy = Color(0xFF0F172A);

  static const bgTop = Color(0xFFA7D7D7);
  static const bgMid = Color(0xFFC5E4E4);
  static const bgSoft = Color(0xFFEBEAE6);
  static const bgBottom = Color(0xFFF9F9F7);

  static const surface = Color(0xFFFFFFFF);
  static const text = Color(0xFF2C3E3F);
  static const textMuted = Color(0xFF6B7B7C);
  static const textLight = Color(0xFF9AA8A9);
  static const borderInput = Color(0xFFD8E0E0);
  static const primarySoft = Color(0x242D7A7B);
  static const danger = Color(0xFF8B3A3A);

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
      Color(0xFF3D8B8C),
      Color(0xFF2D6A6B),
      Color(0xFF1A4548),
      Color(0xFF0F172A),
    ],
    stops: [0.0, 0.38, 0.68, 1.0],
  );

  static const logoGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A6B6E), Color(0xFF0D4548), Color(0xFF0A2830)],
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
