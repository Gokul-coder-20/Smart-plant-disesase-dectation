import 'package:flutter/material.dart';

/// Curated color palette for the Smart Plant Doctor app.
class AppColors {
  AppColors._();

  // ── Primary Green Palette ──
  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color primaryGreenLight = Color(0xFF4CAF50);
  static const Color primaryGreenDark = Color(0xFF1B5E20);

  // ── Accent ──
  static const Color accentAmber = Color(0xFFFF8F00);
  static const Color accentTeal = Color(0xFF00897B);

  // ── Surface / Background (Light) ──
  static const Color lightBackground = Color(0xFFF5F9F0);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);

  // ── Surface / Background (Dark) ──
  static const Color darkBackground = Color(0xFF0F1A0F);
  static const Color darkSurface = Color(0xFF1A2E1A);
  static const Color darkCard = Color(0xFF243524);

  // ── Text ──
  static const Color textDark = Color(0xFF1B1F1B);
  static const Color textMedium = Color(0xFF4A5D4A);
  static const Color textLight = Color(0xFF8A9F8A);
  static const Color textOnDark = Color(0xFFE8F5E9);
  static const Color textOnDarkMedium = Color(0xFFAED581);

  // ── Status ──
  static const Color success = Color(0xFF43A047);
  static const Color warning = Color(0xFFFFA726);
  static const Color error = Color(0xFFE53935);
  static const Color info = Color(0xFF29B6F6);

  // ── Gradients ──
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF2E7D32), Color(0xFF66BB6A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient headerGradient = LinearGradient(
    colors: [Color(0xFF1B5E20), Color(0xFF388E3C), Color(0xFF43A047)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
