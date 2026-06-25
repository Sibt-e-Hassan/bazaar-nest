import 'package:flutter/material.dart';

/// BazaarNest design tokens — deep indigo + warm amber premium marketplace palette.
abstract final class AppColors {
  // ── Primary — Rich Indigo ──────────────────────────────────────────────────
  static const primary = Color(0xFF4F46E5);
  static const primaryDark = Color(0xFF3730A3);
  static const primaryLight = Color(0xFF818CF8);
  static const primarySoft = Color(0xFFEEF2FF);

  // ── Accent — Warm Amber ────────────────────────────────────────────────────
  static const amber = Color(0xFFF59E0B);
  static const amberDark = Color(0xFFD97706);
  static const amberLight = Color(0xFFFCD34D);
  static const amberSoft = Color(0xFFFFF8E7);

  // ── Backgrounds ────────────────────────────────────────────────────────────
  static const bgPage = Color(0xFFF5F7FF);
  static const bgTop = Color(0xFFFFFFFF);
  static const bgMid = Color(0xFFF8F7FF);
  static const bgBottom = Color(0xFFF5F7FF);

  // ── Surface ────────────────────────────────────────────────────────────────
  static const surface = Color(0xFFFFFFFF);
  static const surfaceElevated = Color(0xFFFAFAFF);

  // ── Text ───────────────────────────────────────────────────────────────────
  static const text = Color(0xFF111827);
  static const textMuted = Color(0xFF4B5563);
  static const textLight = Color(0xFF9CA3AF);
  static const textInverse = Colors.white;

  // ── Borders ────────────────────────────────────────────────────────────────
  static const border = Color(0xFFE5E7EB);
  static const borderInput = Color(0xFFDDD6FE);
  static const borderFocus = Color(0xFF4F46E5);

  // ── States ─────────────────────────────────────────────────────────────────
  static const danger = Color(0xFFEF4444);
  static const dangerSoft = Color(0xFFFEE2E2);
  static const success = Color(0xFF10B981);
  static const successSoft = Color(0xFFD1FAE5);

  // ── Gradients ─────────────────────────────────────────────────────────────
  static const pageGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgTop, bgMid, bgBottom],
    stops: [0.0, 0.4, 1.0],
  );

  static const buttonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF6366F1), Color(0xFF4F46E5), Color(0xFF3730A3)],
    stops: [0.0, 0.5, 1.0],
  );

  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED), Color(0xFFF59E0B)],
    stops: [0.0, 0.6, 1.0],
  );

  static const cardAccentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primarySoft, Color(0xFFE0E7FF)],
  );

  static const logoGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6366F1), Color(0xFF4F46E5), Color(0xFFF59E0B)],
    stops: [0.0, 0.55, 1.0],
  );

  // ── Image overlay for market banners ─────────────────────────────────────
  static const bannerOverlay = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xCC111827), Color(0x44111827), Colors.transparent],
    stops: [0.0, 0.5, 1.0],
  );

  static const bannerOverlayBottom = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.transparent, Color(0xCC111827)],
    stops: [0.4, 1.0],
  );

  // ── Shadows ───────────────────────────────────────────────────────────────
  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: const Color(0xFF4F46E5).withValues(alpha: 0.06),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get buttonShadow => [
        BoxShadow(
          color: const Color(0xFF4F46E5).withValues(alpha: 0.35),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get navShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.08),
          blurRadius: 24,
          offset: const Offset(0, -4),
        ),
      ];

  static List<BoxShadow> get modalShadow => [
        BoxShadow(
          color: const Color(0xFF111827).withValues(alpha: 0.15),
          blurRadius: 48,
          offset: const Offset(0, 16),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];
}
