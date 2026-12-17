import 'package:crypto_app/app/router/routes.dart';
import 'package:crypto_app/core/motion/haptics.dart';
import 'package:crypto_app/core/motion/staggered_entrance.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/theme/tokens.dart';
import 'package:crypto_app/core/utils/formatters.dart';
import 'package:crypto_app/core/widgets/animated_price_text.dart';
import 'package:crypto_app/core/widgets/change_badge.dart';
import 'package:crypto_app/core/widgets/coin_avatar.dart';
import 'package:crypto_app/core/widgets/pressable.dart';
import 'package:crypto_app/core/widgets/sparkline.dart';
import 'package:crypto_app/features/market/domain/coin.dart';
import 'package:crypto_app/features/market/presentation/providers/live_price_providers.dart';
import 'package:crypto_app/features/market/presentation/widgets/coin_actions_sheet.dart';
import 'package:crypto_app/features/market/presentation/widgets/coin_tile.dart';
import 'package:crypto_app/features/overview/domain/trending_coin.dart';
import 'package:crypto_app/features/settings/presentation/providers/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';

const _cardWidth = 156.0;
const _cardHeight = 150.0;

class _CardShell extends StatelessWidget {
  const _CardShell({required this.child, required this.onTap, this.onLongPress});
  final Widget child;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: _cardWidth,
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: Pressable(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(padding: const EdgeInsets.all(AppSpacing.md), child: child),
      ),
    ),
  );
}

/// Horizontal list of coins with sparkline cards (gainers / losers).
class CoinCarousel extends StatelessWidget {
  const CoinCarousel({required this.coins, required this.scope, this.loading = false, super.key});
  final List<Coin> coins;
  final String scope;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final items = loading ? List.filled(4, skeletonCoin) : coins;
    return SizedBox(
      height: _cardHeight,
      child: Skeletonizer(
        enabled: loading,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: AppSpacing.page,
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
          itemBuilder: (context, i) => StaggeredEntrance(
            index: i,
            id: loading ? 'skeleton-$i' : items[i].id,
            scope: scope,
            axis: Axis.horizontal,
            child: _MoverCard(coin: items[i], scope: scope, hero: !loading),
          ),
        ),
      ),
    );
  }
}

class _MoverCard extends ConsumerWidget {
  const _MoverCard({required this.coin, required this.scope, this.hero = true});
  final Coin coin;
  final String scope;
  final bool hero;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyProvider);
    final live = ref.watch(livePriceProvider(symbol: coin.ticker, reference: coin.price));
    return _CardShell(
      onTap: () => openCoin(context, coin, scope: scope),
      onLongPress: () => showCoinActions(context, coin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CoinAvatar(
                imageUrl: coin.image,
                symbol: coin.symbol,
                size: 28,
                heroTag: hero ? CoinAvatar.heroTagFor(coin.id, scope) : null,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(coin.ticker, style: context.text.titleSmall, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(child: Sparkline(points: coin.sparkline)),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: AnimatedPriceText(
              value: live?.price ?? coin.price,
              currency: currency,
              style: context.text.labelLarge,
            ),
          ),
          const SizedBox(height: 2),
          ChangeBadge(percent: live?.change24h ?? coin.change24h, dense: true),
        ],
      ),
    );
  }
}

class TrendingCarousel extends ConsumerWidget {
  const TrendingCarousel({required this.coins, this.loading = false, super.key});
  final List<TrendingCoin> coins;
  final bool loading;

  static const _fake = TrendingCoin(
    id: 'x',
    name: 'Trending',
    symbol: 'TRND',
    image: '',
    rank: 100,
    priceUsd: 1.23,
    change24h: 4.2,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = loading ? List.filled(4, _fake) : coins;
    final rate = ref.watch(usdtRateOrNullProvider);
    final currency = rate == null ? 'usd' : ref.watch(currencyProvider);
    return SizedBox(
      height: 112,
      child: Skeletonizer(
        enabled: loading,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: AppSpacing.page,
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
          itemBuilder: (context, i) {
            final c = items[i];
            return StaggeredEntrance(
              index: i,
              id: loading ? 'skeleton-$i' : c.id,
              scope: 'trending',
              axis: Axis.horizontal,
              child: _CardShell(
                onTap: () {
                  Haptics.selection();
                  context.push('${AppRoutes.coin(c.id)}?from=trending');
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CoinAvatar(
                          imageUrl: c.image,
                          symbol: c.symbol,
                          size: 28,
                          heroTag: loading ? null : CoinAvatar.heroTagFor(c.id, 'trending'),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.symbol.toUpperCase(),
                                style: context.text.titleSmall,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (c.rank != null) Text('#${c.rank}', style: context.text.labelSmall),
                            ],
                          ),
                        ),
                        Text(
                          '${i + 1}',
                          style: context.text.titleLarge?.copyWith(
                            color: context.colors.primary.withValues(alpha: 0.35),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    if (c.priceUsd != null)
                      Text(
                        Formatters.price(c.priceUsd! * (rate ?? 1), currency),
                        style: context.text.labelLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 2),
                    ChangeBadge(percent: c.change24h, dense: true),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
