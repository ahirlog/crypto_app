import 'package:crypto_app/core/storage/app_storage.dart';
import 'package:crypto_app/features/market/presentation/widgets/coin_tile.dart';
import 'package:crypto_app/features/watchlist/presentation/providers/watchlist_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';
import '../helpers/harness.dart';
import '../helpers/test_storage.dart';

void main() {
  late AppStorage storage;
  setUpAll(() async => storage = await openTestStorage());

  testWidgets('renders name, ticker, price and change', (tester) async {
    await tester.pumpWidget(
      testApp(
        ListView(children: [CoinTile(coin: testCoin(price: 67123.45, change24h: 2.5))]),
        overrides: baseOverrides(storage, FakeMarketRepository()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Bitcoin'), findsOneWidget);
    expect(find.text('BTC'), findsWidgets);
    expect(find.textContaining('2.50%'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Bitcoin, BTC')), findsOneWidget);
  });

  testWidgets('swipe toggles watchlist', (tester) async {
    await tester.pumpWidget(
      testApp(
        ListView(children: [CoinTile(coin: testCoin())]),
        overrides: baseOverrides(storage, FakeMarketRepository()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CoinTile), const Offset(500, 0));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(tester.element(find.byType(CoinTile)));
    expect(container.read(watchlistControllerProvider), contains('bitcoin'));
  });
}
