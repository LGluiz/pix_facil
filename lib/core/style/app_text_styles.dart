import 'package:flutter/material.dart';

/// Hierarquia tipográfica baseada na família Inter com destaque monetário.
class AppTextStyles {
  AppTextStyles._();

  static const String fontFamily = 'Inter';
  static const List<String> fontFamilyFallback = <String>[
    'SF Pro Text',
    'Roboto',
    'sans-serif',
  ];

  static TextStyle _base({
    required double fontSize,
    required FontWeight fontWeight,
    double? height,
    double? letterSpacing,
    Color? color,
    List<FontFeature>? fontFeatures,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
      fontFeatures: fontFeatures,
    );
  }

  static TextStyle moneyHero({Color? color}) => _base(
    fontSize: 40,
    fontWeight: FontWeight.w800,
    height: 1.1,
    letterSpacing: -1.0,
    color: color,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle moneyLarge({Color? color}) => _base(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.15,
    letterSpacing: -0.6,
    color: color,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle moneyMedium({Color? color}) => _base(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.2,
    color: color,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle titleLarge({Color? color}) => _base(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.25,
    letterSpacing: -0.3,
    color: color,
  );

  static TextStyle titleMedium({Color? color}) => _base(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: -0.2,
    color: color,
  );

  static TextStyle titleSmall({Color? color}) => _base(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.35,
    color: color,
  );

  static TextStyle body({Color? color}) => _base(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: color,
  );

  static TextStyle bodyMedium({Color? color}) => _base(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: color,
  );

  static TextStyle caption({Color? color}) => _base(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.35,
    letterSpacing: 0.1,
    color: color,
  );

  static TextStyle overline({Color? color}) => _base(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: 0.9,
    color: color,
  );

  static TextStyle button({Color? color}) => _base(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 0.2,
    color: color,
  );

  static TextStyle mono({Color? color}) => TextStyle(
    fontFamily: 'monospace',
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: color,
  );
}
