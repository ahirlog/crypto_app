import 'package:crypto_app/core/motion/haptics.dart';
import 'package:crypto_app/core/motion/motion.dart';
import 'package:crypto_app/core/theme/app_palette.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/theme/app_typography.dart';
import 'package:crypto_app/core/theme/tokens.dart';
import 'package:crypto_app/core/utils/context_ext.dart';
import 'package:crypto_app/features/portfolio/domain/portfolio_calculator.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// Donut that sweeps in, expands the touched slice and shows it in the centre.
class AllocationDonut extends StatefulWidget {
  const AllocationDonut({required this.summary, required this.currency, super.key});
  final PortfolioSummary summary;
  final String currency;

  @override
  State<AllocationDonut> createState() => _AllocationDonutState();
}

class _AllocationDonutState extends State<AllocationDonut> {
  int? _touched;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final holdings = widget.summary.holdings.where((h) => h.value > 0).toList();
    final top = holdings.take(6).toList();
    final rest = holdings.skip(6).fold<double>(0, (s, h) => s + h.allocation);
    final slices = <(String, double, Color)>[
      for (final (i, h) in top.indexed) (h.symbol.toUpperCase(), h.allocation, AppPalette.series[i]),
      if (rest > 0) (l10n.portfolioOthers, rest, AppPalette.series.last),
    ];
    if (slices.isEmpty) return const SizedBox.shrink();
    final touched = _touched != null && _touched! < slices.length ? slices[_touched!] : null;

    return Row(
      children: [
        SizedBox.square(
          dimension: 150,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: Motion.duration(context, const Duration(milliseconds: 1000)),
            curve: AppCurves.emphasized,
            builder: (context, t, _) => Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  duration: Motion.duration(context, AppDurations.medium),
                  curve: AppCurves.standard,
                  PieChartData(
                    startDegreeOffset: -90,
                    sectionsSpace: 2,
                    centerSpaceRadius: 46,
                    pieTouchData: PieTouchData(
                      touchCallback: (event, response) {
                        final idx = response?.touchedSection?.touchedSectionIndex;
                        final next = event.isInterestedForInteractions && idx != null && idx >= 0 ? idx : null;
                        if (next != _touched) {
                          if (next != null) Haptics.selection();
                          setState(() => _touched = next);
                        }
                      },
                    ),
                    sections: [
                      for (final (i, s) in slices.indexed)
                        PieChartSectionData(
                          value: s.$2 * t + 1e-6,
                          color: s.$3,
                          radius: _touched == i ? 26 : 20,
                          showTitle: false,
                        ),
                      // Unswept remainder during the intro.
                      if (t < 1)
                        PieChartSectionData(value: 1 - t, color: Colors.transparent, radius: 20, showTitle: false),
                    ],
                  ),
                ),
                AnimatedSwitcher(
                  duration: AppDurations.fast,
                  child: touched == null
                      ? Text('${holdings.length}', key: const ValueKey('n'), style: context.text.headlineSmall)
                      : Column(
                          key: ValueKey(touched.$1),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(touched.$1, style: context.text.labelMedium),
                            Text('${(touched.$2 * 100).toStringAsFixed(1)}%', style: context.text.titleMedium?.tabular),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, s) in slices.indexed)
                AnimatedOpacity(
                  duration: AppDurations.fast,
                  opacity: _touched == null || _touched == i ? 1 : 0.4,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(color: s.$3, borderRadius: BorderRadius.circular(3)),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(s.$1, style: context.text.labelMedium, overflow: TextOverflow.ellipsis),
                        ),
                        Text('${(s.$2 * 100).toStringAsFixed(1)}%', style: context.text.labelMedium?.tabular),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
