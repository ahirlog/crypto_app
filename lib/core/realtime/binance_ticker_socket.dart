import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto_app/core/logging/app_logger.dart';
import 'package:crypto_app/core/realtime/mini_ticker.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

enum SocketStatus {
  /// No symbols requested or live updates disabled.
  idle,
  connecting,
  live,

  /// Repeated failures: app falls back to REST polling while retrying.
  degraded,
  paused,
}

typedef SocketConnector = WebSocketChannel Function(Uri uri);

/// Single multiplexed Binance market-data WebSocket with dynamic
/// SUBSCRIBE/UNSUBSCRIBE, exponential reconnect and lifecycle pausing.
class BinanceTickerSocket {
  BinanceTickerSocket({required Uri uri, SocketConnector? connector, this.maxBackoff = const Duration(seconds: 30)})
    : _uri = uri,
      _connector = connector ?? WebSocketChannel.connect;

  final Uri _uri;
  final SocketConnector _connector;
  final Duration maxBackoff;

  /// Binance allows 5 incoming control messages / second / connection.
  static const _controlInterval = Duration(milliseconds: 250);
  static const _batchSize = 100;

  /// Binance drops connections after 24h; reconnect proactively before.
  static const _maxConnectionAge = Duration(hours: 23);

  final _ticks = StreamController<MiniTicker>.broadcast();
  final _statusController = StreamController<SocketStatus>.broadcast();

  WebSocketChannel? _channel;
  StreamSubscription<Object?>? _sub;
  Timer? _reconnectTimer;
  Timer? _ageTimer;
  Timer? _controlTimer;
  final _controlQueue = <String>[];

  Set<String> _desired = {};
  final Set<String> _active = {};
  int _failures = 0;
  int _messageId = 0;
  bool _paused = false;
  bool _disposed = false;
  SocketStatus _status = SocketStatus.idle;

  Stream<MiniTicker> get ticks => _ticks.stream;
  Stream<SocketStatus> get statusStream => _statusController.stream;
  SocketStatus get status => _status;
  Set<String> get subscribedPairs => Set.unmodifiable(_active);

  static String streamName(String base) => '${base.toLowerCase()}usdt@miniTicker';

  /// Declares the set of base symbols (e.g. `BTC`) that should stream.
  void setSymbols(Set<String> bases) {
    if (_disposed) return;
    _desired = bases.map((b) => b.toUpperCase()).toSet();
    if (_desired.isEmpty) {
      _close();
      _setStatus(_paused ? SocketStatus.paused : SocketStatus.idle);
      return;
    }
    if (_paused) return;
    if (_channel == null) {
      _connect();
    } else {
      _syncSubscriptions();
    }
  }

  void pause() {
    if (_paused || _disposed) return;
    _paused = true;
    _close();
    _setStatus(SocketStatus.paused);
  }

  void resume() {
    if (!_paused || _disposed) return;
    _paused = false;
    _failures = 0;
    setSymbols(_desired);
  }

  Future<void> dispose() async {
    _disposed = true;
    _close();
    await _ticks.close();
    await _statusController.close();
  }

  // ---------------------------------------------------------------------------

  void _setStatus(SocketStatus s) {
    if (_status == s || _statusController.isClosed) return;
    _status = s;
    _statusController.add(s);
  }

  Future<void> _connect() async {
    _reconnectTimer?.cancel();
    if (_disposed || _paused || _desired.isEmpty) return;
    _setStatus(_failures >= 3 ? SocketStatus.degraded : SocketStatus.connecting);
    final channel = _connector(_uri);
    _channel = channel;
    try {
      await channel.ready;
    } catch (e) {
      if (!identical(_channel, channel)) return;
      AppLogger.w('socket connect failed', tag: 'ws', error: e);
      _scheduleReconnect();
      return;
    }
    if (!identical(_channel, channel) || _disposed) return;
    _sub = channel.stream.listen(
      _onMessage,
      onError: (Object e) {
        AppLogger.w('socket error', tag: 'ws', error: e);
        if (identical(_channel, channel)) _scheduleReconnect();
      },
      onDone: () {
        if (identical(_channel, channel)) _scheduleReconnect();
      },
      cancelOnError: true,
    );
    _active.clear();
    _syncSubscriptions();
    _ageTimer?.cancel();
    _ageTimer = Timer(_maxConnectionAge, () {
      _close();
      _connect();
    });
  }

  void _onMessage(Object? raw) {
    final tick = MiniTicker.tryParse(raw);
    if (tick == null) return;
    if (_status != SocketStatus.live) {
      _failures = 0;
      _setStatus(SocketStatus.live);
    }
    if (!_ticks.isClosed) _ticks.add(tick);
  }

  void _syncSubscriptions() {
    final wanted = _desired.map(streamName).toSet();
    final toAdd = wanted.difference(_active).toList();
    final toRemove = _active.difference(wanted).toList();
    for (var i = 0; i < toRemove.length; i += _batchSize) {
      _enqueue('UNSUBSCRIBE', toRemove.sublist(i, math.min(i + _batchSize, toRemove.length)));
    }
    for (var i = 0; i < toAdd.length; i += _batchSize) {
      _enqueue('SUBSCRIBE', toAdd.sublist(i, math.min(i + _batchSize, toAdd.length)));
    }
    _active
      ..removeAll(toRemove)
      ..addAll(toAdd);
  }

  void _enqueue(String method, List<String> params) {
    _controlQueue.add(jsonEncode({'method': method, 'params': params, 'id': ++_messageId}));
    _controlTimer ??= Timer.periodic(_controlInterval, (_) => _flushControl());
    _flushControl();
  }

  void _flushControl() {
    final channel = _channel;
    if (channel == null || _controlQueue.isEmpty) {
      _controlTimer?.cancel();
      _controlTimer = null;
      return;
    }
    channel.sink.add(_controlQueue.removeAt(0));
  }

  void _scheduleReconnect() {
    _close();
    if (_disposed || _paused || _desired.isEmpty) return;
    _failures++;
    final seconds = math.min(math.pow(2, _failures - 1).toInt(), maxBackoff.inSeconds);
    _setStatus(_failures >= 3 ? SocketStatus.degraded : SocketStatus.connecting);
    AppLogger.d('reconnect in ${seconds}s (failures=$_failures)', tag: 'ws');
    _reconnectTimer = Timer(Duration(seconds: seconds), _connect);
  }

  void _close() {
    _reconnectTimer?.cancel();
    _ageTimer?.cancel();
    _controlTimer?.cancel();
    _controlTimer = null;
    _controlQueue.clear();
    unawaited(_sub?.cancel());
    _sub = null;
    unawaited(_channel?.sink.close().catchError((_) {}));
    _channel = null;
    _active.clear();
  }
}
