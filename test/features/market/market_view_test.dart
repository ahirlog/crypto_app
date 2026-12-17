import 'package:crypto_app/features/market/domain/market_sort.dart';
import 'package:crypto_app/features/market/presentation/providers/market_providers.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  final coins = [
    testCoin(id: 'a', name: 'Alpha', price: 10, change24h: 5, rank: 3),
    testCoin(id: 'b', name: 'beta', price: 30, change24h: -2, rank: 1),
    testCoin(id: 'c', name: 'Gamma', price: 20, change24h: null, rank: null),
  ];

  List<String> ids(MarketSort s, [MarketFilter f = MarketFilter.all]) =>
      applyMarketView(coins, s, f).map((c) => c.id).toList();

  test('rank ascending puts unranked last', () {
    expect(ids(MarketSort.initial), ['b', 'a', 'c']);
  });

  test('price descending / name case-insensitive', () {
    expect(ids(const MarketSort(MarketSortField.price, ascending: false)), ['b', 'c', 'a']);
    expect(ids(const MarketSort(MarketSortField.name)), ['a', 'b', 'c']);
  });

  test('gainers / losers filters', () {
    expect(ids(MarketSort.initial, MarketFilter.gainers), ['a']);
    expect(ids(MarketSort.initial, MarketFilter.losers), ['b']);
  });

  test('toggling same field flips direction, new numeric field defaults to desc', () {
    final s = MarketSort.initial.toggled(MarketSortField.rank);
    expect(s.ascending, isFalse);
    final p = MarketSort.initial.toggled(MarketSortField.price);
    expect(p.field, MarketSortField.price);
    expect(p.ascending, isFalse);
  });
}
