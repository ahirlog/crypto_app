import 'package:crypto_app/app/router/routes.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/theme/tokens.dart';
import 'package:crypto_app/core/utils/context_ext.dart';
import 'package:crypto_app/core/widgets/coin_avatar.dart';
import 'package:crypto_app/core/widgets/state_views.dart';
import 'package:crypto_app/features/search/domain/search_result.dart';
import 'package:crypto_app/features/search/presentation/providers/search_providers.dart';
import 'package:crypto_app/features/search/presentation/widgets/search_results_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _open(SearchResult r) {
    ref.read(recentSearchesProvider.notifier).add(r);
    FocusScope.of(context).unfocus();
    context.push('${AppRoutes.coin(r.id)}?from=search');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Hero(
          tag: 'search-bar',
          child: Material(
            type: MaterialType.transparency,
            child: TextField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: ListenableBuilder(
                  listenable: _controller,
                  builder: (context, _) => AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                    child: _controller.text.isEmpty
                        ? const SizedBox.shrink()
                        : IconButton(
                            tooltip: l10n.commonClear,
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _controller.clear();
                              ref.read(searchQueryProvider.notifier).set('');
                            },
                          ),
                  ),
                ),
              ),
              onChanged: (v) => ref.read(searchQueryProvider.notifier).set(v),
            ),
          ),
        ),
        actions: const [SizedBox(width: AppSpacing.lg)],
      ),
      body: SearchResultsList(
        onSelected: _open,
        emptyBuilder: (context) => _Recent(onSelected: _open),
      ),
    );
  }
}

class _Recent extends ConsumerWidget {
  const _Recent({required this.onSelected});
  final ValueChanged<SearchResult> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final recent = ref.watch(recentSearchesProvider);
    if (recent.isEmpty) {
      return EmptyView(icon: Icons.travel_explore_rounded, title: l10n.searchPrompt);
    }
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Row(
          children: [
            Text(l10n.searchRecent, style: context.text.titleSmall),
            const Spacer(),
            TextButton(
              onPressed: () => ref.read(recentSearchesProvider.notifier).clear(),
              child: Text(l10n.commonClear),
            ),
          ],
        ),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final (i, r) in recent.indexed)
              InputChip(
                avatar: CoinAvatar(imageUrl: r.image, symbol: r.symbol, size: 20),
                label: Text(r.symbol.toUpperCase()),
                onPressed: () => onSelected(r),
                onDeleted: () => ref.read(recentSearchesProvider.notifier).remove(r.id),
              ).animate().fadeIn(delay: (30 * i).ms).scaleXY(begin: 0.9, end: 1, curve: Curves.easeOutBack),
          ],
        ),
      ],
    );
  }
}
