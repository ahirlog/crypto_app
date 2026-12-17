import 'dart:math' as math;

import 'package:crypto_app/core/error/error_mapper.dart';
import 'package:crypto_app/core/logging/app_logger.dart';
import 'package:dio/dio.dart';

/// Retries idempotent GETs on transient failures with exponential backoff and
/// jitter, honouring `Retry-After` for HTTP 429.
class RetryInterceptor extends Interceptor {
  RetryInterceptor(
    this._dio, {
    this.maxRetries = 3,
    this.baseDelay = const Duration(milliseconds: 800),
    this.maxDelay = const Duration(seconds: 20),
    Future<void> Function(Duration)? sleep,
    math.Random? random,
  }) : _sleep = sleep ?? Future<void>.delayed,
       _random = random ?? math.Random();

  final Dio _dio;
  final int maxRetries;
  final Duration baseDelay;
  final Duration maxDelay;
  final Future<void> Function(Duration) _sleep;
  final math.Random _random;

  static const _attemptKey = 'retry_attempt';

  static bool isRetryable(DioException e) {
    if (e.requestOptions.method.toUpperCase() != 'GET') return false;
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.connectionError:
      case DioExceptionType.transformTimeout:
        return true;
      case DioExceptionType.badResponse:
        final s = e.response?.statusCode ?? 0;
        return s == 429 || s == 408 || (s >= 500 && s != 501);
      case DioExceptionType.cancel:
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return false;
    }
  }

  Duration delayFor(DioException e, int attempt) {
    final retryAfter = ErrorMapper.parseRetryAfter(e.response?.headers.value('retry-after'));
    if (retryAfter != null) return retryAfter > maxDelay ? maxDelay : retryAfter;
    final is429 = e.response?.statusCode == 429;
    final base = (is429 ? baseDelay * 4 : baseDelay).inMilliseconds;
    final exp = base * math.pow(2, attempt);
    final jitter = _random.nextDouble() * base;
    return Duration(milliseconds: math.min(exp + jitter, maxDelay.inMilliseconds.toDouble()).round());
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final attempt = (err.requestOptions.extra[_attemptKey] as int?) ?? 0;
    if (attempt >= maxRetries || !isRetryable(err) || (err.requestOptions.cancelToken?.isCancelled ?? false)) {
      handler.next(err);
      return;
    }
    final delay = delayFor(err, attempt);
    AppLogger.d('retry #${attempt + 1} ${err.requestOptions.path} in ${delay.inMilliseconds}ms', tag: 'http');
    await _sleep(delay);
    final options = err.requestOptions..extra[_attemptKey] = attempt + 1;
    try {
      final response = await _dio.fetch<Object?>(options);
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    }
  }
}
