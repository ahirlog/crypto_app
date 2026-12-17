import 'package:crypto_app/core/storage/cache_store.dart';
import 'package:crypto_app/features/market/domain/coin.dart';
import 'package:crypto_app/features/overview/domain/global_stats.dart';
import 'package:crypto_app/features/overview/domain/trending_coin.dart';
import 'package:crypto_app/features/search/domain/search_result.dart';
import 'package:dio/dio.dart';

/// Market data contract (CoinGecko-backed, cache-aware).
abstract interface class MarketRepository {
  /// Synchronous cached snapshot for instant first paint.
  Cached<List<Coin>>? peekMarkets({required String currency, int page = 1});

  Future<Cached<List<Coin>>> getMarkets({required String currency, int page = 1, bool force = false});

  /// Market snapshots for specific ids (watchlist / portfolio / alerts).
  Future<Cached<List<Coin>>> getCoinsByIds(List<String> ids, {required String currency, bool force = false});

  Future<Cached<GlobalStats>> getGlobalStats({required String currency, bool force = false});

  Future<Cached<List<TrendingCoin>>> getTrending({bool force = false});

  Future<List<SearchResult>> search(String query, {CancelToken? cancelToken});

  /// Value of 1 USDT in [currency] (≈ USD→fiat rate). 1.0 for `usd`.
  Future<double> usdtRate(String currency);

  /// Current USD prices keyed by coin id.
  Future<Map<String, double>> usdPrices(List<String> ids);
}
