import 'package:crypto_app/core/motion/motion.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/theme/app_typography.dart';
import 'package:crypto_app/core/theme/tokens.dart';
import 'package:crypto_app/core/utils/context_ext.dart';
import 'package:crypto_app/core/utils/formatters.dart';
import 'package:crypto_app/core/widgets/animated_price_text.dart';
import 'package:crypto_app/core/widgets/change_badge.dart';
import 'package:crypto_app/core/widgets/coin_avatar.dart';
import 'package:crypto_app/core/widgets/connection_banner.dart';
import 'package:crypto_app/core/widgets/favorite_button.dart';
import 'package:crypto_app/core/widgets/state_views.dart';
import 'package:crypto_app/features/alerts/presentation/widgets/alert_editor_sheet.dart';
import 'package:crypto_app/features/coin_detail/domain/coin_detail.dart';
import 'package:crypto_app/features/coin_detail/presentation/providers/coin_detail_providers.dart';
import 'package:crypto_app/features/coin_detail/presentation/widgets/detail_sections.dart';
import 'package:crypto_app/features/coin_detail/presentation/widgets/price_chart_card.dart';
import 'package:crypto_app/features/market/domain/coin.dart';
import 'package:crypto_app/features/market/presentation/providers/live_price_providers.dart';
import 'package:crypto_app/features/market/presentation/providers/market_providers.dart';
import 'package:crypto_app/features/portfolio/presentation/providers/portfolio_providers.dart';
import 'package:crypto_app/features/portfolio/presentation/widgets/transaction_editor_sheet.dart';
import 'package:crypto_app/features/search/domain/search_result.dart';
import 'package:crypto_app/features/settings/presentation/providers/settings_controller.dart';
import 'package:crypto_app/features/watchlist/presentation/providers/watchlist_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

class CoinDetailScreen extends ConsumerStatefulWidget {
  const CoinDetailScreen({required this.coinId, this.initial, this.heroScope = '', super.key});

  final String coinId;

  /// Snapshot from the list for an instant header while details load.
  final Coin? initial;
  final String heroScope;

  @override
  ConsumerState<CoinDetailScreen> createState() => _CoinDetailScreenState();
}

class _CoinDetailScreenState extends ConsumerState<CoinDetailScreen> {
  final _scroll = ScrollController();
  final _titleVisible = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() => _titleVisible.value = _scroll.offset > 110);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _titleVisible.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.coinId;
    final l10n = context.l10n;
    final currency = ref.watch(currencyProvider);
    final detailAsync = ref.watch(coinDetailProvider(id));
    final detail = detailAsync.value?.data;
    final listCoin = ref.watch(marketCoinProvider(id)) ?? widget.initial;

    final name = detail?.name ?? listCoin?.name ?? '';
    final symbol = detail?.symbol ?? listCoin?.symbol ?? '';
    final image = detail?.image.isNotEmpty ?? false ? detail!.image : (listCoin?.image ?? '');
    final restPrice = detail?.price ?? listCoin?.price;
    final live = restPrice == null
        ? null
        : ref.watch(livePriceProvider(symbol: symbol.toUpperCase(), reference: restPrice));
    final price = live?.price ?? restPrice;
    final change24h = live?.change24h ?? detail?.change24h ?? listCoin?.change24h;
    final watched = ref.watch(isWatchedProvider(id));
    final holding = ref.watch(holdingProvider(id));
    final ref0 = SearchResult(id: id, name: name, symbol: symbol, image: image, rank: detail?.rank ?? listCoin?.rank);

    if (detail == null && listCoin == null && detailAsync.hasError) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorView(error: detailAsync.error!, onRetry: () => ref.invalidate(coinDetailProvider(id))),
      );
    }

    return Scaffold(
      body: RefreshIndicator(
        edgeOffset: 90,
        onRefresh: () async {
          await ref.read(coinDetailRepositoryProvider).getDetail(id, currency: currency, force: true);
          ref
            ..invalidate(coinDetailProvider(id))
            ..invalidate(priceChartProvider(id, ref.read(selectedChartRangeProvider(id))));
        },
        child: CustomScrollView(
          controller: _scroll,
          slivers: [
            SliverAppBar(
              pinned: true,
              title: ValueListenableBuilder<bool>(
                valueListenable: _titleVisible,
                builder: (context, visible, _) => AnimatedOpacity(
                  opacity: visible ? 1 : 0,
                  duration: AppDurations.fast,
                  child: AnimatedSlide(
                    offset: visible ? Offset.zero : const Offset(0, 0.4),
                    duration: AppDurations.medium,
                    curve: AppCurves.standard,
                    child: Row(
                      children: [
                        CoinAvatar(imageUrl: image, symbol: symbol, size: 24),
                        const SizedBox(width: AppSpacing.sm),
                        Text(symbol.toUpperCase()),
                        const SizedBox(width: AppSpacing.sm),
                        if (price != null)
                          Flexible(
                            child: Text(
                              Formatters.price(price, currency),
                              style: context.text.titleSmall?.tabular.copyWith(color: context.colors.onSurfaceVariant),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                FavoriteButton(
                  isFavorite: watched,
                  tooltip: watched ? l10n.actionRemoveFromWatchlist : l10n.actionAddToWatchlist,
                  onToggle: () => ref.read(watchlistControllerProvider.notifier).toggle(id),
                ),
                IconButton(
                  tooltip: l10n.actionCreateAlert,
                  icon: const Icon(Icons.add_alert_outlined),
                  onPressed: name.isEmpty ? null : () => showAlertEditor(context, coin: ref0),
                ),
                IconButton(
                  tooltip: l10n.actionAddTransaction,
                  icon: const Icon(Icons.add_card_outlined),
                  onPressed: name.isEmpty ? null : () => showTransactionEditor(context, coin: ref0),
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: ConnectionBanner(
                isStale: detailAsync.value?.isStale ?? false,
                fetchedAt: detailAsync.value?.fetchedAt,
              ),
            ),
            SliverPadding(
              padding: AppSpacing.page,
              sliver: SliverList.list(
                children: [
                  _Header(
                    coinId: id,
                    name: name,
                    symbol: symbol,
                    image: image,
                    rank: detail?.rank ?? listCoin?.rank,
                    price: price,
                    change24h: change24h,
                    currency: currency,
                    heroTag: CoinAvatar.heroTagFor(id, widget.heroScope),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  PriceChartCard(coinId: id),
                  const SizedBox(height: AppSpacing.xl),
                  if (holding != null) ...[
                    Text(l10n.detailYourPosition, style: context.text.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    PositionCard(holding: holding, currency: currency),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                  if (detail == null && detailAsync.hasError)
                    ErrorView(
                      error: detailAsync.error!,
                      compact: true,
                      onRetry: () => ref.invalidate(coinDetailProvider(id)),
                    )
                  else
                    _DetailBody(detail: detail, currency: currency, livePrice: price),
                  const SizedBox(height: AppSpacing.xxxl),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({
    required this.coinId,
    required this.name,
    required this.symbol,
    required this.image,
    required this.rank,
    required this.price,
    required this.change24h,
    required this.currency,
    required this.heroTag,
  });

  final String coinId;
  final String name;
  final String symbol;
  final String image;
  final int? rank;
  final double? price;
  final double? change24h;
  final String currency;
  final Object heroTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scrub = ref.watch(chartScrubProvider(coinId));
    final range = ref.watch(selectedChartRangeProvider(coinId));
    final chart = ref.watch(priceChartProvider(coinId, range)).value;

    // Change over the selected range (or from range start to scrub point).
    double? rangeChange;
    if (chart != null && chart.length > 1 && chart.first.price > 0) {
      final end = scrub?.price ?? price ?? chart.last.price;
      rangeChange = (end - chart.first.price) / chart.first.price * 100;
    }
    final shownChange = rangeChange ?? change24h;
    final duration = Motion.duration(context, AppDurations.fast);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CoinAvatar(imageUrl: image, symbol: symbol, size: 48, heroTag: heroTag),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: context.text.titleLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Row(
                    children: [
                      Text(
                        symbol.toUpperCase(),
                        style: context.text.labelMedium?.copyWith(color: context.colors.onSurfaceVariant),
                      ),
                      if (rank != null) ...[
                        const SizedBox(width: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: context.colors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(l10n.detailRank(rank!), style: context.text.labelSmall),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ).animate().fadeIn(duration: 300.ms),
        const SizedBox(height: AppSpacing.lg),
        AnimatedSwitcher(
          duration: duration,
          layoutBuilder: (current, previous) =>
              Stack(alignment: Alignment.centerLeft, children: [...previous, ?current]),
          child: scrub != null
              ? Text(
                  Formatters.price(scrub.price, currency),
                  key: const ValueKey('scrub'),
                  style: context.text.displaySmall?.tabular,
                )
              : price == null
              ? Skeletonizer(
                  key: const ValueKey('skeleton'),
                  child: Text('\$00,000.00', style: context.text.displaySmall),
                )
              : AnimatedPriceText(
                  key: const ValueKey('live'),
                  value: price!,
                  currency: currency,
                  style: context.text.displaySmall,
                ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            ChangeBadge(percent: shownChange),
            const SizedBox(width: AppSpacing.sm),
            AnimatedSwitcher(
              duration: duration,
              child: Text(
                scrub != null ? Formatters.dateTime(scrub.time) : (rangeChange != null ? range.label : '24h'),
                key: ValueKey(scrub?.time ?? range),
                style: context.text.labelMedium?.copyWith(color: context.colors.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.detail, required this.currency, required this.livePrice});
  final CoinDetail? detail;
  final String currency;
  final double? livePrice;

  static const _placeholder = CoinDetail(
    id: 'placeholder',
    symbol: 'xxx',
    name: 'Placeholder',
    image: '',
    price: 1,
    marketCap: 1e9,
    volume24h: 1e8,
    fdv: 1e9,
    circulatingSupply: 1e6,
    maxSupply: 2e6,
    totalSupply: 2e6,
    high24h: 2,
    low24h: 1,
    description: 'Loading description of this coin, its technology, history and use-cases …',
  );

  @override
  Widget build(BuildContext context) {
    final d = detail ?? _placeholder;
    final l10n = context.l10n;
    return Skeletonizer(
      enabled: detail == null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.detailPerformance, style: context.text.titleMedium),
          const SizedBox(height: AppSpacing.md),
          PerformanceRow(detail: d),
          const SizedBox(height: AppSpacing.xl),
          if (d.low24h != null && d.high24h != null) ...[
            DayRangeBar(low: d.low24h!, high: d.high24h!, price: livePrice ?? d.price, currency: currency),
            const SizedBox(height: AppSpacing.xl),
          ],
          Text(l10n.detailOverview, style: context.text.titleMedium),
          const SizedBox(height: AppSpacing.md),
          StatsGrid(detail: d, currency: currency),
          SupplyBar(detail: d),
          const SizedBox(height: AppSpacing.md),
          AthAtlCard(detail: d, currency: currency),
          if (d.sentimentUp != null) ...[
            const SizedBox(height: AppSpacing.md),
            SentimentBar(upPercent: d.sentimentUp!),
          ],
          const SizedBox(height: AppSpacing.xl),
          AboutSection(detail: d),
          if (d.links != null) ...[const SizedBox(height: AppSpacing.xl), LinksSection(links: d.links!)],
        ],
      ),
    );
  }
}
