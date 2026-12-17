import 'package:crypto_app/app/router/routes.dart';
import 'package:crypto_app/core/motion/haptics.dart';
import 'package:crypto_app/core/motion/staggered_entrance.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/theme/tokens.dart';
import 'package:crypto_app/core/utils/context_ext.dart';
import 'package:crypto_app/core/widgets/brand_logo.dart';
import 'package:crypto_app/core/widgets/connection_banner.dart';
import 'package:crypto_app/core/widgets/live_indicator.dart';
import 'package:crypto_app/core/widgets/section_header.dart';
import 'package:crypto_app/features/market/presentation/providers/market_providers.dart';
import 'package:crypto_app/features/market/presentation/widgets/coin_tile.dart';
import 'package:crypto_app/features/overview/presentation/providers/overview_providers.dart';
import 'package:crypto_app/features/overview/presentation/widgets/coin_carousels.dart';
import 'package:crypto_app/features/overview/presentation/widgets/global_stats_card.dart';
import 'package:crypto_app/features/watchlist/presentation/providers/watchlist_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _greeting(BuildContext context) {
    final h = DateTime.now().hour;
    final l10n = context.l10n;
    if (h < 12) return l10n.homeGreetingMorning;
    if (h < 18) return l10n.homeGreetingAfternoon;
    return l10n.homeGreetingEvening;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final markets = ref.watch(marketsControllerProvider);
    final movers = ref.watch(topMoversProvider);
    final trending = ref.watch(trendingProvider);
    final watch = ref.watch(watchlistCoinsProvider);
    final marketsLoading = !markets.hasValue;

    return Scaffold(
      body: RefreshIndicator(
        edgeOffset: 100,
        onRefresh: () async {
          Haptics.medium();
          try {
            await refreshOverview(ref);
          } catch (e) {
            if (context.mounted) {
              context.showSnack(l10n.refreshFailed(e.userMessage(l10n)), icon: Icons.cloud_off_rounded);
            }
          }
        },
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              snap: true,
              titleSpacing: AppSpacing.lg,
              title: Row(
                children: [
                  const BrandLogo(size: 32),
                  const SizedBox(width: AppSpacing.md),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_greeting(context), style: context.text.labelSmall),
                      Text(l10n.appName, style: context.text.titleMedium),
                    ],
                  ),
                ],
              ),
              actions: [
                const LiveIndicator(),
                IconButton(
                  tooltip: l10n.settingsTitle,
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () => context.push(AppRoutes.settings),
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.md),
                child: _SearchPill(label: l10n.homeSearchHint),
              ),
            ),
            SliverToBoxAdapter(
              child: ConnectionBanner(isStale: markets.value?.isStale ?? false, fetchedAt: markets.value?.fetchedAt),
            ),
            SliverPadding(
              padding: AppSpacing.page,
              sliver: SliverToBoxAdapter(
                child: const GlobalStatsCard().animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0),
              ),
            ),
            SliverToBoxAdapter(
              child: SectionHeader(title: l10n.homeTrending, icon: Icons.local_fire_department_rounded),
            ),
            SliverToBoxAdapter(
              child: trending.hasError && !trending.hasValue
                  ? const SizedBox.shrink()
                  : TrendingCarousel(coins: trending.value ?? const [], loading: !trending.hasValue),
            ),
            SliverToBoxAdapter(
              child: SectionHeader(
                title: l10n.homeTopGainers,
                icon: Icons.trending_up_rounded,
                actionLabel: l10n.commonSeeAll,
                onAction: () => context.go(AppRoutes.markets),
              ),
            ),
            SliverToBoxAdapter(
              child: CoinCarousel(coins: movers.gainers, scope: 'gainers', loading: marketsLoading),
            ),
            SliverToBoxAdapter(
              child: SectionHeader(title: l10n.homeTopLosers, icon: Icons.trending_down_rounded),
            ),
            SliverToBoxAdapter(
              child: CoinCarousel(coins: movers.losers, scope: 'losers', loading: marketsLoading),
            ),
            SliverToBoxAdapter(
              child: SectionHeader(
                title: l10n.homeYourWatchlist,
                icon: Icons.star_rounded,
                actionLabel: (watch.value?.isNotEmpty ?? false) ? l10n.commonSeeAll : null,
                onAction: () => context.go(AppRoutes.markets),
              ),
            ),
            if (watch.value?.isEmpty ?? true)
              SliverToBoxAdapter(
                child: Padding(
                  padding: AppSpacing.page,
                  child: Card(
                    child: ListTile(
                      leading: const Icon(Icons.star_outline_rounded),
                      title: Text(l10n.watchlistEmptyTitle),
                      subtitle: Text(l10n.homeWatchlistEmpty),
                    ),
                  ),
                ),
              )
            else
              SliverList.builder(
                itemCount: watch.value!.length.clamp(0, 6),
                itemBuilder: (context, i) {
                  final c = watch.value![i];
                  return StaggeredEntrance(
                    index: i,
                    id: c.id,
                    scope: 'home-watch',
                    child: CoinTile(coin: c, scope: 'home-watch', showRank: false),
                  );
                },
              ),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
          ],
        ),
      ),
    );
  }
}

class _SearchPill extends StatelessWidget {
  const _SearchPill({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'search-bar',
      child: Material(
        color: context.colors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => context.push(AppRoutes.search),
          child: SizedBox(
            height: 48,
            child: Row(
              children: [
                const SizedBox(width: AppSpacing.lg),
                Icon(Icons.search_rounded, color: context.colors.onSurfaceVariant),
                const SizedBox(width: AppSpacing.md),
                Text(label, style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
