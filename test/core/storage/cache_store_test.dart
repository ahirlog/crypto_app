import 'package:crypto_app/core/error/app_exception.dart';
import 'package:crypto_app/core/storage/cache_store.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_storage.dart';

void main() {
  late CacheStore store;
  late DateTime now;

  setUp(() async {
    final storage = await openTestStorage();
    now = DateTime(2026, 1, 1, 12);
    store = CacheStore(storage.cache, clock: () => now);
  });

  Future<Cached<int>> fetch({required Future<Object?> Function() remote, bool force = false}) => store.fetch<int>(
    key: 'k',
    ttl: const Duration(minutes: 5),
    remote: remote,
    parse: (j) => j! as int,
    force: force,
  );

  test('miss → fetches remote and persists', () async {
    final r = await fetch(remote: () async => 42);
    expect(r.data, 42);
    expect(r.isStale, isFalse);
    expect(store.read('k')?.json, 42);
  });

  test('fresh entry served from cache without network', () async {
    await fetch(remote: () async => 1);
    now = now.add(const Duration(minutes: 2));
    var called = false;
    final r = await fetch(
      remote: () async {
        called = true;
        return 2;
      },
    );
    expect(called, isFalse);
    expect(r.data, 1);
  });

  test('expired entry refetches; force bypasses TTL', () async {
    await fetch(remote: () async => 1);
    now = now.add(const Duration(minutes: 6));
    expect((await fetch(remote: () async => 2)).data, 2);
    expect((await fetch(remote: () async => 3, force: true)).data, 3);
  });

  test('network failure falls back to stale cache', () async {
    await fetch(remote: () async => 7);
    now = now.add(const Duration(hours: 1));
    final r = await fetch(remote: () async => throw const NetworkException());
    expect(r.data, 7);
    expect(r.isStale, isTrue);
  });

  test('failure without cache surfaces a typed AppException', () async {
    expect(() => fetch(remote: () async => throw const NetworkException()), throwsA(isA<NetworkException>()));
  });

  test('unparseable payload is not persisted', () async {
    await expectLater(fetch(remote: () async => 'nope'), throwsA(isA<ParseException>()));
    expect(store.read('k'), isNull);
  });
}
