import 'package:freezed_annotation/freezed_annotation.dart';

part 'coin_detail.freezed.dart';

@freezed
abstract class CoinDetail with _$CoinDetail {
  const factory CoinDetail({
    required String id,
    required String symbol,
    required String name,
    required String image,
    required double price,
    int? rank,
    @Default('') String description,
    @Default(<String>[]) List<String> categories,
    CoinLinks? links,
    DateTime? genesisDate,
    String? hashingAlgorithm,
    double? marketCap,
    double? fdv,
    double? volume24h,
    double? high24h,
    double? low24h,
    double? change1h,
    double? change24h,
    double? change7d,
    double? change30d,
    double? change1y,
    double? circulatingSupply,
    double? totalSupply,
    double? maxSupply,
    double? ath,
    DateTime? athDate,
    double? athChangePercent,
    double? atl,
    DateTime? atlDate,
    double? atlChangePercent,
    double? sentimentUp,
    DateTime? lastUpdated,
  }) = _CoinDetail;
}

@freezed
abstract class CoinLinks with _$CoinLinks {
  const factory CoinLinks({
    String? homepage,
    String? whitepaper,
    String? explorer,
    String? twitter,
    String? reddit,
    String? github,
  }) = _CoinLinks;
}

class PricePoint {
  const PricePoint(this.time, this.price);
  final DateTime time;
  final double price;
}

class Candle {
  const Candle({required this.time, required this.open, required this.high, required this.low, required this.close});
  final DateTime time;
  final double open;
  final double high;
  final double low;
  final double close;
  bool get isUp => close >= open;
}
