/// Static application configuration and tuning knobs.
abstract final class AppConfig {
  static const String appName = 'Crypto Tracker';
  static const String coinGeckoBaseUrl = 'https://api.coingecko.com/api/v3';

  /// Coins requested per markets page.
  static const int marketsPageSize = 100;

  /// Hard cap on infinite scroll (5 × 100 = top 500).
  static const int maxMarketPages = 5;

  /// How many of the top visible coins get live WebSocket updates.
  static const int liveTopCoins = 60;

  /// Background refresh cadence when live stream is down.
  static const Duration pollInterval = Duration(seconds: 60);

  /// Background refresh cadence while live stream is healthy (market caps,
  /// volumes and sparklines still come from REST).
  static const Duration livePollInterval = Duration(minutes: 3);

  /// Live ticks further than this from the REST reference are ignored
  /// (protects against symbol collisions between data providers).
  static const double liveDeviationGuard = 0.05;

  static const Duration marketsTtl = Duration(minutes: 2);
  static const Duration detailTtl = Duration(minutes: 2);
  static const Duration shortChartTtl = Duration(minutes: 2);
  static const Duration longChartTtl = Duration(minutes: 10);
  static const Duration globalTtl = Duration(minutes: 5);
  static const Duration trendingTtl = Duration(minutes: 10);
  static const Duration fxTtl = Duration(minutes: 10);

  static const Set<String> supportedCurrencies = {
    'usd',
    'eur',
    'gbp',
    'inr',
    'jpy',
    'aud',
    'cad',
    'chf',
    'cny',
    'krw',
    'brl',
    'sgd',
    'aed',
  };

  /// Symbols never streamed (pegged assets: price ≈ 1, ticks are noise).
  static const Set<String> stablecoins = {
    'USDT',
    'USDC',
    'DAI',
    'FDUSD',
    'TUSD',
    'BUSD',
    'USDE',
    'USDS',
    'PYUSD',
    'USDD',
    'FRAX',
    'USD1',
    'USDP',
    'GUSD',
    'LUSD',
    'EURC',
    'EURT',
    'USDB',
    'USDX',
    'RLUSD',
    'BFUSD',
    'USDF',
  };
}
