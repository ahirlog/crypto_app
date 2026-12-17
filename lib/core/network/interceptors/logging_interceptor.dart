import 'package:crypto_app/core/logging/app_logger.dart';
import 'package:dio/dio.dart';

/// Concise one-line request logging (registered only in debug builds).
class LoggingInterceptor extends Interceptor {
  static const _startKey = 'log_start';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startKey] = DateTime.now();
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    AppLogger.d('${response.statusCode} ${_describe(response.requestOptions)}', tag: 'http');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppLogger.d('ERR ${err.response?.statusCode ?? err.type.name} ${_describe(err.requestOptions)}', tag: 'http');
    handler.next(err);
  }

  String _describe(RequestOptions o) {
    final start = o.extra[_startKey];
    final ms = start is DateTime ? DateTime.now().difference(start).inMilliseconds : -1;
    return '${o.method} ${o.uri.path}${o.uri.hasQuery ? '?${o.uri.query}' : ''} (${ms}ms)';
  }
}
