import 'package:crypto_app/core/providers.dart';
import 'package:crypto_app/core/storage/cache_store.dart';
import 'package:crypto_app/core/utils/ref_cache.dart';
import 'package:crypto_app/features/coin_detail/data/coin_detail_repository_impl.dart';
import 'package:crypto_app/features/coin_detail/domain/chart_range.dart';
import 'package:crypto_app/features/coin_detail/domain/coin_detail.dart';
import 'package:crypto_app/features/coin_detail/domain/coin_detail_repository.dart';
import 'package:crypto_app/features/settings/presentation/providers/settings_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'coin_detail_providers.g.dart';

@Riverpod(keepAlive: true)
CoinDetailRepository coinDetailRepository(Ref ref) =>
    CoinDetailRepositoryImpl(client: ref.watch(coinGeckoClientProvider), cache: ref.watch(cacheStoreProvider));

@riverpod
Future<Cached<CoinDetail>> coinDetail(Ref ref, String id) {
  ref.cacheFor(const Duration(minutes: 2));
  final currency = ref.watch(currencyProvider);
  return ref.watch(coinDetailRepositoryProvider).getDetail(id, currency: currency);
}

@riverpod
class SelectedChartRange extends _$SelectedChartRange {
  @override
  ChartRange build(String id) => ref.read(settingsControllerProvider).defaultRange;

  // ignore: use_setters_to_change_properties
  void select(ChartRange range) => state = range;
}

@riverpod
Future<List<PricePoint>> priceChart(Ref ref, String id, ChartRange range) async {
  ref.cacheFor(const Duration(minutes: 5));
  final currency = ref.watch(currencyProvider);
  final r = await ref.watch(coinDetailRepositoryProvider).getPriceChart(id, currency: currency, range: range);
  return r.data;
}

@riverpod
Future<List<Candle>> candleChart(Ref ref, String id, ChartRange range) async {
  ref.cacheFor(const Duration(minutes: 5));
  final currency = ref.watch(currencyProvider);
  final r = await ref.watch(coinDetailRepositoryProvider).getCandles(id, currency: currency, range: range);
  return r.data;
}

/// Point under the user's finger on the chart (null when not scrubbing).
@riverpod
class ChartScrub extends _$ChartScrub {
  @override
  PricePoint? build(String id) => null;

  // ignore: use_setters_to_change_properties
  void set(PricePoint? p) => state = p;
}
