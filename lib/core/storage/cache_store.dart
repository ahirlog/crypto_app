import 'dart:convert';

import 'package:crypto_app/core/error/app_exception.dart';
import 'package:crypto_app/core/error/error_mapper.dart';
import 'package:hive_ce/hive_ce.dart';

/// A value with provenance, so the UI can show "updated 3m ago" / stale hints.
class Cached<T> {
  const Cached(this.data, {required this.fetchedAt, this.isStale = false});
  final T data;
  final DateTime fetchedAt;

  /// True when network failed and this came from an expired cache entry.
  final bool isStale;
}

/// JSON key/value cache with timestamps on top of a Hive box.
class CacheStore {
  CacheStore(this._box, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final Box<String> _box;
  final DateTime Function() _clock;

  ({Object? json, DateTime storedAt})? read(String key) {
    final raw = _box.get(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, Object?>;
      return (json: decoded['d'], storedAt: DateTime.fromMillisecondsSinceEpoch(decoded['t']! as int));
    } catch (_) {
      return null;
    }
  }

  Future<void> write(String key, Object? json) =>
      _box.put(key, jsonEncode({'t': _clock().millisecondsSinceEpoch, 'd': json}));

  Future<void> clear() => _box.clear();

  /// Approximate on-disk payload size in bytes.
  int get approximateBytes => _box.values.fold(0, (sum, v) => sum + v.length);

  /// Cache-aside fetch:
  /// * fresh entry (younger than [ttl]) and not [force] → served from cache;
  /// * otherwise fetch, persist raw JSON, parse;
  /// * fetch fails → serve any cached entry marked stale, or rethrow.
  Future<Cached<T>> fetch<T>({
    required String key,
    required Duration ttl,
    required Future<Object?> Function() remote,
    required T Function(Object? json) parse,
    bool force = false,
  }) async {
    final entry = read(key);
    final now = _clock();
    if (!force && entry != null && now.difference(entry.storedAt) < ttl) {
      try {
        return Cached(parse(entry.json), fetchedAt: entry.storedAt);
      } catch (_) {
        // corrupted / old shape → fall through to network
      }
    }
    try {
      final json = await remote();
      final T data;
      try {
        data = parse(json);
      } catch (e, st) {
        Error.throwWithStackTrace(ParseException('Failed to parse $key', cause: e), st);
      }
      await write(key, json);
      return Cached(data, fetchedAt: now);
    } catch (e, st) {
      final failure = ErrorMapper.map(e);
      if (entry != null && failure is! ParseException) {
        try {
          return Cached(parse(entry.json), fetchedAt: entry.storedAt, isStale: true);
        } catch (_) {}
      }
      Error.throwWithStackTrace(failure, st);
    }
  }

  /// Synchronous peek used for instant first paint (stale-while-revalidate).
  Cached<T>? peek<T>(String key, T Function(Object? json) parse, {Duration? ttl}) {
    final entry = read(key);
    if (entry == null) return null;
    try {
      final stale = ttl != null && _clock().difference(entry.storedAt) >= ttl;
      return Cached(parse(entry.json), fetchedAt: entry.storedAt, isStale: stale);
    } catch (_) {
      return null;
    }
  }
}
