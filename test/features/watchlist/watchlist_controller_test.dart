import 'dart:convert';

import 'package:crypto_app/core/storage/app_storage.dart';
import 'package:crypto_app/features/watchlist/presentation/providers/watchlist_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';
import '../../helpers/harness.dart';
import '../../helpers/test_storage.dart';

void main() {
  late AppStorage storage;
  late ProviderContainer container;

  setUp(() async {
    storage = await openTestStorage();
    container = makeContainer(storage, FakeMarketRepository());
    addTearDown(container.dispose);
  });

  WatchlistController ctrl() => container.read(watchlistControllerProvider.notifier);
  List<String> ids() => container.read(watchlistControllerProvider);

  test('toggle adds to front, then removes; persisted', () async {
    expect(await ctrl().toggle('bitcoin'), isTrue);
    expect(await ctrl().toggle('ethereum'), isTrue);
    expect(ids(), ['ethereum', 'bitcoin']);
    expect(container.read(isWatchedProvider('bitcoin')), isTrue);
    expect(await ctrl().toggle('bitcoin'), isFalse);
    expect(ids(), ['ethereum']);
    expect(jsonDecode(storage.watchlist.get('ids')!), ['ethereum']);
  });

  test('reorder follows ReorderableListView index semantics', () async {
    for (final id in ['c', 'b', 'a']) {
      await ctrl().toggle(id);
    }
    expect(ids(), ['a', 'b', 'c']);
    await ctrl().reorder(0, 3);
    expect(ids(), ['b', 'c', 'a']);
  });

  test('legacy symbol favorites migrate to CoinGecko ids once', () async {
    await storage.meta.put(MetaKeys.legacyFavorites, jsonEncode(['BTC', 'eth', 'NOPE']));
    final coins = [
      testCoin(),
      testCoin(id: 'ethereum', symbol: 'eth', name: 'Ethereum'),
      testCoin(id: 'fake-eth', symbol: 'eth', name: 'Fake', rank: 900),
    ];
    await ctrl().migrateLegacy(coins);
    expect(ids(), unorderedEquals(['bitcoin', 'ethereum']));
    expect(storage.meta.get(MetaKeys.legacyFavorites), isNull);
  });
}
