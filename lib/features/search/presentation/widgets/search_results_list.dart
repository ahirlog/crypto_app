import 'package:crypto_app/core/motion/staggered_entrance.dart';
import 'package:crypto_app/core/theme/tokens.dart';
import 'package:crypto_app/core/utils/context_ext.dart';
import 'package:crypto_app/core/widgets/state_views.dart';
import 'package:crypto_app/features/search/domain/search_result.dart';
import 'package:crypto_app/features/search/presentation/providers/search_providers.dart';
import 'package:crypto_app/features/search/presentation/widgets/search_result_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Results for the current [searchQueryProvider] (shared by the search
/// screen and coin pickers).
class SearchResultsList extends ConsumerWidget {
  const SearchResultsList({required this.onSelected, this.controller, this.emptyBuilder, super.key});
  final ValueChanged<SearchResult> onSelected;
  final ScrollController? controller;
  final WidgetBuilder? emptyBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final query = ref.watch(searchQueryProvider);
    if (query.trim().isEmpty) return emptyBuilder?.call(context) ?? const SizedBox.shrink();
    final results = ref.watch(searchResultsProvider);
    final remoteLoading = ref.watch(remoteSearchProvider).isLoading && query.trim().length >= 2;
    final list = results.value;
    if (list == null) {
      if (results.hasError) return ErrorView(error: results.error!, compact: true);
      return const Center(
        child: Padding(padding: EdgeInsets.all(AppSpacing.xl), child: CircularProgressIndicator()),
      );
    }
    if (list.isEmpty && !remoteLoading) {
      return EmptyView(
        icon: Icons.search_off_rounded,
        title: l10n.searchNoResultsTitle,
        message: l10n.searchNoResultsMessage,
        compact: true,
      );
    }
    return Column(
      children: [
        AnimatedOpacity(
          opacity: remoteLoading ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          child: const LinearProgressIndicator(minHeight: 2),
        ),
        Expanded(
          child: ListView.builder(
            controller: controller,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            itemCount: list.length,
            itemBuilder: (context, i) => StaggeredEntrance(
              index: i,
              id: list[i].id,
              scope: 'search:$query',
              child: SearchResultTile(result: list[i], query: query, onTap: () => onSelected(list[i])),
            ),
          ),
        ),
      ],
    );
  }
}
