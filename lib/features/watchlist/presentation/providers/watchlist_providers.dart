import 'dart:convert';

import 'package:crypto_app/core/providers.dart';
import 'package:crypto_app/core/storage/app_storage.dart';
import 'package:crypto_app/core/utils/ref_cache.dart';
import 'package:crypto_app/features/market/domain/coin.dart';
import 'package:crypto_app/features/market/presentation/providers/market_providers.dart';
import 'package:crypto_app/features/settings/presentation/providers/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'watchlist_providers.g.dart';

/// Ordered list of watched CoinGecko ids.
@Riverpod(keepAlive: true)
class WatchlistController extends _$WatchlistController {
  static const _key = 'ids';

  AppStorage get _storage => ref.read(appStorageProvider);

  @override
  List<String> build() {
    final raw = ref.watch(appStorageProvider).watchlist.get(_key);
    if (raw == null) return const [];
    try {
      return (jsonDecode(raw) as List).cast<String>();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _save(List<String> ids) async {
    state = List.unmodifiable(ids);
    await _storage.watchlist.put(_key, jsonEncode(ids));
  }

  /// Returns `true` when the coin is now watched.
  Future<bool> toggle(String id) async {
    final next = [...state];
    final added = !next.remove(id);
    if (added) next.insert(0, id);
    await _save(next);
    return added;
  }

  Future<void> remove(String id) => _save([...state]..remove(id));

  Future<void> insert(String id, int index) {
    final next = [...state]..remove(id);
    next.insert(index.clamp(0, next.length), id);
    return _save(next);
  }

  Future<void> reorder(int oldIndex, int newIndex) {
    final next = [...state];
    final item = next.removeAt(oldIndex);
    next.insert(newIndex > oldIndex ? newIndex - 1 : newIndex, item);
    return _save(next);
  }

  /// v1 stored ticker symbols (CoinAPI). Map them to CoinGecko ids using the
  /// highest-ranked coin with that symbol, once.
  Future<void> migrateLegacy(List<Coin> coins) async {
    final raw = _storage.meta.get(MetaKeys.legacyFavorites);
    if (raw == null || coins.isEmpty) return;
    final symbols = (jsonDecode(raw) as List).cast<String>().map((s) => s.toUpperCase()).toSet();
    final ids = <String>[];
    for (final s in symbols) {
      for (final c in coins) {
        if (c.ticker == s) {
          ids.add(c.id);
          break;
        }
      }
    }
    await _save({...state, ...ids}.toList());
    await _storage.meta.delete(MetaKeys.legacyFavorites);
  }
}

@riverpod
bool isWatched(Ref ref, String id) => ref.watch(watchlistControllerProvider.select((ids) => ids.contains(id)));

/// Market data for watched coins, in watchlist order. Uses the loaded
/// markets list first and fetches only what's missing.
@riverpod
Future<List<Coin>> watchlistCoins(Ref ref) async {
  ref.cacheFor(const Duration(minutes: 2));
  final ids = ref.watch(watchlistControllerProvider);
  if (ids.isEmpty) return const [];
  final currency = ref.watch(currencyProvider);
  final market = ref.watch(marketsControllerProvider.select((s) => s.value?.coins)) ?? const <Coin>[];
  final byId = {for (final c in market) c.id: c};
  final missing = ids.where((id) => !byId.containsKey(id)).toList();
  if (missing.isNotEmpty) {
    final r = await ref.read(marketRepositoryProvider).getCoinsByIds(missing, currency: currency);
    for (final c in r.data) {
      byId[c.id] = c;
    }
  }
  return [for (final id in ids) ?byId[id]];
}
