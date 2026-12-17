import 'dart:async';
import 'dart:convert';

import 'package:async/async.dart';
import 'package:crypto_app/core/realtime/binance_ticker_socket.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_channel/stream_channel.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../helpers/fixtures.dart';

class _FakeSink extends DelegatingStreamSink<Object?> implements WebSocketSink {
  _FakeSink(this.controller) : super(controller);
  final StreamController<Object?> controller;
  @override
  Future<void> close([int? closeCode, String? closeReason]) => controller.close();
}

class FakeChannel extends StreamChannelMixin<Object?> implements WebSocketChannel {
  final incoming = StreamController<Object?>();
  final outgoing = StreamController<Object?>();
  late final sent = <Map<String, Object?>>[];
  late final _sink = _FakeSink(outgoing);

  FakeChannel() {
    outgoing.stream.listen((m) => sent.add(jsonDecode(m! as String) as Map<String, Object?>));
  }

  @override
  Stream<Object?> get stream => incoming.stream;
  @override
  WebSocketSink get sink => _sink;
  @override
  Future<void> get ready => Future.value();
  @override
  int? get closeCode => null;
  @override
  String? get closeReason => null;
  @override
  String? get protocol => null;
}

void main() {
  late FakeChannel channel;
  late BinanceTickerSocket socket;
  var connects = 0;

  setUp(() {
    connects = 0;
    channel = FakeChannel();
    socket = BinanceTickerSocket(
      uri: Uri.parse('wss://example.test/ws'),
      connector: (_) {
        connects++;
        return channel;
      },
    );
  });

  tearDown(() => socket.dispose());

  Set<String> subscribed() {
    final s = <String>{};
    for (final m in channel.sent) {
      final params = (m['params']! as List).cast<String>();
      m['method'] == 'SUBSCRIBE' ? s.addAll(params) : s.removeAll(params);
    }
    return s;
  }

  test('connects lazily and subscribes desired streams', () async {
    socket.setSymbols({'btc', 'ETH'});
    await pumpEventQueue();
    expect(connects, 1);
    expect(subscribed(), {'btcusdt@miniTicker', 'ethusdt@miniTicker'});
  });

  test('diffs symbol changes into SUBSCRIBE / UNSUBSCRIBE', () async {
    socket.setSymbols({'BTC', 'ETH'});
    await pumpEventQueue();
    socket.setSymbols({'BTC', 'SOL'});
    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect(subscribed(), {'btcusdt@miniTicker', 'solusdt@miniTicker'});
    expect(connects, 1);
  });

  test('emits parsed ticks and goes live', () async {
    socket.setSymbols({'BTC'});
    await pumpEventQueue();
    final tick = socket.ticks.first;
    channel.incoming.add(fixtureRaw('binance_mini_ticker.json'));
    expect((await tick).base, 'BTC');
    expect(socket.status, SocketStatus.live);
  });

  test('pause closes the connection; resume reconnects', () async {
    socket.setSymbols({'BTC'});
    await pumpEventQueue();
    socket.pause();
    expect(socket.status, SocketStatus.paused);
    channel = FakeChannel();
    socket.resume();
    await pumpEventQueue();
    expect(connects, 2);
    expect(subscribed(), {'btcusdt@miniTicker'});
  });
}
