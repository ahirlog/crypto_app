import 'package:hive_ce_flutter/hive_ce_flutter.dart';

/// Box names. All boxes store JSON strings (no TypeAdapters / typeIds to
/// maintain across schema changes).
abstract final class StorageBoxes {
  static const cache = 'cache_v2';
  static const settings = 'settings';
  static const watchlist = 'watchlist';
  static const portfolio = 'portfolio';
  static const alerts = 'alerts';
  static const meta = 'meta';
}

abstract final class MetaKeys {
  static const schemaVersion = 'schema_version';
  static const legacyFavorites = 'legacy_favorites';
  static const recentSearches = 'recent_searches';
}

/// Opened Hive boxes, injected into providers through a ProviderScope
/// override so tests can supply temporary boxes.
class AppStorage {
  const AppStorage({
    required this.cache,
    required this.settings,
    required this.watchlist,
    required this.portfolio,
    required this.alerts,
    required this.meta,
  });

  final Box<String> cache;
  final Box<String> settings;
  final Box<String> watchlist;
  final Box<String> portfolio;
  final Box<String> alerts;
  final Box<String> meta;

  static Future<AppStorage> open() async {
    return AppStorage(
      cache: await Hive.openBox<String>(StorageBoxes.cache),
      settings: await Hive.openBox<String>(StorageBoxes.settings),
      watchlist: await Hive.openBox<String>(StorageBoxes.watchlist),
      portfolio: await Hive.openBox<String>(StorageBoxes.portfolio),
      alerts: await Hive.openBox<String>(StorageBoxes.alerts),
      meta: await Hive.openBox<String>(StorageBoxes.meta),
    );
  }
}
