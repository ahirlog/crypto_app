import 'package:crypto_app/core/config/app_config.dart';
import 'package:crypto_app/core/error/app_exception.dart';
import 'package:crypto_app/core/network/coingecko_client.dart';
import 'package:crypto_app/core/storage/cache_store.dart';
import 'package:crypto_app/core/utils/json.dart';
import 'package:crypto_app/features/market/data/market_mappers.dart';
import 'package:crypto_app/features/market/domain/coin.dart';
import 'package:crypto_app/features/market/domain/market_repository.dart';
import 'package:crypto_app/features/overview/domain/global_stats.dart';
import 'package:crypto_app/features/overview/domain/trending_coin.dart';
import 'package:crypto_app/features/search/domain/search_result.dart';
import 'package:dio/dio.dart';

class MarketRepositoryImpl implements MarketRepository {
  MarketRepositoryImpl({required CoinGeckoClient client, required CacheStore cache}) : _client = client, _cache = cache;

  final CoinGeckoClient _client;
  final CacheStore _cache;

  static String _marketsKey(String currency, int page) => 'markets:$currency:$page';

  @override
  Cached<List<Coin>>? peekMarkets({required String currency, int page = 1}) =>
      _cache.peek(_marketsKey(currency, page), MarketMappers.coins, ttl: AppConfig.marketsTtl);

  @override
  Future<Cached<List<Coin>>> getMarkets({required String currency, int page = 1, bool force = false}) => _cache.fetch(
    key: _marketsKey(currency, page),
    ttl: AppConfig.marketsTtl,
    force: force,
    remote: () => _client.markets(currency: currency, page: page, perPage: AppConfig.marketsPageSize),
    parse: MarketMappers.coins,
  );

  @override
  Future<Cached<List<Coin>>> getCoinsByIds(List<String> ids, {required String currency, bool force = false}) {
    if (ids.isEmpty) return Future.value(Cached(const <Coin>[], fetchedAt: DateTime.now()));
    final sorted = [...ids]..sort();
    return _cache.fetch(
      key: 'ids:$currency:${sorted.join(',')}',
      ttl: AppConfig.marketsTtl,
      force: force,
      remote: () => _client.markets(currency: currency, ids: sorted, perPage: 250),
      parse: MarketMappers.coins,
    );
  }

  @override
  Future<Cached<GlobalStats>> getGlobalStats({required String currency, bool force = false}) => _cache.fetch(
    key: 'global',
    ttl: AppConfig.globalTtl,
    force: force,
    remote: _client.global,
    parse: (json) => MarketMappers.global(json, currency),
  );

  @override
  Future<Cached<List<TrendingCoin>>> getTrending({bool force = false}) => _cache.fetch(
    key: 'trending',
    ttl: AppConfig.trendingTtl,
    force: force,
    remote: _client.trending,
    parse: MarketMappers.trending,
  );

  @override
  Future<List<SearchResult>> search(String query, {CancelToken? cancelToken}) async {
    final json = await _client.search(query, cancelToken: cancelToken);
    return MarketMappers.search(json);
  }

  @override
  Future<double> usdtRate(String currency) async {
    if (currency == 'usd') return 1;
    final result = await _cache.fetch(
      key: 'fx:tether',
      ttl: AppConfig.fxTtl,
      remote: () => _client.simplePrice(ids: const ['tether'], currencies: AppConfig.supportedCurrencies.toList()),
      parse: (json) => asMap(asMap(json)['tether']),
    );
    final rate = asDouble(result.data[currency]);
    if (rate == null || rate <= 0) throw ParseException('No tether rate for $currency');
    return rate;
  }

  @override
  Future<Map<String, double>> usdPrices(List<String> ids) async {
    if (ids.isEmpty) return const {};
    final json = asMap(await _client.simplePrice(ids: ids, currencies: const ['usd']));
    return {for (final e in json.entries) e.key: ?asDouble(asMap(e.value)['usd'])};
  }
}
