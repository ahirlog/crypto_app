import 'package:crypto_app/core/storage/cache_store.dart';
import 'package:crypto_app/features/coin_detail/domain/chart_range.dart';
import 'package:crypto_app/features/coin_detail/domain/coin_detail.dart';

abstract interface class CoinDetailRepository {
  Future<Cached<CoinDetail>> getDetail(String id, {required String currency, bool force = false});
  Future<Cached<List<PricePoint>>> getPriceChart(String id, {required String currency, required ChartRange range});
  Future<Cached<List<Candle>>> getCandles(String id, {required String currency, required ChartRange range});
}
