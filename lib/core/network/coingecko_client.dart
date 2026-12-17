import 'package:crypto_app/core/error/app_exception.dart';
import 'package:crypto_app/core/error/error_mapper.dart';
import 'package:dio/dio.dart';

/// Thin typed wrapper around the CoinGecko v3 REST API.
///
/// Returns decoded JSON so repositories can cache the raw payload and parse
/// it into DTOs. Every failure is converted into an [AppException].
class CoinGeckoClient {
  CoinGeckoClient(this._dio);
  final Dio _dio;

  Future<Object?> _get(String path, {Map<String, Object?>? query, CancelToken? cancelToken}) async {
    try {
      final response = await _dio.get<Object?>(path, queryParameters: query, cancelToken: cancelToken);
      return response.data;
    } on DioException catch (e, st) {
      Error.throwWithStackTrace(ErrorMapper.fromDio(e), st);
    } on AppException {
      rethrow;
    } catch (e, st) {
      Error.throwWithStackTrace(ErrorMapper.map(e), st);
    }
  }

  Future<Object?> markets({
    required String currency,
    int page = 1,
    int perPage = 100,
    List<String>? ids,
    CancelToken? cancelToken,
  }) => _get(
    '/coins/markets',
    query: {
      'vs_currency': currency,
      'order': 'market_cap_desc',
      'per_page': perPage,
      'page': page,
      'sparkline': true,
      'price_change_percentage': '1h,24h,7d',
      if (ids != null && ids.isNotEmpty) 'ids': ids.join(','),
    },
    cancelToken: cancelToken,
  );

  Future<Object?> coin(String id) => _get(
    '/coins/$id',
    query: {
      'localization': false,
      'tickers': false,
      'community_data': false,
      'developer_data': false,
      'sparkline': false,
    },
  );

  Future<Object?> marketChart(String id, {required String currency, required String days}) =>
      _get('/coins/$id/market_chart', query: {'vs_currency': currency, 'days': days});

  Future<Object?> ohlc(String id, {required String currency, required String days}) =>
      _get('/coins/$id/ohlc', query: {'vs_currency': currency, 'days': days});

  Future<Object?> global() => _get('/global');

  Future<Object?> trending() => _get('/search/trending');

  Future<Object?> search(String query, {CancelToken? cancelToken}) =>
      _get('/search', query: {'query': query}, cancelToken: cancelToken);

  Future<Object?> simplePrice({required List<String> ids, required List<String> currencies}) =>
      _get('/simple/price', query: {'ids': ids.join(','), 'vs_currencies': currencies.join(',')});
}
