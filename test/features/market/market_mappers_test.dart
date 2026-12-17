import 'package:crypto_app/features/coin_detail/data/coin_detail_mappers.dart';
import 'package:crypto_app/features/market/data/market_mappers.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';

void main() {
  test('markets → Coin list with real fields', () {
    final coins = MarketMappers.coins(fixture('markets.json'));
    expect(coins, isNotEmpty);
    final btc = coins.firstWhere((c) => c.id == 'bitcoin');
    expect(btc.ticker, 'BTC');
    expect(btc.rank, 1);
    expect(btc.price, greaterThan(0));
    expect(btc.marketCap, greaterThan(0));
    expect(btc.sparkline, isNotEmpty);
    expect(btc.change24h, isNotNull);
  });

  test('tolerates nulls in market payload', () {
    final c = MarketMappers.coin({'id': 'x', 'symbol': 'x', 'name': 'X', 'current_price': null, 'image': null});
    expect(c.price, 0);
    expect(c.rank, isNull);
    expect(c.sparkline, isEmpty);
  });

  test('global stats include dominance', () {
    final g = MarketMappers.global(fixture('global.json'), 'usd');
    expect(g.totalMarketCap, greaterThan(0));
    expect(g.btcDominance, inInclusiveRange(1, 100));
  });

  test('trending and search', () {
    expect(MarketMappers.trending(fixture('trending.json')), hasLength(3));
    final results = MarketMappers.search(fixture('search.json'));
    expect(results, hasLength(5));
    expect(results.first.id, isNotEmpty);
  });

  test('coin detail, chart and candles', () {
    final d = CoinDetailMappers.detail(fixture('coin_detail.json'), 'usd');
    expect(d.id, 'bitcoin');
    expect(d.price, greaterThan(0));
    final points = CoinDetailMappers.priceChart(fixture('market_chart.json'));
    expect(points, hasLength(40));
    expect(points.first.time.isBefore(points.last.time), isTrue);
    final candles = CoinDetailMappers.candles(fixture('ohlc.json'));
    expect(candles, isNotEmpty);
    expect(candles.every((c) => c.high >= c.low), isTrue);
  });
}
