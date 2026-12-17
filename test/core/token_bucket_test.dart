import 'package:crypto_app/core/network/token_bucket.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('allows a burst up to capacity, then waits for refill', () async {
    final bucket = TokenBucket(capacity: 3, refillEvery: const Duration(milliseconds: 60));
    final sw = Stopwatch()..start();
    await Future.wait([bucket.acquire(), bucket.acquire(), bucket.acquire()]);
    expect(sw.elapsedMilliseconds, lessThan(40));
    await bucket.acquire();
    expect(sw.elapsedMilliseconds, greaterThanOrEqualTo(45));
  });

  test('drain forces the next caller to wait', () async {
    final bucket = TokenBucket(capacity: 5, refillEvery: const Duration(milliseconds: 50))..drain();
    final sw = Stopwatch()..start();
    await bucket.acquire();
    expect(sw.elapsedMilliseconds, greaterThanOrEqualTo(35));
  });

  test('serves callers in FIFO order', () async {
    final bucket = TokenBucket(capacity: 1, refillEvery: const Duration(milliseconds: 10));
    final order = <int>[];
    await Future.wait([for (var i = 0; i < 4; i++) bucket.acquire().then((_) => order.add(i))]);
    expect(order, [0, 1, 2, 3]);
  });
}
