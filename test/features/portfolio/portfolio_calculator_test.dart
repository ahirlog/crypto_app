import 'package:crypto_app/features/portfolio/domain/portfolio_calculator.dart';
import 'package:crypto_app/features/portfolio/domain/portfolio_transaction.dart';
import 'package:flutter_test/flutter_test.dart';

PortfolioTransaction tx(
  String id,
  TransactionType type,
  double amount,
  double price, {
  String coin = 'bitcoin',
  double fee = 0,
  int day = 1,
}) => PortfolioTransaction(
  id: id,
  coinId: coin,
  symbol: coin.substring(0, 3),
  name: coin,
  image: '',
  type: type,
  amount: amount,
  priceUsd: price,
  feeUsd: fee,
  date: DateTime(2026, 1, day),
);

void main() {
  const quotes = {'bitcoin': CoinQuote(price: 300, change24h: 50), 'ethereum': CoinQuote(price: 10)};

  test('weighted average cost across buys (fees included)', () {
    final s = PortfolioCalculator.compute([
      tx('1', TransactionType.buy, 1, 100),
      tx('2', TransactionType.buy, 1, 200, fee: 10, day: 2),
    ], quotes);
    final h = s.holdings.single;
    expect(h.amount, 2);
    expect(h.costBasis, 310);
    expect(h.averageCost, 155);
    expect(h.value, 600);
    expect(h.unrealizedPnl, 290);
  });

  test('partial sell realizes P&L at average cost', () {
    final s = PortfolioCalculator.compute([
      tx('1', TransactionType.buy, 2, 100),
      tx('2', TransactionType.sell, 1, 250, day: 2),
    ], quotes);
    expect(s.realizedPnl, 150);
    expect(s.holdings.single.amount, 1);
    expect(s.holdings.single.costBasis, 100);
  });

  test('order is by date, not by list position', () {
    final s = PortfolioCalculator.compute([
      tx('2', TransactionType.sell, 1, 250, day: 2),
      tx('1', TransactionType.buy, 1, 100),
    ], quotes);
    expect(s.realizedPnl, 150);
    expect(s.holdings, isEmpty);
  });

  test('allocation sums to 1 and sorted by value', () {
    final s = PortfolioCalculator.compute([
      tx('1', TransactionType.buy, 1, 100),
      tx('2', TransactionType.buy, 10, 5, coin: 'ethereum'),
    ], quotes);
    expect(s.holdings.first.coinId, 'bitcoin');
    expect(s.holdings.fold<double>(0, (a, h) => a + h.allocation), closeTo(1, 1e-9));
  });

  test('usdRate converts stored USD into display currency', () {
    final s = PortfolioCalculator.compute([tx('1', TransactionType.buy, 1, 100)], quotes, usdRate: 0.5);
    expect(s.holdings.single.costBasis, 50);
  });

  test('24h change derived from percent', () {
    final s = PortfolioCalculator.compute([tx('1', TransactionType.buy, 1, 100)], quotes);
    // value 300 after +50% → was 200
    expect(s.change24hValue, closeTo(100, 1e-9));
    expect(s.change24hPercent, closeTo(50, 1e-9));
  });

  test('holdingAmount excludes edited transaction and never goes negative', () {
    final txs = [tx('1', TransactionType.buy, 2, 100), tx('2', TransactionType.sell, 1, 100, day: 2)];
    expect(PortfolioCalculator.holdingAmount(txs, 'bitcoin'), 1);
    expect(PortfolioCalculator.holdingAmount(txs, 'bitcoin', excludingId: '2'), 2);
    expect(PortfolioCalculator.holdingAmount([tx('x', TransactionType.sell, 5, 1)], 'bitcoin'), 0);
  });
}
