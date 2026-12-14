import 'package:flutter/material.dart';

/// Centralized color palette for AURA's premium dark theme.
/// Uses a deep space background with a violet -> cyan gradient accent,
/// giving the app its signature "intelligent assistant" glow.
class AppColors {
  AppColors._();

  // Base surfaces
  static const Color background = Color(0xFF0B0B14);
  static const Color surface = Color(0xFF15151F);
  static const Color surfaceElevated = Color(0xFF1E1E2B);
  static const Color glassFill = Color(0x1AFFFFFF);
  static const Color glassBorder = Color(0x33FFFFFF);

  // Brand gradient
  static const Color primaryStart = Color(0xFF7C4DFF);
  static const Color primaryEnd = Color(0xFF00E5FF);
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryStart, primaryEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Text
  static const Color textPrimary = Color(0xFFF5F5FA);
  static const Color textSecondary = Color(0xFFA0A0B8);
  static const Color textMuted = Color(0xFF6E6E85);

  // Semantic
  static const Color success = Color(0xFF35D28A);
  static const Color warning = Color(0xFFFFB020);
  static const Color error = Color(0xFFFF5C7A);
  static const Color info = Color(0xFF4DA1FF);

  // Chat bubbles
  static const Color userBubble = Color(0xFF3A2E63);
  static const Color aiBubble = Color(0xFF181826);
}
