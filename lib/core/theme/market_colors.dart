import 'package:crypto_app/core/theme/app_palette.dart';
import 'package:flutter/material.dart';

/// Semantic up/down colours as a [ThemeExtension] so theme switches lerp.
@immutable
class MarketColors extends ThemeExtension<MarketColors> {
  const MarketColors({
    required this.up,
    required this.down,
    required this.neutral,
    required this.upContainer,
    required this.downContainer,
  });

  factory MarketColors.of(Brightness b) {
    final dark = b == Brightness.dark;
    final up = dark ? AppPalette.upDark : AppPalette.upLight;
    final down = dark ? AppPalette.downDark : AppPalette.downLight;
    return MarketColors(
      up: up,
      down: down,
      neutral: dark ? const Color(0xFF8A93A6) : const Color(0xFF6B7385),
      upContainer: up.withValues(alpha: dark ? 0.16 : 0.12),
      downContainer: down.withValues(alpha: dark ? 0.16 : 0.12),
    );
  }

  final Color up;
  final Color down;
  final Color neutral;
  final Color upContainer;
  final Color downContainer;

  Color forChange(num? value) => value == null || value == 0 ? neutral : (value > 0 ? up : down);
  Color containerFor(num? value) =>
      value == null || value == 0 ? neutral.withValues(alpha: 0.14) : (value > 0 ? upContainer : downContainer);

  @override
  MarketColors copyWith({Color? up, Color? down, Color? neutral, Color? upContainer, Color? downContainer}) =>
      MarketColors(
        up: up ?? this.up,
        down: down ?? this.down,
        neutral: neutral ?? this.neutral,
        upContainer: upContainer ?? this.upContainer,
        downContainer: downContainer ?? this.downContainer,
      );

  @override
  MarketColors lerp(MarketColors? other, double t) {
    if (other == null) return this;
    return MarketColors(
      up: Color.lerp(up, other.up, t)!,
      down: Color.lerp(down, other.down, t)!,
      neutral: Color.lerp(neutral, other.neutral, t)!,
      upContainer: Color.lerp(upContainer, other.upContainer, t)!,
      downContainer: Color.lerp(downContainer, other.downContainer, t)!,
    );
  }
}
