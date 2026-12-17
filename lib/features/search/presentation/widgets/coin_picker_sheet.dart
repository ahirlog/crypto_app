import 'package:crypto_app/core/theme/tokens.dart';
import 'package:crypto_app/core/utils/context_ext.dart';
import 'package:crypto_app/features/market/presentation/providers/market_providers.dart';
import 'package:crypto_app/features/search/domain/search_result.dart';
import 'package:crypto_app/features/search/presentation/providers/search_providers.dart';
import 'package:crypto_app/features/search/presentation/widgets/search_result_tile.dart';
import 'package:crypto_app/features/search/presentation/widgets/search_results_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Searchable coin chooser used by the transaction and alert editors.
Future<SearchResult?> pickCoin(BuildContext context) => showModalBottomSheet<SearchResult>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  builder: (_) => const _CoinPicker(),
);

class _CoinPicker extends ConsumerStatefulWidget {
  const _CoinPicker();

  @override
  ConsumerState<_CoinPicker> createState() => _CoinPickerState();
}

class _CoinPickerState extends ConsumerState<_CoinPicker> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => ref.read(searchQueryProvider.notifier).set(''));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final top = ref.watch(visibleMarketCoinsProvider).take(30).toList();
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, controller) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
              child: TextField(
                autofocus: true,
                decoration: InputDecoration(hintText: l10n.searchHint, prefixIcon: const Icon(Icons.search_rounded)),
                onChanged: (v) => ref.read(searchQueryProvider.notifier).set(v),
              ),
            ),
            Expanded(
              child: SearchResultsList(
                controller: controller,
                onSelected: (r) => Navigator.of(context).pop(r),
                emptyBuilder: (context) => ListView.builder(
                  controller: controller,
                  itemCount: top.length,
                  itemBuilder: (context, i) {
                    final c = top[i];
                    final r = SearchResult(id: c.id, name: c.name, symbol: c.symbol, image: c.image, rank: c.rank);
                    return SearchResultTile(result: r, query: '', onTap: () => Navigator.of(context).pop(r));
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
