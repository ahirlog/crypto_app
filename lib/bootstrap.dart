import 'package:crypto_app/app/app.dart';
import 'package:crypto_app/core/logging/app_logger.dart';
import 'package:crypto_app/core/logging/riverpod_logger.dart';
import 'package:crypto_app/core/notifications/notification_service.dart';
import 'package:crypto_app/core/providers.dart';
import 'package:crypto_app/core/storage/app_storage.dart';
import 'package:crypto_app/core/storage/migrations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

/// Initialises platform services, then runs the app.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppLogger.e('Flutter error', error: details.exception, stackTrace: details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.e('Uncaught error', error: error, stackTrace: stack);
    return true;
  };
  if (kReleaseMode) {
    ErrorWidget.builder = (details) => const Material(
      color: Colors.transparent,
      child: Center(child: Icon(Icons.broken_image_outlined, color: Colors.grey)),
    );
  }

  await Hive.initFlutter();
  final storage = await AppStorage.open();
  await StorageMigrations.run(storage);

  final notifications = NotificationService();
  await notifications.init();

  runApp(
    ProviderScope(
      overrides: [
        appStorageProvider.overrideWithValue(storage),
        notificationServiceProvider.overrideWithValue(notifications),
      ],
      observers: [if (kDebugMode) const RiverpodLogger()],
      // Networking already retries with backoff; avoid double retries.
      retry: (_, _) => null,
      child: const App(),
    ),
  );
}
