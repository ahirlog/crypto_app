import 'dart:async';
import 'dart:math' as math;

/// Async token bucket: callers `await acquire()` and are released in FIFO
/// order as tokens refill. Used to stay under CoinGecko's free-tier limits
/// instead of failing requests with HTTP 429.
class TokenBucket {
  TokenBucket({required this.capacity, required this.refillEvery, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      _tokens = capacity.toDouble(),
      _lastRefill = (clock ?? DateTime.now)();

  final int capacity;
  final Duration refillEvery;
  final DateTime Function() _clock;

  double _tokens;
  DateTime _lastRefill;
  Future<void> _tail = Future<void>.value();

  /// Tokens currently available (after refilling for elapsed time).
  double get available {
    _refill();
    return _tokens;
  }

  /// Completes once a token has been consumed for the caller.
  Future<void> acquire() {
    final next = _tail.then((_) => _take());
    _tail = next;
    return next;
  }

  Future<void> _take() async {
    while (true) {
      _refill();
      if (_tokens >= 1) {
        _tokens -= 1;
        return;
      }
      final missing = 1 - _tokens;
      final waitMs = (missing * refillEvery.inMilliseconds).ceil();
      await Future<void>.delayed(Duration(milliseconds: math.max(waitMs, 10)));
    }
  }

  void _refill() {
    final now = _clock();
    final elapsed = now.difference(_lastRefill).inMicroseconds;
    if (elapsed <= 0) return;
    _tokens = math.min(capacity.toDouble(), _tokens + elapsed / refillEvery.inMicroseconds);
    _lastRefill = now;
  }

  /// Drains the bucket (e.g. after a 429) so following requests back off.
  void drain() {
    _refill();
    _tokens = 0;
  }
}
