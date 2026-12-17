import 'package:freezed_annotation/freezed_annotation.dart';

part 'global_stats.freezed.dart';

@freezed
abstract class GlobalStats with _$GlobalStats {
  const factory GlobalStats({
    required double totalMarketCap,
    required double totalVolume,
    required double marketCapChange24h,
    required double btcDominance,
    required double ethDominance,
    required int activeCoins,
    required int markets,
    int? fearGreedValue,
    String? fearGreedLabel,
  }) = _GlobalStats;
}
