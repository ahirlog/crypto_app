import 'package:crypto_app/core/motion/haptics.dart';
import 'package:crypto_app/core/motion/motion.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/features/coin_detail/domain/chart_range.dart';
import 'package:flutter/material.dart';

/// 1D · 1W · 1M · 3M · 1Y · ALL with a sliding highlight.
class RangeSelector extends StatelessWidget {
  const RangeSelector({required this.selected, required this.onChanged, super.key});
  final ChartRange selected;
  final ValueChanged<ChartRange> onChanged;

  @override
  Widget build(BuildContext context) {
    const ranges = ChartRange.values;
    final duration = Motion.duration(context, AppDurations.medium);
    return SizedBox(
      height: 34,
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth / ranges.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: duration,
                curve: AppCurves.emphasized,
                left: w * selected.index,
                width: w,
                top: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.colors.primary.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              Row(
                children: [
                  for (final r in ranges)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: r == selected,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () {
                            if (r == selected) return;
                            Haptics.selection();
                            onChanged(r);
                          },
                          child: Center(
                            child: AnimatedDefaultTextStyle(
                              duration: duration,
                              style: context.text.labelMedium!.copyWith(
                                color: r == selected ? context.colors.primary : context.colors.onSurfaceVariant,
                                fontWeight: r == selected ? FontWeight.w700 : FontWeight.w500,
                              ),
                              child: Text(r.label),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
