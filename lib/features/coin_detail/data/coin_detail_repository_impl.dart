import 'package:crypto_app/core/config/app_config.dart';
import 'package:crypto_app/core/network/coingecko_client.dart';
import 'package:crypto_app/core/storage/cache_store.dart';
import 'package:crypto_app/features/coin_detail/data/coin_detail_mappers.dart';
import 'package:crypto_app/features/coin_detail/domain/chart_range.dart';
import 'package:crypto_app/features/coin_detail/domain/coin_detail.dart';
import 'package:crypto_app/features/coin_detail/domain/coin_detail_repository.dart';

class CoinDetailRepositoryImpl implements CoinDetailRepository {
  CoinDetailRepositoryImpl({required CoinGeckoClient client, required CacheStore cache})
    : _client = client,
      _cache = cache;

  final CoinGeckoClient _client;
  final CacheStore _cache;

  @override
  Future<Cached<CoinDetail>> getDetail(String id, {required String currency, bool force = false}) => _cache.fetch(
    // Detail payload carries every currency → one cache entry per coin.
    key: 'detail:$id',
    ttl: AppConfig.detailTtl,
    force: force,
    remote: () => _client.coin(id),
    parse: (json) => CoinDetailMappers.detail(json, currency),
  );

  @override
  Future<Cached<List<PricePoint>>> getPriceChart(String id, {required String currency, required ChartRange range}) =>
      _cache.fetch(
        key: 'chart:$id:$currency:${range.days}',
        ttl: range.cacheTtl,
        remote: () => _client.marketChart(id, currency: currency, days: range.days),
        parse: CoinDetailMappers.priceChart,
      );

  @override
  Future<Cached<List<Candle>>> getCandles(String id, {required String currency, required ChartRange range}) =>
      _cache.fetch(
        key: 'ohlc:$id:$currency:${range.days}',
        ttl: range.cacheTtl,
        remote: () => _client.ohlc(id, currency: currency, days: range.days),
        parse: CoinDetailMappers.candles,
      );
}
