import 'dart:math' as math;

import 'package:crypto_app/core/network/interceptors/retry_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _err(DioExceptionType type, {int? status, String method = 'GET', String? retryAfter}) {
  final o = RequestOptions(path: '/x', method: method);
  return DioException(
    requestOptions: o,
    type: type,
    response: status == null
        ? null
        : Response<void>(
            requestOptions: o,
            statusCode: status,
            headers: Headers.fromMap({
              if (retryAfter != null) 'retry-after': [retryAfter],
            }),
          ),
  );
}

void main() {
  test('retryable classification', () {
    expect(RetryInterceptor.isRetryable(_err(DioExceptionType.connectionTimeout)), isTrue);
    expect(RetryInterceptor.isRetryable(_err(DioExceptionType.badResponse, status: 503)), isTrue);
    expect(RetryInterceptor.isRetryable(_err(DioExceptionType.badResponse, status: 429)), isTrue);
    expect(RetryInterceptor.isRetryable(_err(DioExceptionType.badResponse, status: 404)), isFalse);
    expect(RetryInterceptor.isRetryable(_err(DioExceptionType.connectionTimeout, method: 'POST')), isFalse);
  });

  test('backoff grows exponentially and honours Retry-After', () {
    final i = RetryInterceptor(Dio(), random: math.Random(1), baseDelay: const Duration(milliseconds: 100));
    final e = _err(DioExceptionType.badResponse, status: 500);
    final d0 = i.delayFor(e, 0);
    final d2 = i.delayFor(e, 2);
    expect(d2, greaterThan(d0));
    expect(i.delayFor(_err(DioExceptionType.badResponse, status: 429, retryAfter: '3'), 0), const Duration(seconds: 3));
  });

  test('delay is capped', () {
    final i = RetryInterceptor(Dio(), maxDelay: const Duration(seconds: 2));
    expect(
      i.delayFor(_err(DioExceptionType.badResponse, status: 500), 20),
      lessThanOrEqualTo(const Duration(seconds: 2)),
    );
  });
}
