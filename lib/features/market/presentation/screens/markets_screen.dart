import 'package:animations/animations.dart';
import 'package:crypto_app/app/router/routes.dart';
import 'package:crypto_app/core/config/app_config.dart';
import 'package:crypto_app/core/motion/haptics.dart';
import 'package:crypto_app/core/motion/motion.dart';
import 'package:crypto_app/core/motion/staggered_entrance.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/theme/tokens.dart';
import 'package:crypto_app/core/utils/context_ext.dart';
import 'package:crypto_app/core/widgets/connection_banner.dart';
import 'package:crypto_app/core/widgets/live_indicator.dart';
import 'package:crypto_app/core/widgets/state_views.dart';
import 'package:crypto_app/features/market/presentation/providers/market_providers.dart';
import 'package:crypto_app/features/market/presentation/widgets/coin_list_skeleton.dart';
import 'package:crypto_app/features/market/presentation/widgets/coin_tile.dart';
import 'package:crypto_app/features/market/presentation/widgets/segmented_tabs.dart';
import 'package:crypto_app/features/market/presentation/widgets/sort_bar.dart';
import 'package:crypto_app/features/watchlist/presentation/providers/watchlist_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class MarketsScreen extends StatefulWidget {
  const MarketsScreen({super.key});

  @override
  State<MarketsScreen> createState() => _MarketsScreenState();
}

class _MarketsScreenState extends State<MarketsScreen> {
  int _segment = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.marketsTitle),
        actions: [
          const LiveIndicator(),
          IconButton(
            tooltip: l10n.homeSearchHint,
            icon: const Icon(Icons.search_rounded),
            onPressed: () => context.push(AppRoutes.search),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
            child: SegmentedTabs(
              labels: [l10n.marketsTabAll, l10n.marketsTabWatchlist],
              index: _segment,
              onChanged: (i) => setState(() => _segment = i),
            ),
          ),
        ),
      ),
      body: PageTransitionSwitcher(
        duration: Motion.duration(context, AppDurations.slow),
        transitionBuilder: (child, primary, secondary) => SharedAxisTransition(
          animation: primary,
          secondaryAnimation: secondary,
          transitionType: SharedAxisTransitionType.horizontal,
          fillColor: Colors.transparent,
          child: child,
        ),
        reverse: _segment == 0,
        child: _segment == 0 ? const _AllCoins(key: ValueKey('all')) : const _Watchlist(key: ValueKey('watch')),
      ),
    );
  }
}

class _AllCoins extends ConsumerWidget {
  const _AllCoins({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(marketsControllerProvider);
    final coins = ref.watch(visibleMarketCoinsProvider);
    final notifier = ref.read(marketsControllerProvider.notifier);
    final data = state.value;
    // Currency switch reloads the list → show skeleton rather than stale fiat.
    final showSkeleton = !state.hasValue || (state.isLoading && !state.isRefreshing);

    if (state.hasError && !state.hasValue) {
      return ErrorView(error: state.error!, onRetry: () => ref.invalidate(marketsControllerProvider));
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.extentAfter < 800) notifier.loadMore();
        return false;
      },
      child: RefreshIndicator(
        onRefresh: () async {
          Haptics.medium();
          try {
            await notifier.refresh();
          } catch (e) {
            if (context.mounted) {
              context.showSnack(l10n.refreshFailed(e.userMessage(l10n)), icon: Icons.cloud_off_rounded);
            }
          }
        },
        child: CustomScrollView(
          slivers: [
            const SliverPersistentHeader(pinned: true, delegate: _SortHeader()),
            SliverToBoxAdapter(
              child: ConnectionBanner(isStale: data?.isStale ?? false, fetchedAt: data?.fetchedAt),
            ),
            if (showSkeleton)
              const CoinListSkeleton(count: 12, sliver: true)
            else if (coins.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyView(icon: Icons.filter_alt_off_rounded, title: l10n.marketsEmpty, compact: true),
              )
            else
              SliverList.builder(
                itemCount: coins.length,
                itemBuilder: (context, i) => StaggeredEntrance(
                  index: i,
                  id: coins[i].id,
                  scope: 'markets',
                  child: CoinTile(coin: coins[i], scope: 'markets'),
                ),
              ),
            if (data != null && !showSkeleton) SliverToBoxAdapter(child: _ListFooter(state: data)),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
          ],
        ),
      ),
    );
  }
}

class _SortHeader extends SliverPersistentHeaderDelegate {
  const _SortHeader();
  @override
  double get maxExtent => 52;
  @override
  double get minExtent => 52;
  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => const SortBar();
  @override
  bool shouldRebuild(covariant _SortHeader oldDelegate) => false;
}

class _ListFooter extends ConsumerWidget {
  const _ListFooter({required this.state});
  final MarketsState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final Widget child;
    if (state.isLoadingMore) {
      child = const CoinListSkeleton(count: 3);
    } else if (state.loadMoreError != null) {
      child = ErrorView(
        error: state.loadMoreError!,
        compact: true,
        onRetry: () => ref.read(marketsControllerProvider.notifier).loadMore(),
      );
    } else if (!state.hasMore) {
      child = Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Text(
          l10n.marketsEndOfList(AppConfig.marketsPageSize * state.page),
          textAlign: TextAlign.center,
          style: context.text.bodySmall,
        ),
      );
    } else {
      child = const SizedBox(height: 80);
    }
    return AnimatedSwitcher(
      duration: Motion.duration(context, AppDurations.medium),
      child: SizedBox(
        key: ValueKey('${state.isLoadingMore}-${state.loadMoreError != null}-${state.hasMore}'),
        height: state.isLoadingMore ? 200 : null,
        child: child,
      ),
    );
  }
}

class _Watchlist extends ConsumerWidget {
  const _Watchlist({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final ids = ref.watch(watchlistControllerProvider);
    final coinsAsync = ref.watch(watchlistCoinsProvider);

    if (ids.isEmpty) {
      return EmptyView(
        icon: Icons.star_outline_rounded,
        title: l10n.watchlistEmptyTitle,
        message: l10n.watchlistEmptyMessage,
      );
    }
    final coins = coinsAsync.value;
    if (coins == null) {
      if (coinsAsync.hasError) {
        return ErrorView(error: coinsAsync.error!, onRetry: () => ref.invalidate(watchlistCoinsProvider));
      }
      return CoinListSkeleton(count: ids.length.clamp(1, 8));
    }
    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(marketsControllerProvider.notifier).refresh(silent: true);
        ref.invalidate(watchlistCoinsProvider);
      },
      child: ReorderableListView.builder(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        buildDefaultDragHandles: false,
        itemCount: coins.length,
        onReorderStart: (_) => Haptics.medium(),
        onReorderItem: (from, to) {
          // Map visible index → watchlist index (coins can be missing).
          final fromId = coins[from].id;
          final toId = coins[to.clamp(0, coins.length - 1)].id;
          ref.read(watchlistControllerProvider.notifier).insert(fromId, ids.indexOf(toId));
        },
        proxyDecorator: (child, index, animation) => AnimatedBuilder(
          animation: animation,
          builder: (context, child) => Material(
            elevation: 8 * animation.value,
            color: context.colors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: child,
          ),
          child: child,
        ),
        itemBuilder: (context, i) {
          final coin = coins[i];
          return StaggeredEntrance(
            key: ValueKey(coin.id),
            index: i,
            id: coin.id,
            scope: 'watchlist',
            child: CoinTile(
              coin: coin,
              scope: 'watchlist',
              showRank: false,
              trailing: ReorderableDragStartListener(
                index: i,
                child: Padding(
                  padding: const EdgeInsets.only(left: AppSpacing.sm),
                  child: Icon(Icons.drag_indicator_rounded, color: context.colors.onSurfaceVariant),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
