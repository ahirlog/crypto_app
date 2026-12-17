import 'package:crypto_app/core/motion/motion.dart';
import 'package:crypto_app/core/theme/app_palette.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/theme/app_typography.dart';
import 'package:crypto_app/core/theme/tokens.dart';
import 'package:crypto_app/core/utils/context_ext.dart';
import 'package:crypto_app/core/utils/formatters.dart';
import 'package:crypto_app/core/widgets/animated_counter.dart';
import 'package:crypto_app/core/widgets/change_badge.dart';
import 'package:crypto_app/core/widgets/state_views.dart';
import 'package:crypto_app/features/overview/domain/global_stats.dart';
import 'package:crypto_app/features/overview/presentation/providers/overview_providers.dart';
import 'package:crypto_app/features/overview/presentation/widgets/fear_greed_gauge.dart';
import 'package:crypto_app/features/settings/presentation/providers/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

class GlobalStatsCard extends ConsumerWidget {
  const GlobalStatsCard({super.key});

  static const _placeholder = GlobalStats(
    totalMarketCap: 2.5e12,
    totalVolume: 9.1e10,
    marketCapChange24h: 1.2,
    btcDominance: 55,
    ethDominance: 12,
    activeCoins: 17000,
    markets: 1300,
    fearGreedValue: 50,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(globalStatsProvider);
    final currency = ref.watch(currencyProvider);
    final stats = async.value?.data;
    if (stats == null && async.hasError) {
      return Card(
        child: ErrorView(error: async.error!, compact: true, onRetry: () => ref.invalidate(globalStatsProvider)),
      );
    }
    return Skeletonizer(
      enabled: stats == null,
      child: _Content(stats: stats ?? _placeholder, currency: currency),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.stats, required this.currency});
  final GlobalStats stats;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: AppRadius.card,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppPalette.brand.withValues(alpha: 0.22), AppPalette.cyan.withValues(alpha: 0.08)],
        ),
        border: Border.all(color: AppPalette.brand.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.homeGlobalMarketCap,
                      style: context.text.labelMedium?.copyWith(color: context.colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AnimatedCounter(
                      value: stats.totalMarketCap,
                      format: (v) => Formatters.compactCurrency(v, currency),
                      style: context.text.headlineLarge,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    ChangeBadge(percent: stats.marketCapChange24h),
                    const SizedBox(height: AppSpacing.md),
                    Text(l10n.homeVolume24h, style: context.text.labelSmall),
                    Text(
                      Formatters.compactCurrency(stats.totalVolume, currency),
                      style: context.text.titleSmall?.tabular,
                    ),
                  ],
                ),
              ),
              if (stats.fearGreedValue != null)
                Column(
                  children: [
                    Text(l10n.homeFearGreed, style: context.text.labelSmall),
                    const SizedBox(height: AppSpacing.xs),
                    FearGreedGauge(value: stats.fearGreedValue!),
                  ],
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.homeDominance, style: context.text.labelSmall),
          const SizedBox(height: AppSpacing.sm),
          _DominanceBar(btc: stats.btcDominance, eth: stats.ethDominance),
        ],
      ),
    );
  }
}

class _DominanceBar extends StatelessWidget {
  const _DominanceBar({required this.btc, required this.eth});
  final double btc;
  final double eth;

  @override
  Widget build(BuildContext context) {
    final others = (100 - btc - eth).clamp(0.0, 100.0);
    final segments = [
      ('BTC', btc, AppPalette.accent),
      ('ETH', eth, AppPalette.brand),
      ('Other', others, context.colors.onSurfaceVariant.withValues(alpha: 0.4)),
    ];
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Motion.duration(context, const Duration(milliseconds: 1100)),
      curve: AppCurves.emphasized,
      builder: (context, t, _) => Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: SizedBox(
              height: 8,
              child: Row(
                children: [
                  for (final s in segments)
                    Flexible(
                      flex: (s.$2 * 100 * t).round().clamp(1, 100000),
                      child: Container(color: s.$3),
                    ),
                  Flexible(flex: ((1 - t) * 10000).round().clamp(0, 10000), child: const SizedBox()),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              for (final s in segments) ...[
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: s.$3, shape: BoxShape.circle),
                ),
                const SizedBox(width: 4),
                Text('${s.$1} ${s.$2.toStringAsFixed(1)}%', style: context.text.labelSmall?.tabular),
                const SizedBox(width: AppSpacing.md),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
