import 'package:flutter/material.dart';

/// Raw brand colours. Widgets use [ColorScheme] / [MarketColors], never these
/// directly, so light/dark stay consistent.
abstract final class AppPalette {
  static const brand = Color(0xFF7B61FF);
  static const brandDeep = Color(0xFF4F3BD9);
  static const accent = Color(0xFFF5B941);
  static const cyan = Color(0xFF3EC6FF);

  // Dark surfaces (layered, near-black with a cool tint).
  static const darkBackground = Color(0xFF0B0C10);
  static const darkSurface = Color(0xFF121419);
  static const darkContainer = Color(0xFF181B22);
  static const darkContainerHigh = Color(0xFF1F232C);
  static const darkOutline = Color(0xFF2A2F3A);

  // Light surfaces.
  static const lightBackground = Color(0xFFF6F7FB);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightContainer = Color(0xFFF0F2F7);
  static const lightContainerHigh = Color(0xFFE8EBF2);
  static const lightOutline = Color(0xFFE0E4EE);

  static const upDark = Color(0xFF16C784);
  static const downDark = Color(0xFFEA3943);
  static const upLight = Color(0xFF0E9F6E);
  static const downLight = Color(0xFFD92D3A);

  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [brand, cyan],
  );

  /// Distinct, accessible colours for chart series (allocation donut).
  static const series = <Color>[
    Color(0xFF7B61FF),
    Color(0xFF3EC6FF),
    Color(0xFFF5B941),
    Color(0xFF16C784),
    Color(0xFFFF7A59),
    Color(0xFFE85BC8),
    Color(0xFF8BD450),
    Color(0xFF9AA3B2),
  ];
}
