import 'dart:convert';

import 'package:crypto_app/core/logging/app_logger.dart';
import 'package:hive_ce/hive_ce.dart';

/// Typed JSON collection over a `Box<String>` keyed by entity id.
class LocalCollection<T> {
  LocalCollection(this._box, {required this.fromJson, required this.toJson, required this.idOf});

  final Box<String> _box;
  final T Function(Map<String, Object?>) fromJson;
  final Map<String, Object?> Function(T) toJson;
  final String Function(T) idOf;

  List<T> all() {
    final out = <T>[];
    for (final raw in _box.values) {
      try {
        out.add(fromJson(jsonDecode(raw) as Map<String, Object?>));
      } catch (e) {
        AppLogger.w('skipping corrupt record', error: e);
      }
    }
    return out;
  }

  Future<void> put(T item) => _box.put(idOf(item), jsonEncode(toJson(item)));
  Future<void> delete(String id) => _box.delete(id);
  Future<void> clear() => _box.clear();
}
