import 'package:crypto_app/core/network/token_bucket.dart';
import 'package:dio/dio.dart';

/// Queues outgoing requests through a [TokenBucket]. A 429 drains the bucket
/// so the burst after it is naturally spread out.
class RateLimitInterceptor extends Interceptor {
  RateLimitInterceptor(this.bucket);
  final TokenBucket bucket;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    await bucket.acquire();
    if (options.cancelToken?.isCancelled ?? false) {
      handler.reject(DioException.requestCancelled(requestOptions: options, reason: 'cancelled while queued'));
      return;
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 429) bucket.drain();
    handler.next(err);
  }
}
