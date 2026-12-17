import 'package:crypto_app/core/motion/haptics.dart';
import 'package:crypto_app/core/motion/motion.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/theme/tokens.dart';
import 'package:crypto_app/core/utils/context_ext.dart';
import 'package:crypto_app/features/market/domain/market_sort.dart';
import 'package:crypto_app/features/market/presentation/providers/market_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Filter + sort chips. Tapping the active sort flips direction with a
/// rotating arrow.
class SortBar extends ConsumerWidget {
  const SortBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final sort = ref.watch(marketSortControllerProvider);
    final filter = ref.watch(marketFilterControllerProvider);
    final fields = {
      MarketSortField.rank: l10n.sortRank,
      MarketSortField.marketCap: l10n.sortMarketCap,
      MarketSortField.price: l10n.sortPrice,
      MarketSortField.change24h: l10n.sort24h,
      MarketSortField.change7d: l10n.sort7d,
      MarketSortField.volume: l10n.sortVolume,
      MarketSortField.name: l10n.sortName,
    };
    final filters = {
      MarketFilter.all: l10n.marketsFilterAll,
      MarketFilter.gainers: l10n.marketsFilterGainers,
      MarketFilter.losers: l10n.marketsFilterLosers,
    };
    final duration = Motion.duration(context, AppDurations.medium);
    return Container(
      color: context.theme.scaffoldBackgroundColor,
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
        children: [
          for (final e in filters.entries)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: ChoiceChip(
                label: Text(e.value),
                selected: filter == e.key,
                showCheckmark: false,
                onSelected: (_) {
                  Haptics.selection();
                  ref.read(marketFilterControllerProvider.notifier).set(e.key);
                },
              ),
            ),
          const VerticalDivider(indent: 8, endIndent: 8, width: AppSpacing.lg),
          for (final e in fields.entries)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: FilterChip(
                showCheckmark: false,
                selected: sort.field == e.key,
                onSelected: (_) {
                  Haptics.selection();
                  ref.read(marketSortControllerProvider.notifier).toggle(e.key);
                },
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(e.value),
                    AnimatedSize(
                      duration: duration,
                      child: sort.field == e.key
                          ? AnimatedRotation(
                              turns: sort.ascending ? 0 : 0.5,
                              duration: duration,
                              curve: AppCurves.overshoot,
                              child: const Padding(
                                padding: EdgeInsets.only(left: 2),
                                child: Icon(Icons.arrow_upward_rounded, size: 14),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
