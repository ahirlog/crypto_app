import 'package:flutter/material.dart';

/// Typed failures surfaced to the presentation layer.
///
/// Every error that leaves the data layer is one of these, so the UI can map
/// them exhaustively to friendly copy and illustrations.
sealed class AppException implements Exception {
  const AppException(this.message, {this.cause});

  /// Developer-facing description (logged, never shown raw to users).
  final String message;
  final Object? cause;

  IconData get icon;

  /// Whether retrying the same request can plausibly succeed.
  bool get isRetryable => true;

  @override
  String toString() => '$runtimeType: $message';
}

final class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection', Object? cause]) : super(cause: cause);
  @override
  IconData get icon => Icons.wifi_off_rounded;
}

final class TimeoutException extends AppException {
  const TimeoutException([super.message = 'Request timed out']);
  @override
  IconData get icon => Icons.hourglass_empty_rounded;
}

final class RateLimitException extends AppException {
  const RateLimitException({this.retryAfter}) : super('Rate limited');
  final Duration? retryAfter;
  @override
  IconData get icon => Icons.speed_rounded;
}

final class ServerException extends AppException {
  const ServerException(this.statusCode, [super.message = 'Server error']);
  final int statusCode;
  @override
  IconData get icon => Icons.cloud_off_rounded;
}

final class NotFoundException extends AppException {
  const NotFoundException([super.message = 'Not found']);
  @override
  IconData get icon => Icons.search_off_rounded;
  @override
  bool get isRetryable => false;
}

final class ParseException extends AppException {
  const ParseException(super.message, {super.cause});
  @override
  IconData get icon => Icons.data_object_rounded;
  @override
  bool get isRetryable => false;
}

final class CacheMissException extends AppException {
  const CacheMissException([super.message = 'Nothing cached yet']);
  @override
  IconData get icon => Icons.inventory_2_outlined;
}

final class UnknownException extends AppException {
  const UnknownException(super.message, {super.cause});
  @override
  IconData get icon => Icons.error_outline_rounded;
}
