import 'package:flutter/material.dart';

/// Centralized color palette for the PlayPal design system.
///
/// All colors are defined here and referenced throughout the app.
/// No hard-coded color literals should appear in individual widgets.
class AppColors {
  AppColors._();

  // Primary — Teal green
  static const Color primary = Color(0xFF00B5A3);
  static const Color primaryDark = Color(0xFF008F80);
  static const Color primaryLight = Color(0xFFE0F7F5);

  // Secondary — Amber yellow
  static const Color secondary = Color(0xFFFFCC00);
  static const Color secondaryDark = Color(0xFFE6B800);
  static const Color secondaryLight = Color(0xFFFFF9E0);

  // Backgrounds
  static const Color background = Color(0xFFFAFAFA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSecondary = Color(0xFFF5F5F5);

  // Text
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textHint = Color(0xFFBDBDBD);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnSecondary = Color(0xFF1A1A1A);

  // Borders
  static const Color border = Color(0xFFE0E0E0);
  static const Color borderFocused = Color(0xFF00B5A3);

  // Status colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFE53935);
  static const Color info = Color(0xFF2196F3);

  // Card badge colors
  static const Color badgePopular = Color(0xFF00B5A3);
  static const Color badgeTrending = Color(0xFFFF6B35);
  static const Color badgeNew = Color(0xFF4CAF50);

  // Misc
  static const Color starRating = Color(0xFFFFCC00);
  static const Color divider = Color(0xFFF0F0F0);
  static const Color shadow = Color(0x1A000000);
  static const Color overlay = Color(0x80000000);
}
