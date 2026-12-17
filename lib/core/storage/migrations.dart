import 'dart:convert';

import 'package:crypto_app/core/logging/app_logger.dart';
import 'package:crypto_app/core/storage/app_storage.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

/// Schema migrations, run once at startup before providers read storage.
abstract final class StorageMigrations {
  static const currentVersion = 2;

  static Future<void> run(AppStorage storage) async {
    final version = int.tryParse(storage.meta.get(MetaKeys.schemaVersion) ?? '') ?? 1;
    if (version < 2) await _v1ToV2(storage);
    await storage.meta.put(MetaKeys.schemaVersion, '$currentVersion');
  }

  /// v1 (CoinAPI prototype) stored typed `CoinModel`s (typeId 0) in `coins`
  /// and favourite *symbols* in `favorites`. Drop the cache, keep favourites
  /// for later symbol → CoinGecko id mapping.
  static Future<void> _v1ToV2(AppStorage storage) async {
    try {
      await Hive.deleteBoxFromDisk('coins');
    } catch (e) {
      AppLogger.w('could not delete legacy coins box', error: e);
    }
    try {
      if (await Hive.boxExists('favorites')) {
        final box = await Hive.openBox<String>('favorites');
        final symbols = box.values.toList();
        if (symbols.isNotEmpty) {
          await storage.meta.put(MetaKeys.legacyFavorites, jsonEncode(symbols));
        }
        await box.deleteFromDisk();
      }
    } catch (e) {
      AppLogger.w('could not migrate legacy favourites', error: e);
    }
  }
}
