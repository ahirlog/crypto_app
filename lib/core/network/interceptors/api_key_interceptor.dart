import 'package:crypto_app/core/config/env.dart';
import 'package:dio/dio.dart';

/// Attaches the optional CoinGecko demo key.
class ApiKeyInterceptor extends Interceptor {
  ApiKeyInterceptor({String apiKey = Env.coinGeckoApiKey}) : _apiKey = apiKey;
  final String _apiKey;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_apiKey.isNotEmpty) options.headers['x-cg-demo-api-key'] = _apiKey;
    handler.next(options);
  }
}
