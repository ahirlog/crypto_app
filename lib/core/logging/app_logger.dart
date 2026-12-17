import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Lightweight leveled logger. Debug/info are stripped in release builds.
abstract final class AppLogger {
  static void d(String message, {String tag = 'app'}) {
    if (kDebugMode) developer.log(message, name: tag, level: 500);
  }

  static void i(String message, {String tag = 'app'}) {
    if (kDebugMode) developer.log(message, name: tag, level: 800);
  }

  static void w(String message, {String tag = 'app', Object? error}) {
    developer.log(message, name: tag, level: 900, error: error);
  }

  static void e(String message, {String tag = 'app', Object? error, StackTrace? stackTrace}) {
    developer.log(message, name: tag, level: 1000, error: error, stackTrace: stackTrace);
  }
}
