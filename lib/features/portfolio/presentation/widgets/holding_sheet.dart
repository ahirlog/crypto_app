import 'package:crypto_app/app/router/routes.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/theme/app_typography.dart';
import 'package:crypto_app/core/theme/tokens.dart';
import 'package:crypto_app/core/utils/context_ext.dart';
import 'package:crypto_app/core/utils/formatters.dart';
import 'package:crypto_app/core/widgets/coin_avatar.dart';
import 'package:crypto_app/features/market/presentation/providers/live_price_providers.dart';
import 'package:crypto_app/features/portfolio/domain/portfolio_calculator.dart';
import 'package:crypto_app/features/portfolio/domain/portfolio_transaction.dart';
import 'package:crypto_app/features/portfolio/presentation/providers/portfolio_providers.dart';
import 'package:crypto_app/features/portfolio/presentation/widgets/transaction_editor_sheet.dart';
import 'package:crypto_app/features/search/domain/search_result.dart';
import 'package:crypto_app/features/settings/presentation/providers/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

Future<void> showHoldingSheet(BuildContext context, Holding holding) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  builder: (_) => _HoldingSheet(coinId: holding.coinId, initial: holding),
);

class _HoldingSheet extends ConsumerWidget {
  const _HoldingSheet({required this.coinId, required this.initial});
  final String coinId;
  final Holding initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final h = ref.watch(holdingProvider(coinId)) ?? initial;
    final txs = ref.watch(coinTransactionsProvider(coinId));
    final rate = ref.watch(usdtRateOrNullProvider) ?? 1;
    final currency = ref.watch(usdtRateOrNullProvider) == null ? 'usd' : ref.watch(currencyProvider);
    final coinRef = SearchResult(id: h.coinId, name: h.name, symbol: h.symbol, image: h.image);

    Widget stat(String label, String value, {Color? color}) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.text.labelSmall),
          const SizedBox(height: 2),
          Text(
            value,
            style: context.text.titleSmall?.tabular.copyWith(color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CoinAvatar(imageUrl: h.image, symbol: h.symbol, size: 40),
            title: Text(h.name, style: context.text.titleLarge),
            subtitle: Text('${Formatters.amount(h.amount)} ${h.symbol.toUpperCase()}'),
            trailing: IconButton.filledTonal(
              tooltip: l10n.actionViewDetails,
              icon: const Icon(Icons.open_in_new_rounded),
              onPressed: () {
                Navigator.of(context).pop();
                context.push(AppRoutes.coin(h.coinId));
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              stat(l10n.detailValue, Formatters.price(h.value, currency)),
              stat(l10n.portfolioAvgCost, Formatters.price(h.averageCost, currency)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              stat(
                l10n.detailProfitLoss,
                '${Formatters.signedPrice(h.unrealizedPnl, currency)} (${Formatters.percent(h.unrealizedPnlPercent)})',
                color: context.market.forChange(h.unrealizedPnl),
              ),
              stat(
                l10n.portfolioRealized,
                Formatters.signedPrice(h.realizedPnl, currency),
                color: context.market.forChange(h.realizedPnl),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => showTransactionEditor(context, coin: coinRef),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.txBuy),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => showTransactionEditor(context, coin: coinRef, type: TransactionType.sell),
                  icon: const Icon(Icons.remove_rounded),
                  label: Text(l10n.txSell),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(l10n.portfolioTransactions, style: context.text.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          for (final (i, tx) in txs.indexed)
            _TxRow(
              tx: tx,
              rate: rate,
              currency: currency,
            ).animate().fadeIn(delay: (40 * i).ms, duration: 250.ms).slideY(begin: 0.15, end: 0),
        ],
      ),
    );
  }
}

class _TxRow extends ConsumerWidget {
  const _TxRow({required this.tx, required this.rate, required this.currency});
  final PortfolioTransaction tx;
  final double rate;
  final String currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final buy = tx.type == TransactionType.buy;
    final color = buy ? context.market.up : context.market.down;
    return Dismissible(
      key: ValueKey(tx.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.xl),
        color: context.colors.error.withValues(alpha: 0.15),
        child: Icon(Icons.delete_outline_rounded, color: context.colors.error),
      ),
      onDismissed: (_) {
        ref.read(transactionsControllerProvider.notifier).remove(tx.id);
        final messenger = ScaffoldMessenger.of(context);
        final ctrl = ref.read(transactionsControllerProvider.notifier);
        messenger.showSnackBar(
          SnackBar(
            content: Text(l10n.portfolioTransactionDeleted),
            action: SnackBarAction(label: l10n.commonUndo, onPressed: () => ctrl.restore([tx])),
          ),
        );
      },
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        onTap: () => showTransactionEditor(context, existing: tx),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(buy ? Icons.south_west_rounded : Icons.north_east_rounded, color: color, size: 18),
        ),
        title: Text('${buy ? l10n.txBuy : l10n.txSell} ${Formatters.amount(tx.amount)} ${tx.symbol.toUpperCase()}'),
        subtitle: Text(
          '${Formatters.dateTime(tx.date)}${tx.note == null ? '' : ' · ${tx.note}'}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(Formatters.price(tx.totalUsd * rate, currency), style: context.text.titleSmall?.tabular),
            Text('@ ${Formatters.price(tx.priceUsd * rate, currency)}', style: context.text.labelSmall?.tabular),
          ],
        ),
      ),
    );
  }
}
