import 'dart:async' as async;
import 'dart:io';

import 'package:crypto_app/core/error/app_exception.dart';
import 'package:dio/dio.dart';

/// Converts arbitrary thrown objects into [AppException]s.
abstract final class ErrorMapper {
  static AppException map(Object error) {
    return switch (error) {
      AppException() => error,
      DioException() => fromDio(error),
      SocketException() => NetworkException(error.message, error),
      HttpException() => NetworkException(error.message, error),
      async.TimeoutException() => const TimeoutException(),
      FormatException() => ParseException(error.message, cause: error),
      TypeError() => ParseException('Unexpected data shape: $error', cause: error),
      _ => UnknownException(error.toString(), cause: error),
    };
  }

  static AppException fromDio(DioException e) {
    final inner = e.error;
    if (inner is AppException) return inner;
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const TimeoutException();
      case DioExceptionType.connectionError:
        return NetworkException(e.message ?? 'Connection error', e);
      case DioExceptionType.cancel:
        return UnknownException('Request cancelled', cause: e);
      case DioExceptionType.badCertificate:
        return const ServerException(495, 'Bad certificate');
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode ?? 500;
        if (status == 429) {
          return RateLimitException(retryAfter: parseRetryAfter(e.response?.headers.value('retry-after')));
        }
        if (status == 404) return const NotFoundException();
        return ServerException(status, e.response?.statusMessage ?? 'HTTP $status');
      case DioExceptionType.unknown:
        if (inner is SocketException) return NetworkException(inner.message, inner);
        return UnknownException(e.message ?? inner.toString(), cause: e);
    }
  }

  static Duration? parseRetryAfter(String? header) {
    if (header == null) return null;
    final seconds = int.tryParse(header.trim());
    if (seconds != null) return Duration(seconds: seconds);
    try {
      final date = HttpDate.parse(header);
      final diff = date.difference(DateTime.now());
      return diff.isNegative ? Duration.zero : diff;
    } on FormatException {
      return null;
    }
  }
}
