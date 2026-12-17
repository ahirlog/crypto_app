import 'dart:async';

import 'package:crypto_app/core/config/app_config.dart';
import 'package:crypto_app/core/providers.dart';
import 'package:crypto_app/core/realtime/binance_ticker_socket.dart';
import 'package:crypto_app/core/storage/cache_store.dart';
import 'package:crypto_app/features/market/data/market_repository_impl.dart';
import 'package:crypto_app/features/market/domain/coin.dart';
import 'package:crypto_app/features/market/domain/market_repository.dart';
import 'package:crypto_app/features/market/domain/market_sort.dart';
import 'package:crypto_app/features/settings/presentation/providers/settings_controller.dart';
import 'package:crypto_app/features/watchlist/presentation/providers/watchlist_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'market_providers.freezed.dart';
part 'market_providers.g.dart';

@Riverpod(keepAlive: true)
MarketRepository marketRepository(Ref ref) =>
    MarketRepositoryImpl(client: ref.watch(coinGeckoClientProvider), cache: ref.watch(cacheStoreProvider));

@freezed
abstract class MarketsState with _$MarketsState {
  const factory MarketsState({
    required List<Coin> coins,
    required DateTime fetchedAt,
    @Default(1) int page,
    @Default(true) bool hasMore,
    @Default(false) bool isLoadingMore,
    Object? loadMoreError,

    /// Network failed; showing an expired cache.
    @Default(false) bool isStale,
  }) = _MarketsState;
}

/// Paginated top-coins list with stale-while-revalidate and background
/// refresh (faster cadence when the live stream is down).
@Riverpod(keepAlive: true)
class MarketsController extends _$MarketsController {
  Timer? _ticker;

  MarketRepository get _repo => ref.read(marketRepositoryProvider);

  @override
  Future<MarketsState> build() async {
    final currency = ref.watch(currencyProvider);
    final repo = ref.watch(marketRepositoryProvider);
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 20), (_) => _maybeAutoRefresh());
    ref.onDispose(() => _ticker?.cancel());

    final cached = repo.peekMarkets(currency: currency);
    if (cached != null && cached.data.isNotEmpty) {
      if (cached.isStale) {
        // Paint cache instantly, revalidate right after first frame.
        Timer(Duration.zero, () => refresh(silent: true));
      }
      _afterLoad(cached.data);
      return _fromPage(cached);
    }
    final result = await repo.getMarkets(currency: currency);
    _afterLoad(result.data);
    return _fromPage(result);
  }

  MarketsState _fromPage(Cached<List<Coin>> r) => MarketsState(
    coins: r.data,
    fetchedAt: r.fetchedAt,
    isStale: r.isStale,
    hasMore: r.data.length >= AppConfig.marketsPageSize,
  );

  void _afterLoad(List<Coin> coins) {
    Timer(Duration.zero, () {
      if (ref.mounted) ref.read(watchlistControllerProvider.notifier).migrateLegacy(coins);
    });
  }

  /// Re-fetches page 1, keeping already loaded deeper pages.
  /// Throws on failure unless [silent].
  Future<void> refresh({bool silent = false}) async {
    final currency = ref.read(currencyProvider);
    try {
      final r = await _repo.getMarkets(currency: currency, force: true);
      if (!ref.mounted) return;
      final current = state.value;
      if (current == null) {
        state = AsyncData(_fromPage(r));
        return;
      }
      final ids = r.data.map((c) => c.id).toSet();
      final rest = current.coins.skip(AppConfig.marketsPageSize).where((c) => !ids.contains(c.id));
      state = AsyncData(current.copyWith(coins: [...r.data, ...rest], fetchedAt: r.fetchedAt, isStale: r.isStale));
    } catch (e, st) {
      if (!ref.mounted) return;
      final current = state.value;
      if (current != null) {
        state = AsyncData(current.copyWith(isStale: true));
      } else {
        state = AsyncError(e, st);
      }
      if (!silent) rethrow;
    }
  }

  Future<void> loadMore() async {
    final s = state.value;
    if (s == null || s.isLoadingMore || !s.hasMore) return;
    state = AsyncData(s.copyWith(isLoadingMore: true, loadMoreError: null));
    final nextPage = s.page + 1;
    try {
      final r = await _repo.getMarkets(currency: ref.read(currencyProvider), page: nextPage);
      if (!ref.mounted) return;
      final cur = state.value ?? s;
      final ids = cur.coins.map((c) => c.id).toSet();
      state = AsyncData(
        cur.copyWith(
          coins: [...cur.coins, ...r.data.where((c) => !ids.contains(c.id))],
          page: nextPage,
          hasMore: r.data.length >= AppConfig.marketsPageSize && nextPage < AppConfig.maxMarketPages,
          isLoadingMore: false,
        ),
      );
    } catch (e) {
      if (!ref.mounted) return;
      state = AsyncData((state.value ?? s).copyWith(isLoadingMore: false, loadMoreError: e));
    }
  }

  void _maybeAutoRefresh() {
    final s = state.value;
    if (s == null || state.isLoading) return;
    if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) return;
    final live = ref.read(socketStatusProvider).value == SocketStatus.live;
    final interval = live ? AppConfig.livePollInterval : AppConfig.pollInterval;
    if (DateTime.now().difference(s.fetchedAt) >= interval) unawaited(refresh(silent: true));
  }
}

@Riverpod(keepAlive: true)
class MarketSortController extends _$MarketSortController {
  @override
  MarketSort build() => MarketSort.initial;

  void toggle(MarketSortField field) => state = state.toggled(field);
}

@Riverpod(keepAlive: true)
class MarketFilterController extends _$MarketFilterController {
  @override
  MarketFilter build() => MarketFilter.all;

  // ignore: use_setters_to_change_properties
  void set(MarketFilter f) => state = f;
}

/// Loaded coins after filter + sort.
@riverpod
List<Coin> visibleMarketCoins(Ref ref) {
  final coins = ref.watch(marketsControllerProvider.select((s) => s.value?.coins)) ?? const [];
  final sort = ref.watch(marketSortControllerProvider);
  final filter = ref.watch(marketFilterControllerProvider);
  return applyMarketView(coins, sort, filter);
}

/// Pure sort/filter (exposed for tests).
List<Coin> applyMarketView(List<Coin> coins, MarketSort sort, MarketFilter filter) {
  final filtered = switch (filter) {
    MarketFilter.all => coins,
    MarketFilter.gainers => coins.where((c) => (c.change24h ?? 0) > 0).toList(),
    MarketFilter.losers => coins.where((c) => (c.change24h ?? 0) < 0).toList(),
  };
  int cmpNum(num? a, num? b) => (a ?? double.negativeInfinity).compareTo(b ?? double.negativeInfinity);
  final out = [...filtered];
  out.sort((a, b) {
    final r = switch (sort.field) {
      MarketSortField.rank => (a.rank ?? 1 << 30).compareTo(b.rank ?? 1 << 30),
      MarketSortField.name => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      MarketSortField.price => cmpNum(a.price, b.price),
      MarketSortField.change24h => cmpNum(a.change24h, b.change24h),
      MarketSortField.change7d => cmpNum(a.change7d, b.change7d),
      MarketSortField.marketCap => cmpNum(a.marketCap, b.marketCap),
      MarketSortField.volume => cmpNum(a.volume24h, b.volume24h),
    };
    return sort.ascending ? r : -r;
  });
  return out;
}

/// A coin from the loaded markets list, if present.
@riverpod
Coin? marketCoin(Ref ref, String id) => ref.watch(
  marketsControllerProvider.select((s) {
    for (final c in s.value?.coins ?? const <Coin>[]) {
      if (c.id == id) return c;
    }
    return null;
  }),
);
