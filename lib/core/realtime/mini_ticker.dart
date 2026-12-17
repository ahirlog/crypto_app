import 'dart:convert';

/// A Binance 24h rolling mini-ticker for one `<BASE>USDT` pair.
class MiniTicker {
  const MiniTicker({
    required this.pair,
    required this.close,
    required this.open,
    required this.high,
    required this.low,
    required this.quoteVolume,
    required this.eventTime,
  });

  /// e.g. `BTCUSDT`.
  final String pair;
  final double close;
  final double open;
  final double high;
  final double low;
  final double quoteVolume;
  final DateTime eventTime;

  /// Base asset, e.g. `BTC`.
  String get base => pair.endsWith('USDT') ? pair.substring(0, pair.length - 4) : pair;

  double get changePercent => open == 0 ? 0 : (close - open) / open * 100;

  static MiniTicker? fromJson(Map<String, Object?> json) {
    final payload = json['data'] is Map<String, Object?> ? json['data']! as Map<String, Object?> : json;
    if (payload['e'] != '24hrMiniTicker') return null;
    double toD(Object? v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
    final pair = payload['s'];
    if (pair is! String) return null;
    final ts = payload['E'];
    return MiniTicker(
      pair: pair,
      close: toD(payload['c']),
      open: toD(payload['o']),
      high: toD(payload['h']),
      low: toD(payload['l']),
      quoteVolume: toD(payload['q']),
      eventTime: DateTime.fromMillisecondsSinceEpoch(ts is int ? ts : 0),
    );
  }

  /// Parses a raw socket frame; returns null for control/ack messages.
  static MiniTicker? tryParse(Object? raw) {
    if (raw is! String) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, Object?>) return fromJson(decoded);
    } on FormatException {
      return null;
    }
    return null;
  }
}
