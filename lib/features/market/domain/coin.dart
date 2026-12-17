import 'package:crypto_app/core/config/app_config.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'coin.freezed.dart';

/// A coin's market snapshot in the user's selected fiat currency.
@freezed
abstract class Coin with _$Coin {
  const factory Coin({
    required String id,
    required String symbol,
    required String name,
    required String image,
    required double price,
    double? marketCap,
    int? rank,
    double? volume24h,
    double? high24h,
    double? low24h,
    double? change1h,
    double? change24h,
    double? change7d,
    double? circulatingSupply,
    double? totalSupply,
    double? maxSupply,
    double? ath,
    double? athChangePercent,
    double? fdv,
    @Default(<double>[]) List<double> sparkline,
    DateTime? lastUpdated,
  }) = _Coin;

  const Coin._();

  String get ticker => symbol.toUpperCase();
  bool get isStablecoin => AppConfig.stablecoins.contains(ticker);
}
