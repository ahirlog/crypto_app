import 'package:freezed_annotation/freezed_annotation.dart';

part 'trending_coin.freezed.dart';

@freezed
abstract class TrendingCoin with _$TrendingCoin {
  const factory TrendingCoin({
    required String id,
    required String name,
    required String symbol,
    required String image,
    int? rank,

    /// Price in USD (CoinGecko trending payload is USD-only).
    double? priceUsd,
    double? change24h,
  }) = _TrendingCoin;
}
