import 'package:flutter/material.dart';

abstract final class AppTypography {
  static const fontFamily = 'Inter';

  static TextTheme textTheme(Color onSurface, Color muted) {
    TextStyle s(double size, FontWeight w, {double? height, double spacing = 0, Color? color}) => TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: w,
      height: height,
      letterSpacing: spacing,
      color: color ?? onSurface,
    );
    return TextTheme(
      displayLarge: s(44, FontWeight.w800, height: 1.1, spacing: -1.2),
      displayMedium: s(36, FontWeight.w800, height: 1.1, spacing: -1),
      displaySmall: s(30, FontWeight.w700, height: 1.15, spacing: -0.8),
      headlineLarge: s(28, FontWeight.w700, spacing: -0.6),
      headlineMedium: s(24, FontWeight.w700, spacing: -0.4),
      headlineSmall: s(20, FontWeight.w700, spacing: -0.3),
      titleLarge: s(18, FontWeight.w700, spacing: -0.2),
      titleMedium: s(16, FontWeight.w600, spacing: -0.1),
      titleSmall: s(14, FontWeight.w600),
      bodyLarge: s(16, FontWeight.w400, height: 1.45),
      bodyMedium: s(14, FontWeight.w400, height: 1.45),
      bodySmall: s(12, FontWeight.w400, height: 1.35, color: muted),
      labelLarge: s(14, FontWeight.w600),
      labelMedium: s(12, FontWeight.w600, spacing: 0.1),
      labelSmall: s(11, FontWeight.w500, spacing: 0.2, color: muted),
    );
  }
}

extension NumericTextStyle on TextStyle {
  /// Fixed-width digits so ticking prices don't jitter horizontally.
  TextStyle get tabular => copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
