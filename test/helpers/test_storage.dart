import 'dart:io';

import 'package:crypto_app/core/storage/app_storage.dart';
import 'package:hive_ce/hive_ce.dart';

/// Real Hive boxes in a temp directory (fast, no mocks needed).
Future<AppStorage> openTestStorage() async {
  final dir = await Directory.systemTemp.createTemp('crypto_app_test');
  Hive.init(dir.path);
  final suffix = DateTime.now().microsecondsSinceEpoch;
  Future<Box<String>> open(String name) => Hive.openBox<String>('${name}_$suffix');
  return AppStorage(
    cache: await open(StorageBoxes.cache),
    settings: await open(StorageBoxes.settings),
    watchlist: await open(StorageBoxes.watchlist),
    portfolio: await open(StorageBoxes.portfolio),
    alerts: await open(StorageBoxes.alerts),
    meta: await open(StorageBoxes.meta),
  );
}
