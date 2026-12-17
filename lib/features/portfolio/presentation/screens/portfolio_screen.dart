import 'package:crypto_app/core/motion/staggered_entrance.dart';
import 'package:crypto_app/core/theme/app_palette.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/theme/app_typography.dart';
import 'package:crypto_app/core/theme/tokens.dart';
import 'package:crypto_app/core/utils/context_ext.dart';
import 'package:crypto_app/core/utils/formatters.dart';
import 'package:crypto_app/core/widgets/animated_counter.dart';
import 'package:crypto_app/core/widgets/change_badge.dart';
import 'package:crypto_app/core/widgets/live_indicator.dart';
import 'package:crypto_app/core/widgets/section_header.dart';
import 'package:crypto_app/core/widgets/state_views.dart';
import 'package:crypto_app/features/market/presentation/providers/live_price_providers.dart';
import 'package:crypto_app/features/portfolio/domain/portfolio_calculator.dart';
import 'package:crypto_app/features/portfolio/presentation/providers/portfolio_providers.dart';
import 'package:crypto_app/features/portfolio/presentation/widgets/allocation_donut.dart';
import 'package:crypto_app/features/portfolio/presentation/widgets/holding_sheet.dart';
import 'package:crypto_app/features/portfolio/presentation/widgets/holding_tile.dart';
import 'package:crypto_app/features/portfolio/presentation/widgets/transaction_editor_sheet.dart';
import 'package:crypto_app/features/settings/presentation/providers/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PortfolioScreen extends ConsumerWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final summaryAsync = ref.watch(portfolioSummaryProvider);
    final currency = ref.watch(usdtRateOrNullProvider) == null ? 'usd' : ref.watch(currencyProvider);
    final hasTx = ref.watch(transactionsControllerProvider.select((t) => t.isNotEmpty));

    Widget body;
    if (!hasTx) {
      body = EmptyView(
        icon: Icons.account_balance_wallet_outlined,
        title: l10n.portfolioEmptyTitle,
        message: l10n.portfolioEmptyMessage,
        action: FilledButton.icon(
          onPressed: () => showTransactionEditor(context),
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.actionAddTransaction),
        ),
      );
    } else if (summaryAsync.value == null) {
      body = summaryAsync.hasError
          ? ErrorView(error: summaryAsync.error!, onRetry: () => ref.invalidate(portfolioCoinsProvider))
          : const Center(child: CircularProgressIndicator());
    } else {
      final s = summaryAsync.value!;
      body = RefreshIndicator(
        onRefresh: () async => ref.invalidate(portfolioCoinsProvider),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
              sliver: SliverToBoxAdapter(
                child: _SummaryCard(summary: s, currency: currency),
              ),
            ),
            if (s.holdings.isNotEmpty) ...[
              SliverToBoxAdapter(child: SectionHeader(title: l10n.portfolioAllocation)),
              SliverPadding(
                padding: AppSpacing.page,
                sliver: SliverToBoxAdapter(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: AllocationDonut(summary: s, currency: currency),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(child: SectionHeader(title: l10n.portfolioHoldings)),
              SliverList.builder(
                itemCount: s.holdings.length,
                itemBuilder: (context, i) {
                  final h = s.holdings[i];
                  return StaggeredEntrance(
                    index: i,
                    id: h.coinId,
                    scope: 'portfolio',
                    child: Dismissible(
                      key: ValueKey('holding-${h.coinId}'),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: AppSpacing.xl),
                        color: context.colors.error.withValues(alpha: 0.15),
                        child: Icon(Icons.delete_outline_rounded, color: context.colors.error),
                      ),
                      onDismissed: (_) async {
                        final ctrl = ref.read(transactionsControllerProvider.notifier);
                        final messenger = ScaffoldMessenger.of(context);
                        final removed = await ctrl.removeCoin(h.coinId);
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(l10n.portfolioHoldingRemoved(h.name)),
                            action: SnackBarAction(label: l10n.commonUndo, onPressed: () => ctrl.restore(removed)),
                          ),
                        );
                      },
                      child: HoldingTile(holding: h, currency: currency, onTap: () => showHoldingSheet(context, h)),
                    ),
                  );
                },
              ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 96)),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.portfolioTitle),
        actions: const [
          LiveIndicator(),
          SizedBox(width: AppSpacing.lg),
        ],
      ),
      floatingActionButton: hasTx
          ? FloatingActionButton.extended(
              heroTag: 'portfolio-fab',
              onPressed: () => showTransactionEditor(context),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.actionAddTransaction),
            ).animate().scale(delay: 200.ms, curve: Curves.easeOutBack)
          : null,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: KeyedSubtree(key: ValueKey(hasTx), child: body),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary, required this.currency});
  final PortfolioSummary summary;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pnl = summary.unrealizedPnl;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: AppRadius.card,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppPalette.brandDeep, AppPalette.brand, AppPalette.cyan],
          stops: [0, 0.55, 1],
        ),
        boxShadow: [
          BoxShadow(color: AppPalette.brand.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 10)),
        ],
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.portfolioTotalValue, style: context.text.labelMedium?.copyWith(color: Colors.white70)),
            const SizedBox(height: AppSpacing.xs),
            AnimatedCounter(
              value: summary.totalValue,
              format: (v) => Formatters.price(v, currency),
              style: context.text.displaySmall?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: _Metric(
                    label: l10n.portfolioAllTimePnl,
                    value: Formatters.signedPrice(pnl, currency),
                    percent: summary.unrealizedPnlPercent,
                  ),
                ),
                Expanded(
                  child: _Metric(
                    label: l10n.portfolio24h,
                    value: Formatters.signedPrice(summary.change24hValue, currency),
                    percent: summary.change24hPercent,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.06, end: 0);
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, required this.percent});
  final String label;
  final String value;
  final double percent;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: context.text.labelSmall?.copyWith(color: Colors.white70)),
      const SizedBox(height: 4),
      Text(value, style: context.text.titleSmall?.tabular.copyWith(color: Colors.white)),
      const SizedBox(height: 4),
      DecoratedBox(
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(8)),
        child: ChangeBadge(
          percent: percent,
          dense: true,
          filled: false,
          style: context.text.labelSmall?.copyWith(color: Colors.white),
        ),
      ),
    ],
  );
}
