import 'package:crypto_app/core/logging/app_logger.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Logs provider failures (debug builds register this observer).
final class RiverpodLogger extends ProviderObserver {
  const RiverpodLogger();

  @override
  void providerDidFail(ProviderObserverContext context, Object error, StackTrace stackTrace) {
    AppLogger.w('${context.provider.name ?? context.provider.runtimeType} failed', tag: 'riverpod', error: error);
  }
}
