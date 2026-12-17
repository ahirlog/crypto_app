import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

extension CacheForRef on Ref {
  /// Keeps an auto-dispose provider alive for [duration] after its last
  /// listener leaves, so quickly re-opening a screen is instant.
  void cacheFor(Duration duration) {
    final link = keepAlive();
    Timer? timer;
    onCancel(() => timer = Timer(duration, link.close));
    onResume(() => timer?.cancel());
    onDispose(() => timer?.cancel());
  }
}
