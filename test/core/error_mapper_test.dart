import 'dart:io';

import 'package:crypto_app/core/error/app_exception.dart';
import 'package:crypto_app/core/error/error_mapper.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _bad(int status, {Map<String, List<String>>? headers}) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<void>(requestOptions: options, statusCode: status, headers: Headers.fromMap(headers ?? {})),
  );
}

void main() {
  test('429 → RateLimitException with Retry-After', () {
    final e = ErrorMapper.map(
      _bad(
        429,
        headers: {
          'retry-after': ['12'],
        },
      ),
    );
    expect(e, isA<RateLimitException>());
    expect((e as RateLimitException).retryAfter, const Duration(seconds: 12));
  });

  test('404 → NotFoundException (not retryable)', () {
    final e = ErrorMapper.map(_bad(404));
    expect(e, isA<NotFoundException>());
    expect(e.isRetryable, isFalse);
  });

  test('5xx → ServerException with status', () {
    expect(ErrorMapper.map(_bad(503)), isA<ServerException>().having((e) => e.statusCode, 'status', 503));
  });

  test('timeouts and connection errors', () {
    final o = RequestOptions(path: '/');
    expect(
      ErrorMapper.map(DioException(requestOptions: o, type: DioExceptionType.receiveTimeout)),
      isA<TimeoutException>(),
    );
    expect(
      ErrorMapper.map(DioException(requestOptions: o, type: DioExceptionType.connectionError)),
      isA<NetworkException>(),
    );
    expect(ErrorMapper.map(const SocketException('down')), isA<NetworkException>());
  });

  test('format / type errors → ParseException', () {
    expect(ErrorMapper.map(const FormatException('bad')), isA<ParseException>());
  });
}
