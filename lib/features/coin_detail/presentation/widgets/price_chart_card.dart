import 'package:crypto_app/core/motion/haptics.dart';
import 'package:crypto_app/core/motion/motion.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/theme/app_typography.dart';
import 'package:crypto_app/core/theme/tokens.dart';
import 'package:crypto_app/core/utils/context_ext.dart';
import 'package:crypto_app/core/utils/formatters.dart';
import 'package:crypto_app/core/widgets/state_views.dart';
import 'package:crypto_app/features/coin_detail/domain/chart_range.dart';
import 'package:crypto_app/features/coin_detail/domain/coin_detail.dart';
import 'package:crypto_app/features/coin_detail/presentation/providers/coin_detail_providers.dart';
import 'package:crypto_app/features/coin_detail/presentation/widgets/range_selector.dart';
import 'package:crypto_app/features/settings/presentation/providers/settings_controller.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Interactive price chart: line (area) or candles, range switcher, scrub
/// crosshair that drives the header price, draw-in reveal on new data.
class PriceChartCard extends ConsumerWidget {
  const PriceChartCard({required this.coinId, super.key});
  final String coinId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final range = ref.watch(selectedChartRangeProvider(coinId));
    final style = ref.watch(settingsControllerProvider.select((s) => s.chartStyle));
    final candles = style == ChartStyle.candles && range.supportsCandles;
    final currency = ref.watch(currencyProvider);

    final AsyncValue<Object> async = candles
        ? ref.watch(candleChartProvider(coinId, range))
        : ref.watch(priceChartProvider(coinId, range));

    Widget body;
    final value = async.value;
    if (value == null && async.hasError) {
      body = ErrorView(
        error: async.error!,
        compact: true,
        onRetry: () => candles
            ? ref.invalidate(candleChartProvider(coinId, range))
            : ref.invalidate(priceChartProvider(coinId, range)),
      );
    } else if (value == null) {
      body = Skeletonizer(
        enabled: true,
        child: Skeleton.leaf(
          child: Container(
            decoration: BoxDecoration(color: context.colors.surfaceContainer, borderRadius: AppRadius.card),
          ),
        ),
      );
    } else if (value is List<PricePoint> && value.length < 2 || value is List<Candle> && value.isEmpty) {
      body = Center(child: Text(l10n.detailChartEmpty, style: context.text.bodySmall));
    } else {
      body = _Reveal(
        key: ValueKey('$range-$candles-${(value as List).length}'),
        child: AnimatedOpacity(
          // Dim the previous dataset while a new range loads.
          opacity: async.isLoading ? 0.4 : 1,
          duration: AppDurations.fast,
          child: value is List<Candle>
              ? _CandleChart(coinId: coinId, candles: value, currency: currency)
              : _LineChart(coinId: coinId, points: value as List<PricePoint>, currency: currency),
        ),
      );
    }

    return Column(
      children: [
        SizedBox(height: 240, child: body),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: RangeSelector(
                selected: range,
                onChanged: (r) => ref.read(selectedChartRangeProvider(coinId).notifier).select(r),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton.filledTonal(
              tooltip: candles ? l10n.detailLineChart : l10n.detailCandleChart,
              onPressed: range.supportsCandles
                  ? () {
                      Haptics.selection();
                      ref
                          .read(settingsControllerProvider.notifier)
                          .setChartStyle(style == ChartStyle.line ? ChartStyle.candles : ChartStyle.line);
                    }
                  : null,
              icon: AnimatedSwitcher(
                duration: AppDurations.medium,
                transitionBuilder: (c, a) =>
                    RotationTransition(turns: Tween(begin: 0.75, end: 1.0).animate(a), child: c),
                child: Icon(
                  candles ? Icons.show_chart_rounded : Icons.candlestick_chart_outlined,
                  key: ValueKey(candles),
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Left-to-right clip reveal (chart "draws itself").
class _Reveal extends StatelessWidget {
  const _Reveal({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Motion.duration(context, AppDurations.chart),
      curve: AppCurves.emphasized,
      builder: (context, t, child) => ClipRect(clipper: _RevealClipper(t), child: child),
      child: child,
    );
  }
}

class _RevealClipper extends CustomClipper<Rect> {
  _RevealClipper(this.t);
  final double t;
  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, -20, size.width * t, size.height + 40);
  @override
  bool shouldReclip(_RevealClipper old) => old.t != t;
}

class _LineChart extends ConsumerStatefulWidget {
  const _LineChart({required this.coinId, required this.points, required this.currency});
  final String coinId;
  final List<PricePoint> points;
  final String currency;

  @override
  ConsumerState<_LineChart> createState() => _LineChartState();
}

class _LineChartState extends ConsumerState<_LineChart> {
  int? _lastIndex;

  @override
  Widget build(BuildContext context) {
    final pts = widget.points;
    final up = pts.last.price >= pts.first.price;
    final color = up ? context.market.up : context.market.down;
    var minY = pts.first.price;
    var maxY = pts.first.price;
    var minI = 0;
    var maxI = 0;
    for (var i = 0; i < pts.length; i++) {
      if (pts[i].price < minY) {
        minY = pts[i].price;
        minI = i;
      }
      if (pts[i].price > maxY) {
        maxY = pts[i].price;
        maxI = i;
      }
    }
    final pad = (maxY - minY) * 0.12 + maxY * 1e-6;
    final spots = [for (var i = 0; i < pts.length; i++) FlSpot(i.toDouble(), pts[i].price)];
    final muted = context.colors.onSurfaceVariant;

    return Stack(
      children: [
        LineChart(
          duration: Duration.zero,
          LineChartData(
            minX: 0,
            maxX: (pts.length - 1).toDouble(),
            minY: minY - pad,
            maxY: maxY + pad,
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            titlesData: const FlTitlesData(show: false),
            clipData: const FlClipData.all(),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                curveSmoothness: 0.15,
                preventCurveOverShooting: true,
                color: color,
                barWidth: 2.2,
                isStrokeCapRound: true,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [color.withValues(alpha: 0.28), color.withValues(alpha: 0)],
                  ),
                ),
              ),
            ],
            lineTouchData: LineTouchData(
              touchSpotThreshold: 400,
              getTouchedSpotIndicator: (bar, indexes) => [
                for (final _ in indexes)
                  TouchedSpotIndicatorData(
                    FlLine(color: muted.withValues(alpha: 0.6), strokeWidth: 1, dashArray: const [4, 4]),
                    FlDotData(
                      getDotPainter: (spot, _, _, _) => FlDotCirclePainter(
                        radius: 5,
                        color: color,
                        strokeWidth: 3,
                        strokeColor: context.colors.surface,
                      ),
                    ),
                  ),
              ],
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => Colors.transparent,
                tooltipPadding: EdgeInsets.zero,
                getTooltipItems: (spots) => [for (final _ in spots) null],
              ),
              touchCallback: (event, response) {
                final notifier = ref.read(chartScrubProvider(widget.coinId).notifier);
                if (!event.isInterestedForInteractions || response?.lineBarSpots == null) {
                  _lastIndex = null;
                  notifier.set(null);
                  return;
                }
                final idx = response!.lineBarSpots!.first.spotIndex;
                if (idx != _lastIndex) {
                  _lastIndex = idx;
                  Haptics.selection();
                  notifier.set(pts[idx]);
                }
              },
            ),
          ),
        ),
        // High / low markers.
        IgnorePointer(
          child: LayoutBuilder(
            builder: (context, c) {
              double x(int i) => (i / (pts.length - 1) * c.maxWidth).clamp(0, c.maxWidth - 90);
              double y(double v) => (1 - (v - (minY - pad)) / ((maxY + pad) - (minY - pad))) * c.maxHeight;
              final label = context.text.labelSmall!.tabular;
              return Stack(
                children: [
                  Positioned(
                    left: x(maxI),
                    top: (y(maxY) - 18).clamp(0, c.maxHeight),
                    child: Text(Formatters.price(maxY, widget.currency), style: label),
                  ),
                  Positioned(
                    left: x(minI),
                    top: (y(minY) + 4).clamp(0, c.maxHeight - 16),
                    child: Text(Formatters.price(minY, widget.currency), style: label),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CandleChart extends ConsumerStatefulWidget {
  const _CandleChart({required this.coinId, required this.candles, required this.currency});
  final String coinId;
  final List<Candle> candles;
  final String currency;

  @override
  ConsumerState<_CandleChart> createState() => _CandleChartState();
}

class _CandleChartState extends ConsumerState<_CandleChart> {
  int? _lastIndex;

  @override
  Widget build(BuildContext context) {
    final cs = widget.candles;
    final up = context.market.up;
    final down = context.market.down;
    var minY = cs.first.low;
    var maxY = cs.first.high;
    for (final c in cs) {
      if (c.low < minY) minY = c.low;
      if (c.high > maxY) maxY = c.high;
    }
    final pad = (maxY - minY) * 0.08 + maxY * 1e-6;
    return LayoutBuilder(
      builder: (context, box) {
        final bodyWidth = (box.maxWidth / cs.length * 0.6).clamp(1.5, 10.0);
        return CandlestickChart(
          duration: Duration.zero,
          CandlestickChartData(
            minY: minY - pad,
            maxY: maxY + pad,
            minX: -0.5,
            maxX: cs.length - 0.5,
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            titlesData: const FlTitlesData(show: false),
            candlestickSpots: [
              for (var i = 0; i < cs.length; i++)
                CandlestickSpot(
                  x: i.toDouble(),
                  open: cs[i].open,
                  high: cs[i].high,
                  low: cs[i].low,
                  close: cs[i].close,
                ),
            ],
            candlestickPainter: DefaultCandlestickPainter(
              candlestickStyleProvider: (spot, _) {
                final c = spot.isUp ? up : down;
                return CandlestickStyle(
                  lineColor: c,
                  lineWidth: 1.2,
                  bodyStrokeColor: c,
                  bodyStrokeWidth: 0,
                  bodyFillColor: c,
                  bodyWidth: bodyWidth,
                  bodyRadius: 1.5,
                );
              },
            ),
            candlestickTouchData: CandlestickTouchData(
              handleBuiltInTouches: false,
              touchSpotThreshold: 400,
              touchCallback: (event, response) {
                final notifier = ref.read(chartScrubProvider(widget.coinId).notifier);
                final spot = response?.touchedSpot;
                if (!event.isInterestedForInteractions || spot == null) {
                  _lastIndex = null;
                  notifier.set(null);
                  return;
                }
                if (spot.spotIndex != _lastIndex) {
                  _lastIndex = spot.spotIndex;
                  Haptics.selection();
                  final c = cs[spot.spotIndex];
                  notifier.set(PricePoint(c.time, c.close));
                }
              },
            ),
          ),
        );
      },
    );
  }
}
