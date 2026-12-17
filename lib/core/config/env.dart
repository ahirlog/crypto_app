/// Compile-time configuration supplied through `--dart-define`.
///
/// ```sh
/// flutter run --dart-define=COINGECKO_API_KEY=CG-xxxx
/// ```
abstract final class Env {
  /// Optional CoinGecko demo API key. Raises the free rate limit when set.
  static const String coinGeckoApiKey = String.fromEnvironment('COINGECKO_API_KEY');

  /// Binance market-data WebSocket endpoint (raw stream, dynamic subscriptions).
  static const String binanceWsUrl = String.fromEnvironment(
    'BINANCE_WS_URL',
    defaultValue: 'wss://data-stream.binance.vision/ws',
  );

  static bool get hasCoinGeckoKey => coinGeckoApiKey.isNotEmpty;
}
