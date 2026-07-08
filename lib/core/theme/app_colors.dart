import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary palette
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryLight = Color(0xFF9D97FF);
  static const Color primaryDark = Color(0xFF4A42DB);

  // Secondary / Accent
  static const Color secondary = Color(0xFF00D2FF);
  static const Color secondaryLight = Color(0xFF6EEBFF);
  static const Color secondaryDark = Color(0xFF009DC8);

  // Neutral
  static const Color background = Color(0xFFF8F9FD);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1E1E2E);
  static const Color backgroundDark = Color(0xFF121220);
  static const Color cardDark = Color(0xFF252540);

  // Text
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textHint = Color(0xFF9CA3AF);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textPrimaryDark = Color(0xFFE8E8F0);
  static const Color textSecondaryDark = Color(0xFF9CA3AF);

  // Status colors — order status mapping
  static const Color pending = Color(0xFFF59E0B);        // amber/orange
  static const Color processing = Color(0xFF3B82F6);     // blue
  static const Color shipped = Color(0xFF8B5CF6);        // purple
  static const Color delivered = Color(0xFF10B981);      // green
  static const Color cancelled = Color(0xFFEF4444);      // red

  // UI
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);
  static const Color divider = Color(0xFFE5E7EB);
  static const Color dividerDark = Color(0xFF374151);
  static const Color shimmerBase = Color(0xFFE0E0E0);
  static const Color shimmerHighlight = Color(0xFFF5F5F5);
  static const Color shimmerBaseDark = Color(0xFF2D2D44);
  static const Color shimmerHighlightDark = Color(0xFF3D3D5C);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, Color(0xFF8B5CF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF1E1E2E), Color(0xFF252540)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Star rating
  static const Color starFilled = Color(0xFFFBBF24);
  static const Color starEmpty = Color(0xFFD1D5DB);
}
