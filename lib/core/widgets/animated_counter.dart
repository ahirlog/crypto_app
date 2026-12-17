import 'package:crypto_app/core/motion/motion.dart';
import 'package:crypto_app/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

/// Counts smoothly from the previous value to [value].
class AnimatedCounter extends StatelessWidget {
  const AnimatedCounter({
    required this.value,
    required this.format,
    this.style,
    this.duration = const Duration(milliseconds: 900),
    super.key,
  });

  final double value;
  final String Function(double) format;
  final TextStyle? style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: Motion.duration(context, duration),
      curve: AppCurves.emphasized,
      builder: (context, v, _) =>
          Text(format(v), style: (style ?? DefaultTextStyle.of(context).style).tabular, semanticsLabel: format(value)),
    );
  }
}
