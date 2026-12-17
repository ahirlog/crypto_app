import 'package:crypto_app/core/config/app_config.dart';

enum ChartRange {
  day('1D', '1'),
  week('1W', '7'),
  month('1M', '30'),
  quarter('3M', '90'),
  year('1Y', '365'),
  all('ALL', 'max');

  const ChartRange(this.label, this.days);

  final String label;

  /// CoinGecko `days` query value.
  final String days;

  /// OHLC endpoint supports up to 365 days.
  bool get supportsCandles => this != ChartRange.all;

  Duration get cacheTtl => this == ChartRange.day ? AppConfig.shortChartTtl : AppConfig.longChartTtl;
}

enum ChartStyle { line, candles }
