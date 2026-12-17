import 'package:crypto_app/core/error/app_exception.dart';
import 'package:crypto_app/core/storage/cache_store.dart';
import 'package:crypto_app/features/market/data/market_mappers.dart';
import 'package:crypto_app/features/market/domain/coin.dart';
import 'package:crypto_app/features/market/domain/market_repository.dart';
import 'package:crypto_app/features/overview/domain/global_stats.dart';
import 'package:crypto_app/features/overview/domain/trending_coin.dart';
import 'package:crypto_app/features/search/domain/search_result.dart';
import 'package:dio/dio.dart';

import 'fixtures.dart';

List<Coin> fixtureCoins() => MarketMappers.coins(fixture('markets.json'));

Coin testCoin({
  String id = 'bitcoin',
  String symbol = 'btc',
  String name = 'Bitcoin',
  double price = 50000,
  double? change24h = 2.5,
  int? rank = 1,
}) => Coin(
  id: id,
  symbol: symbol,
  name: name,
  image: '',
  price: price,
  change24h: change24h,
  rank: rank,
  sparkline: const [1, 2, 3],
);

/// In-memory [MarketRepository] with switchable failure.
class FakeMarketRepository implements MarketRepository {
  FakeMarketRepository({List<Coin>? coins, this.pages = 1}) : coins = coins ?? fixtureCoins();

  List<Coin> coins;
  int pages;
  AppException? failWith;
  int marketCalls = 0;

  @override
  Cached<List<Coin>>? peekMarkets({required String currency, int page = 1}) => null;

  @override
  Future<Cached<List<Coin>>> getMarkets({required String currency, int page = 1, bool force = false}) async {
    marketCalls++;
    if (failWith != null) throw failWith!;
    if (page > pages) return Cached(const <Coin>[], fetchedAt: DateTime.now());
    return Cached(coins, fetchedAt: DateTime.now());
  }

  @override
  Future<Cached<List<Coin>>> getCoinsByIds(List<String> ids, {required String currency, bool force = false}) async =>
      Cached(coins.where((c) => ids.contains(c.id)).toList(), fetchedAt: DateTime.now());

  @override
  Future<Cached<GlobalStats>> getGlobalStats({required String currency, bool force = false}) async =>
      Cached(MarketMappers.global(fixture('global.json'), currency), fetchedAt: DateTime.now());

  @override
  Future<Cached<List<TrendingCoin>>> getTrending({bool force = false}) async =>
      Cached(MarketMappers.trending(fixture('trending.json')), fetchedAt: DateTime.now());

  @override
  Future<List<SearchResult>> search(String query, {CancelToken? cancelToken}) async =>
      MarketMappers.search(fixture('search.json'));

  @override
  Future<double> usdtRate(String currency) async => currency == 'usd' ? 1 : 0.9;

  @override
  Future<Map<String, double>> usdPrices(List<String> ids) async => {
    for (final c in coins.where((c) => ids.contains(c.id))) c.id: c.price,
  };
}

/// [count] synthetic coins for page [page] (ids unique across pages).
List<Coin> pageOfCoins(int page, {int count = 100}) => [
  for (var i = 0; i < count; i++)
    testCoin(
      id: 'coin-$page-$i',
      symbol: 'c${page}x$i',
      name: 'Coin $page/$i',
      price: 1000.0 - i,
      rank: (page - 1) * count + i + 1,
    ),
];

/// Repository that serves full synthetic pages and records requests.
class PagedMarketRepository extends FakeMarketRepository {
  PagedMarketRepository({super.pages = 3});

  final requests = <({String currency, int page, bool force})>[];

  @override
  Future<Cached<List<Coin>>> getMarkets({required String currency, int page = 1, bool force = false}) async {
    requests.add((currency: currency, page: page, force: force));
    marketCalls++;
    if (failWith != null) throw failWith!;
    if (page > pages) return Cached(const <Coin>[], fetchedAt: DateTime.now());
    return Cached(pageOfCoins(page), fetchedAt: DateTime.now());
  }
}
