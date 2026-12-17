import 'package:crypto_app/core/error/app_exception.dart';
import 'package:crypto_app/core/storage/app_storage.dart';
import 'package:crypto_app/features/market/domain/market_sort.dart';
import 'package:crypto_app/features/market/presentation/providers/market_providers.dart';
import 'package:crypto_app/features/settings/presentation/providers/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';
import '../../helpers/harness.dart';
import '../../helpers/test_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppStorage storage;
  late PagedMarketRepository repo;
  late ProviderContainer container;

  setUp(() async {
    storage = await openTestStorage();
    repo = PagedMarketRepository();
    container = makeContainer(storage, repo);
    addTearDown(container.dispose);
  });

  Future<MarketsState> load() => container.read(marketsControllerProvider.future);

  test('first load fetches page 1', () async {
    final s = await load();
    expect(s.coins, hasLength(100));
    expect(s.page, 1);
    expect(s.hasMore, isTrue);
  });

  test('loadMore appends next page without duplicates', () async {
    await load();
    await container.read(marketsControllerProvider.notifier).loadMore();
    final s = container.read(marketsControllerProvider).requireValue;
    expect(s.coins, hasLength(200));
    expect(s.page, 2);
    expect(s.coins.map((c) => c.id).toSet(), hasLength(200));
  });

  test('empty page ends pagination', () async {
    repo.pages = 1;
    await load();
    await container.read(marketsControllerProvider.notifier).loadMore();
    final s = container.read(marketsControllerProvider).requireValue;
    expect(s.hasMore, isFalse);
    expect(s.coins, hasLength(100));
  });

  test('loadMore failure keeps data and exposes the error', () async {
    await load();
    repo.failWith = const NetworkException();
    await container.read(marketsControllerProvider.notifier).loadMore();
    final s = container.read(marketsControllerProvider).requireValue;
    expect(s.coins, hasLength(100));
    expect(s.loadMoreError, isA<NetworkException>());
    expect(s.isLoadingMore, isFalse);
  });

  test('refresh failure keeps old data and marks it stale', () async {
    await load();
    repo.failWith = const NetworkException();
    await container.read(marketsControllerProvider.notifier).refresh(silent: true);
    final s = container.read(marketsControllerProvider);
    expect(s.hasValue, isTrue);
    expect(s.requireValue.isStale, isTrue);
  });

  test('first load failure surfaces AsyncError', () async {
    repo.failWith = const NetworkException();
    await expectLater(load(), throwsA(isA<NetworkException>()));
  });

  test('changing currency refetches in the new currency', () async {
    final sub = container.listen(marketsControllerProvider, (_, _) {});
    addTearDown(sub.close);
    await load();
    await container.read(settingsControllerProvider.notifier).setCurrency('eur');
    await load();
    expect(repo.requests.last.currency, 'eur');
  });

  test('visible coins respond to sort and filter', () async {
    final sub = container.listen(visibleMarketCoinsProvider, (_, _) {});
    addTearDown(sub.close);
    await load();
    container.read(marketSortControllerProvider.notifier).toggle(MarketSortField.price);
    final visible = container.read(visibleMarketCoinsProvider);
    expect(visible.first.price, greaterThanOrEqualTo(visible.last.price));
    container.read(marketFilterControllerProvider.notifier).set(MarketFilter.losers);
    expect(container.read(visibleMarketCoinsProvider), isEmpty);
  });
}
