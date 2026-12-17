import 'package:crypto_app/core/storage/app_storage.dart';
import 'package:crypto_app/features/portfolio/domain/portfolio_transaction.dart';
import 'package:crypto_app/features/portfolio/presentation/providers/portfolio_providers.dart';
import 'package:crypto_app/features/portfolio/presentation/widgets/transaction_editor_sheet.dart';
import 'package:crypto_app/features/search/domain/search_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';
import '../helpers/harness.dart';
import '../helpers/test_storage.dart';

const _btc = SearchResult(id: 'bitcoin', name: 'Bitcoin', symbol: 'BTC', image: '', rank: 1);

Future<void> _open(WidgetTester tester, AppStorage storage, {TransactionType? type}) async {
  await tester.pumpWidget(
    testApp(
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showTransactionEditor(context, coin: _btc, type: type),
          child: const Text('open'),
        ),
      ),
      overrides: baseOverrides(storage, FakeMarketRepository()),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

Finder _field(String label) => find.widgetWithText(TextField, label);

void main() {
  late AppStorage storage;
  setUpAll(() async => storage = await openTestStorage());

  testWidgets('empty amount is rejected', (tester) async {
    await _open(tester, storage, type: TransactionType.buy);
    await tester.enterText(_field('Amount'), '');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsWidgets);
  });

  testWidgets('cannot sell more than held', (tester) async {
    await _open(tester, storage, type: TransactionType.sell);
    await tester.enterText(_field('Amount'), '5');
    await tester.enterText(_field('Price per coin'), '100');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.textContaining('You only hold'), findsOneWidget);
  });

  testWidgets('valid buy is saved and sheet closes', (tester) async {
    await _open(tester, storage, type: TransactionType.buy);
    await tester.enterText(_field('Amount'), '0.5');
    await tester.enterText(_field('Price per coin'), '40000');
    await tester.tap(find.text('Save'));
    // Hive writes are real file IO: let them complete outside fake async.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(tester.element(find.text('open')));
    final txs = container.read(transactionsControllerProvider);
    expect(txs.single.amount, 0.5);
    expect(txs.single.priceUsd, 40000);
    expect(find.text('Save'), findsNothing);
  });
}
