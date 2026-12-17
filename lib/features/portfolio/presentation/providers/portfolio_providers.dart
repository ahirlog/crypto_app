import 'package:crypto_app/core/providers.dart';
import 'package:crypto_app/core/storage/local_collection.dart';
import 'package:crypto_app/core/utils/ref_cache.dart';
import 'package:crypto_app/features/market/domain/coin.dart';
import 'package:crypto_app/features/market/presentation/providers/live_price_providers.dart';
import 'package:crypto_app/features/market/presentation/providers/market_providers.dart';
import 'package:crypto_app/features/portfolio/domain/portfolio_calculator.dart';
import 'package:crypto_app/features/portfolio/domain/portfolio_transaction.dart';
import 'package:crypto_app/features/settings/presentation/providers/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'portfolio_providers.g.dart';

@Riverpod(keepAlive: true)
class TransactionsController extends _$TransactionsController {
  late LocalCollection<PortfolioTransaction> _store;

  @override
  List<PortfolioTransaction> build() {
    _store = LocalCollection(
      ref.watch(appStorageProvider).portfolio,
      fromJson: PortfolioTransaction.fromJson,
      toJson: (t) => t.toJson(),
      idOf: (t) => t.id,
    );
    return _sorted(_store.all());
  }

  static List<PortfolioTransaction> _sorted(List<PortfolioTransaction> list) {
    final copy = [...list]..sort((a, b) => b.date.compareTo(a.date));
    return List.unmodifiable(copy);
  }

  Future<void> upsert(PortfolioTransaction tx) async {
    state = _sorted([...state.where((t) => t.id != tx.id), tx]);
    await _store.put(tx);
  }

  Future<void> remove(String id) async {
    state = state.where((t) => t.id != id).toList(growable: false);
    await _store.delete(id);
  }

  /// Removes every transaction of a coin; returns them for undo.
  Future<List<PortfolioTransaction>> removeCoin(String coinId) async {
    final removed = state.where((t) => t.coinId == coinId).toList();
    state = state.where((t) => t.coinId != coinId).toList(growable: false);
    for (final t in removed) {
      await _store.delete(t.id);
    }
    return removed;
  }

  Future<void> restore(List<PortfolioTransaction> txs) async {
    state = _sorted([...state, ...txs]);
    for (final t in txs) {
      await _store.put(t);
    }
  }
}

/// Market snapshots for every coin ever transacted.
@riverpod
Future<Map<String, Coin>> portfolioCoins(Ref ref) async {
  ref.cacheFor(const Duration(minutes: 2));
  final ids = ref.watch(
    transactionsControllerProvider.select((t) => (t.map((x) => x.coinId).toSet().toList()..sort()).join(',')),
  );
  if (ids.isEmpty) return const {};
  final currency = ref.watch(currencyProvider);
  final market = ref.watch(marketsControllerProvider.select((s) => s.value?.coins)) ?? const <Coin>[];
  final byId = {for (final c in market) c.id: c};
  final wanted = ids.split(',');
  final missing = wanted.where((id) => !byId.containsKey(id)).toList();
  if (missing.isNotEmpty) {
    final r = await ref.read(marketRepositoryProvider).getCoinsByIds(missing, currency: currency);
    for (final c in r.data) {
      byId[c.id] = c;
    }
  }
  return {for (final id in wanted) id: ?byId[id]};
}

/// Live-updating portfolio valuation (synchronous over async inputs so ticks
/// never flash a loading state).
@riverpod
AsyncValue<PortfolioSummary> portfolioSummary(Ref ref) {
  final txs = ref.watch(transactionsControllerProvider);
  if (txs.isEmpty) return const AsyncData(PortfolioSummary.empty);
  final coinsAsync = ref.watch(portfolioCoinsProvider);
  final rate = ref.watch(usdtRateOrNullProvider);
  final coins = coinsAsync.value;
  if (coins == null || rate == null) {
    final err = coinsAsync.error ?? ref.watch(usdtRateProvider).error;
    if (err != null) return AsyncError(err, coinsAsync.stackTrace ?? StackTrace.current);
    return const AsyncLoading();
  }
  final live = ref.watch(livePricesProvider);
  final quotes = <String, CoinQuote>{};
  for (final c in coins.values) {
    final q = live[c.ticker];
    final livePrice = q == null ? null : q.priceUsdt * rate;
    final valid = livePrice != null && c.price > 0 && (livePrice - c.price).abs() / c.price <= 0.05;
    quotes[c.id] = CoinQuote(price: valid ? livePrice : c.price, change24h: valid ? q!.change24h : c.change24h);
  }
  return AsyncData(PortfolioCalculator.compute(txs, quotes, usdRate: rate));
}

@riverpod
List<PortfolioTransaction> coinTransactions(Ref ref, String coinId) =>
    ref.watch(transactionsControllerProvider.select((t) => t.where((x) => x.coinId == coinId).toList()));

@riverpod
Holding? holding(Ref ref, String coinId) {
  final s = ref.watch(portfolioSummaryProvider).value;
  for (final h in s?.holdings ?? const <Holding>[]) {
    if (h.coinId == coinId) return h;
  }
  return null;
}
