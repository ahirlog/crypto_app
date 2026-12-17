import 'package:crypto_app/core/motion/motion.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/theme/app_typography.dart';
import 'package:crypto_app/core/utils/formatters.dart';
import 'package:flutter/material.dart';

/// Percent-change pill. Colour and arrow animate when the sign flips.
class ChangeBadge extends StatelessWidget {
  const ChangeBadge({required this.percent, this.filled = true, this.dense = false, this.style, super.key});

  final double? percent;
  final bool filled;
  final bool dense;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final market = context.market;
    final p = percent;
    final color = market.forChange(p);
    final duration = Motion.duration(context, AppDurations.medium);
    final textStyle = (style ?? (dense ? context.text.labelSmall : context.text.labelMedium))!.tabular;
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: color),
      duration: duration,
      builder: (context, c, _) => AnimatedContainer(
        duration: duration,
        padding: filled ? EdgeInsets.symmetric(horizontal: dense ? 6 : 8, vertical: dense ? 2 : 4) : EdgeInsets.zero,
        decoration: BoxDecoration(
          color: filled ? market.containerFor(p) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (p != null && p != 0)
              AnimatedRotation(
                turns: p > 0 ? 0 : 0.5,
                duration: duration,
                curve: AppCurves.overshoot,
                child: Icon(Icons.arrow_drop_up_rounded, size: dense ? 16 : 18, color: c),
              ),
            Text(Formatters.percent(p?.abs(), signed: false), style: textStyle.copyWith(color: c)),
          ],
        ),
      ),
    );
  }
}
