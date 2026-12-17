import 'dart:convert';

import 'package:crypto_app/core/realtime/mini_ticker.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';

void main() {
  test('parses a raw Binance miniTicker frame', () {
    final t = MiniTicker.tryParse(fixtureRaw('binance_mini_ticker.json'))!;
    expect(t.pair, 'BTCUSDT');
    expect(t.base, 'BTC');
    expect(t.close, 49850.12);
    expect(t.changePercent, closeTo((49850.12 - 47643.50) / 47643.50 * 100, 1e-9));
  });

  test('unwraps combined-stream envelope', () {
    final inner = fixture('binance_mini_ticker.json');
    final t = MiniTicker.tryParse(jsonEncode({'stream': 'btcusdt@miniTicker', 'data': inner}));
    expect(t?.pair, 'BTCUSDT');
  });

  test('ignores acks and garbage', () {
    expect(MiniTicker.tryParse('{"result":null,"id":1}'), isNull);
    expect(MiniTicker.tryParse('not json'), isNull);
    expect(MiniTicker.tryParse(42), isNull);
  });
}
