import 'dart:convert';

import 'package:crypto_app/core/providers.dart';
import 'package:crypto_app/core/storage/app_storage.dart';
import 'package:crypto_app/features/market/domain/coin.dart';
import 'package:crypto_app/features/market/presentation/providers/market_providers.dart';
import 'package:crypto_app/features/search/domain/search_result.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'search_providers.g.dart';

@riverpod
class SearchQuery extends _$SearchQuery {
  @override
  String build() => '';

  // ignore: use_setters_to_change_properties
  void set(String q) => state = q;
}

/// Instant matches from already-loaded markets.
@riverpod
List<SearchResult> localSearch(Ref ref) {
  final q = ref.watch(searchQueryProvider).trim().toLowerCase();
  if (q.isEmpty) return const [];
  final coins = ref.watch(marketsControllerProvider.select((s) => s.value?.coins)) ?? const <Coin>[];
  int score(Coin c) {
    final sym = c.symbol.toLowerCase();
    final name = c.name.toLowerCase();
    if (sym == q) return 0;
    if (sym.startsWith(q)) return 1;
    if (name.startsWith(q)) return 2;
    if (name.contains(q) || sym.contains(q)) return 3;
    return 99;
  }

  final matches = coins.where((c) => score(c) < 99).toList()
    ..sort((a, b) {
      final s = score(a).compareTo(score(b));
      return s != 0 ? s : (a.rank ?? 9999).compareTo(b.rank ?? 9999);
    });
  return [
    for (final c in matches.take(8))
      SearchResult(id: c.id, name: c.name, symbol: c.symbol, image: c.image, rank: c.rank),
  ];
}

/// Debounced CoinGecko search (≥ 2 chars), cancelling superseded requests.
@riverpod
Future<List<SearchResult>> remoteSearch(Ref ref) async {
  final q = ref.watch(searchQueryProvider).trim();
  if (q.length < 2) return const [];
  var disposed = false;
  final token = CancelToken();
  ref.onDispose(() {
    disposed = true;
    token.cancel();
  });
  await Future<void>.delayed(const Duration(milliseconds: 400));
  if (disposed) return const [];
  return ref.read(marketRepositoryProvider).search(q, cancelToken: token);
}

/// Local results first, then remote ones not already shown.
@riverpod
AsyncValue<List<SearchResult>> searchResults(Ref ref) {
  final local = ref.watch(localSearchProvider);
  final remote = ref.watch(remoteSearchProvider);
  final seen = local.map((r) => r.id).toSet();
  final merged = [...local, ...?remote.value?.where((r) => !seen.contains(r.id)).take(25)];
  if (remote.isLoading && merged.isEmpty) return const AsyncLoading();
  if (remote.hasError && merged.isEmpty) return AsyncError(remote.error!, remote.stackTrace ?? StackTrace.current);
  return AsyncData(merged);
}

@Riverpod(keepAlive: true)
class RecentSearches extends _$RecentSearches {
  static const _max = 8;

  @override
  List<SearchResult> build() {
    final raw = ref.watch(appStorageProvider).meta.get(MetaKeys.recentSearches);
    if (raw == null) return const [];
    try {
      return (jsonDecode(raw) as List).map((e) => SearchResult.fromJson(e as Map<String, Object?>)).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> add(SearchResult r) => _save([r, ...state.where((x) => x.id != r.id)].take(_max).toList());
  Future<void> remove(String id) => _save(state.where((x) => x.id != id).toList());
  Future<void> clear() => _save(const []);

  Future<void> _save(List<SearchResult> list) async {
    state = list;
    await ref
        .read(appStorageProvider)
        .meta
        .put(MetaKeys.recentSearches, jsonEncode(list.map((e) => e.toJson()).toList()));
  }
}
