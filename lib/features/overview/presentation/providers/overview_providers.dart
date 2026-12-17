import 'package:crypto_app/core/storage/cache_store.dart';
import 'package:crypto_app/core/utils/ref_cache.dart';
import 'package:crypto_app/features/market/domain/coin.dart';
import 'package:crypto_app/features/market/presentation/providers/market_providers.dart';
import 'package:crypto_app/features/overview/domain/global_stats.dart';
import 'package:crypto_app/features/overview/domain/trending_coin.dart';
import 'package:crypto_app/features/settings/presentation/providers/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'overview_providers.g.dart';

@riverpod
Future<Cached<GlobalStats>> globalStats(Ref ref) {
  ref.cacheFor(const Duration(minutes: 5));
  final currency = ref.watch(currencyProvider);
  return ref.watch(marketRepositoryProvider).getGlobalStats(currency: currency);
}

@riverpod
Future<List<TrendingCoin>> trending(Ref ref) async {
  ref.cacheFor(const Duration(minutes: 10));
  final r = await ref.watch(marketRepositoryProvider).getTrending();
  return r.data;
}

typedef Movers = ({List<Coin> gainers, List<Coin> losers});

/// Biggest 24h movers among the top 250 by market cap (liquid coins only).
@riverpod
Movers topMovers(Ref ref) {
  final coins = ref.watch(marketsControllerProvider.select((s) => s.value?.coins)) ?? const <Coin>[];
  final liquid = coins.where((c) => (c.rank ?? 9999) <= 250 && c.change24h != null && !c.isStablecoin).toList()
    ..sort((a, b) => b.change24h!.compareTo(a.change24h!));
  return (
    gainers: liquid.where((c) => c.change24h! > 0).take(10).toList(),
    losers: liquid.reversed.where((c) => c.change24h! < 0).take(10).toList(),
  );
}

/// Pull-to-refresh for the overview tab: bypass caches, then rebuild.
Future<void> refreshOverview(WidgetRef ref) async {
  final repo = ref.read(marketRepositoryProvider);
  final currency = ref.read(currencyProvider);
  await Future.wait([
    repo.getGlobalStats(currency: currency, force: true),
    repo.getTrending(force: true),
    ref.read(marketsControllerProvider.notifier).refresh(),
  ]);
  ref
    ..invalidate(globalStatsProvider)
    ..invalidate(trendingProvider);
}
