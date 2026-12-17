import 'package:crypto_app/core/motion/haptics.dart';
import 'package:crypto_app/core/motion/motion.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// iOS-style segmented control with a sliding thumb.
class SegmentedTabs extends StatelessWidget {
  const SegmentedTabs({required this.labels, required this.index, required this.onChanged, super.key});

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final duration = Motion.duration(context, AppDurations.medium);
    return Container(
      height: 40,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: context.colors.surfaceContainer, borderRadius: BorderRadius.circular(12)),
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth / labels.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: duration,
                curve: AppCurves.emphasized,
                left: w * index,
                width: w,
                top: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: BorderRadius.circular(9),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 6, offset: const Offset(0, 2)),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < labels.length; i++)
                    Expanded(
                      child: Semantics(
                        selected: i == index,
                        button: true,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            if (i == index) return;
                            Haptics.selection();
                            onChanged(i);
                          },
                          child: Center(
                            child: AnimatedDefaultTextStyle(
                              duration: duration,
                              style: context.text.labelLarge!.copyWith(
                                color: i == index ? context.colors.onSurface : context.colors.onSurfaceVariant,
                              ),
                              child: Text(labels[i]),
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
