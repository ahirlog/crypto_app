import 'package:crypto_app/app/router/routes.dart';
import 'package:crypto_app/core/motion/haptics.dart';
import 'package:crypto_app/core/theme/app_palette.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/theme/app_typography.dart';
import 'package:crypto_app/core/theme/tokens.dart';
import 'package:crypto_app/core/utils/context_ext.dart';
import 'package:crypto_app/core/widgets/animated_price_text.dart';
import 'package:crypto_app/core/widgets/change_badge.dart';
import 'package:crypto_app/core/widgets/coin_avatar.dart';
import 'package:crypto_app/core/widgets/pressable.dart';
import 'package:crypto_app/core/widgets/sparkline.dart';
import 'package:crypto_app/features/market/domain/coin.dart';
import 'package:crypto_app/features/market/presentation/providers/live_price_providers.dart';
import 'package:crypto_app/features/market/presentation/widgets/coin_actions_sheet.dart';
import 'package:crypto_app/features/settings/presentation/providers/settings_controller.dart';
import 'package:crypto_app/features/watchlist/presentation/providers/watchlist_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Opens the detail screen with a Hero-scoped avatar.
void openCoin(BuildContext context, Coin coin, {String scope = 'list'}) {
  Haptics.selection();
  context.push('${AppRoutes.coin(coin.id)}?from=$scope', extra: coin);
}

/// Market row: rank · avatar · name · 7d sparkline · live price + 24h badge.
/// Swipe right toggles watchlist; long-press opens quick actions.
class CoinTile extends ConsumerWidget {
  const CoinTile({
    required this.coin,
    this.scope = 'list',
    this.showRank = true,
    this.showSparkline = true,
    this.swipeToWatch = true,
    this.trailing,
    super.key,
  });

  final Coin coin;
  final String scope;
  final bool showRank;
  final bool showSparkline;
  final bool swipeToWatch;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyProvider);
    final live = ref.watch(livePriceProvider(symbol: coin.ticker, reference: coin.price));
    final price = live?.price ?? coin.price;
    final change = live?.change24h ?? coin.change24h;
    final l10n = context.l10n;

    final tile = Pressable(
      onTap: () => openCoin(context, coin, scope: scope),
      onLongPress: () => showCoinActions(context, coin),
      scale: 0.985,
      child: Semantics(
        button: true,
        label: '${coin.name}, ${coin.ticker}',
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Row(
            children: [
              if (showRank)
                SizedBox(width: 28, child: Text(coin.rank?.toString() ?? '–', style: context.text.labelSmall?.tabular)),
              CoinAvatar(
                imageUrl: coin.image,
                symbol: coin.symbol,
                size: 36,
                heroTag: CoinAvatar.heroTagFor(coin.id, scope),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(coin.name, style: context.text.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(coin.ticker, style: context.text.labelSmall),
                  ],
                ),
              ),
              if (showSparkline && coin.sparkline.length > 1)
                SizedBox(
                  width: 60,
                  height: 28,
                  child: Sparkline(points: coin.sparkline, fill: false, strokeWidth: 1.4),
                ),
              const SizedBox(width: AppSpacing.md),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 92),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    AnimatedPriceText(value: price, currency: currency, style: context.text.titleSmall),
                    const SizedBox(height: 4),
                    ChangeBadge(percent: change, dense: true),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );

    if (!swipeToWatch) return tile;
    final watched = ref.watch(isWatchedProvider(coin.id));
    return Dismissible(
      key: ValueKey('swipe-${coin.id}-$scope'),
      direction: DismissDirection.startToEnd,
      dismissThresholds: const {DismissDirection.startToEnd: 0.25},
      confirmDismiss: (_) async {
        Haptics.medium();
        final added = await ref.read(watchlistControllerProvider.notifier).toggle(coin.id);
        if (context.mounted) {
          context.showSnack(
            added ? l10n.watchlistAdded(coin.name) : l10n.watchlistRemoved(coin.name),
            icon: added ? Icons.star_rounded : Icons.star_outline_rounded,
          );
        }
        return false;
      },
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: AppSpacing.xl),
        color: AppPalette.accent.withValues(alpha: 0.18),
        child: Icon(watched ? Icons.star_outline_rounded : Icons.star_rounded, color: AppPalette.accent),
      ),
      child: tile,
    );
  }
}

/// Placeholder data used by skeleton loaders.
final skeletonCoin = Coin(
  id: 'skeleton',
  symbol: 'btc',
  name: 'Loading coin',
  image: '',
  price: 12345.67,
  rank: 1,
  change24h: 1.23,
  sparkline: List.generate(20, (i) => (i % 5).toDouble()),
);
