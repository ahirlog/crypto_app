import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:crypto_app/core/config/app_config.dart';
import 'package:crypto_app/core/config/env.dart';
import 'package:crypto_app/core/network/coingecko_client.dart';
import 'package:crypto_app/core/network/interceptors/api_key_interceptor.dart';
import 'package:crypto_app/core/network/interceptors/logging_interceptor.dart';
import 'package:crypto_app/core/network/interceptors/rate_limit_interceptor.dart';
import 'package:crypto_app/core/network/interceptors/retry_interceptor.dart';
import 'package:crypto_app/core/network/token_bucket.dart';
import 'package:crypto_app/core/notifications/notification_service.dart';
import 'package:crypto_app/core/realtime/binance_ticker_socket.dart';
import 'package:crypto_app/core/storage/app_storage.dart';
import 'package:crypto_app/core/storage/cache_store.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'providers.g.dart';

/// Opened Hive boxes. Overridden in `bootstrap.dart` (and in tests).
@Riverpod(keepAlive: true)
AppStorage appStorage(Ref ref) => throw UnimplementedError('appStorageProvider must be overridden');

/// Initialised notification service. Overridden in `bootstrap.dart`.
@Riverpod(keepAlive: true)
NotificationService notificationService(Ref ref) =>
    throw UnimplementedError('notificationServiceProvider must be overridden');

@Riverpod(keepAlive: true)
CacheStore cacheStore(Ref ref) => CacheStore(ref.watch(appStorageProvider).cache);

@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.coinGeckoBaseUrl,
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Accept': 'application/json'},
    ),
  );
  // Free tier ≈ 5–30 req/min: burst of 5, then one request every 2.5s
  // (or faster with a demo key).
  final bucket = TokenBucket(
    capacity: 5,
    refillEvery: Env.hasCoinGeckoKey ? const Duration(milliseconds: 2100) : const Duration(milliseconds: 2500),
  );
  dio.interceptors.addAll([
    ApiKeyInterceptor(),
    RateLimitInterceptor(bucket),
    RetryInterceptor(dio),
    if (kDebugMode) LoggingInterceptor(),
  ]);
  ref.onDispose(dio.close);
  return dio;
}

@Riverpod(keepAlive: true)
CoinGeckoClient coinGeckoClient(Ref ref) => CoinGeckoClient(ref.watch(dioProvider));

@Riverpod(keepAlive: true)
BinanceTickerSocket binanceSocket(Ref ref) {
  final socket = BinanceTickerSocket(uri: Uri.parse(Env.binanceWsUrl));
  ref.onDispose(socket.dispose);
  return socket;
}

@Riverpod(keepAlive: true)
Stream<SocketStatus> socketStatus(Ref ref) async* {
  final socket = ref.watch(binanceSocketProvider);
  yield socket.status;
  yield* socket.statusStream;
}

/// `true` when any network interface is up.
@Riverpod(keepAlive: true)
Stream<bool> connectivity(Ref ref) async* {
  final c = Connectivity();
  bool online(List<ConnectivityResult> r) => r.any((x) => x != ConnectivityResult.none);
  try {
    yield online(await c.checkConnectivity());
  } catch (_) {
    yield true;
  }
  yield* c.onConnectivityChanged.map(online).distinct();
}
