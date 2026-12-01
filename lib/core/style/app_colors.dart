import 'package:flutter/material.dart';

/// Paleta oficial do Design System Pix Fácil (Verde Esmeralda).
class AppColors {
  AppColors._();

  // Brand Core
  static const Color primary = Color(0xFF16A36A);
  static const Color primaryDark = Color(0xFF0D8051);
  static const Color primaryBright = Color(0xFF22C581);
  static const Color secondary = Color(0xFF193B2E);
  static const Color accent = Color(0xFFA3E6C1);

  // Light Mode Surfaces & Text
  static const Color backgroundLight = Color(0xFFF6F8F7);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceVariantLight = Color(0xFFEDF3F0);
  static const Color borderLight = Color(0xFFDCE5E0);
  static const Color textPrimaryLight = Color(0xFF101F18);
  static const Color textSecondaryLight = Color(0xFF4F6359);
  static const Color textMutedLight = Color(0xFF7B8E85);

  // Dark Mode Surfaces & Text
  static const Color backgroundDark = Color(0xFF101713);
  static const Color surfaceDark = Color(0xFF1A241E);
  static const Color surfaceVariantDark = Color(0xFF233129);
  static const Color borderDark = Color(0xFF2B3B32);
  static const Color textPrimaryDark = Color(0xFFF2F7F4);
  static const Color textSecondaryDark = Color(0xFFA8BEB2);
  static const Color textMutedDark = Color(0xFF748B7F);

  // Semantic Status Colors
  static const Color success = Color(0xFF16A36A);
  static const Color successLightBg = Color(0xFFE6F7EF);
  static const Color successDarkBg = Color(0xFF143527);

  static const Color warning = Color(0xFFD97706);
  static const Color warningBright = Color(0xFFF59E0B);
  static const Color warningLightBg = Color(0xFFFEF3C7);
  static const Color warningDarkBg = Color(0xFF3A2910);

  static const Color error = Color(0xFFDC2626);
  static const Color errorBright = Color(0xFFF87171);
  static const Color errorLightBg = Color(0xFFFEE2E2);
  static const Color errorDarkBg = Color(0xFF3B181A);
}
