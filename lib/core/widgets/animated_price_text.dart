import 'package:crypto_app/core/motion/motion.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/theme/app_typography.dart';
import 'package:crypto_app/core/utils/formatters.dart';
import 'package:flutter/material.dart';

/// Price that reacts to updates:
/// * background flashes green/red and fades out,
/// * only the digits that changed roll vertically (odometer style),
/// * tabular figures keep width stable.
class AnimatedPriceText extends StatefulWidget {
  const AnimatedPriceText({required this.value, required this.currency, this.style, this.flash = true, super.key});

  final double value;
  final String currency;
  final TextStyle? style;
  final bool flash;

  @override
  State<AnimatedPriceText> createState() => _AnimatedPriceTextState();
}

class _AnimatedPriceTextState extends State<AnimatedPriceText> with SingleTickerProviderStateMixin {
  late final AnimationController _flash = AnimationController(vsync: this, duration: AppDurations.flash);
  int _direction = 0;

  @override
  void didUpdateWidget(AnimatedPriceText old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value && old.currency == widget.currency) {
      _direction = widget.value > old.value ? 1 : -1;
      if (widget.flash && !Motion.reduced(context)) _flash.forward(from: 0);
    } else if (old.currency != widget.currency) {
      _direction = 0;
    }
  }

  @override
  void dispose() {
    _flash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Formatters.price(widget.value, widget.currency);
    final style = (widget.style ?? context.text.titleSmall!).tabular;
    final reduced = Motion.reduced(context);
    final market = context.market;
    final flashColor = _direction >= 0 ? market.up : market.down;

    Widget digits(Color? color) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < text.length; i++)
          _RollingChar(
            // Key by position from the right so magnitude changes keep alignment.
            key: ValueKey(text.length - i),
            char: text[i],
            direction: _direction,
            style: style.copyWith(color: color),
            duration: reduced ? Duration.zero : AppDurations.medium,
          ),
      ],
    );

    return Semantics(
      label: text,
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _flash,
        builder: (context, _) {
          final t = Curves.easeOut.transform(_flash.value);
          final active = _flash.isAnimating;
          return DecoratedBox(
            decoration: BoxDecoration(
              color: active ? flashColor.withValues(alpha: 0.22 * (1 - t)) : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: digits(active ? Color.lerp(flashColor, style.color, t) : style.color),
            ),
          );
        },
      ),
    );
  }
}

class _RollingChar extends StatelessWidget {
  const _RollingChar({
    required this.char,
    required this.direction,
    required this.style,
    required this.duration,
    super.key,
  });

  final String char;
  final int direction;
  final TextStyle style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final from = direction >= 0 ? 0.7 : -0.7;
    return ClipRect(
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: AppCurves.standard,
        switchOutCurve: AppCurves.exit,
        layoutBuilder: (current, previous) => Stack(alignment: Alignment.center, children: [...previous, ?current]),
        transitionBuilder: (child, animation) {
          final incoming = child.key == ValueKey(char);
          final offset = Tween<Offset>(begin: Offset(0, incoming ? from : -from), end: Offset.zero).animate(animation);
          return SlideTransition(
            position: offset,
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        child: Text(char, key: ValueKey(char), style: style),
      ),
    );
  }
}
