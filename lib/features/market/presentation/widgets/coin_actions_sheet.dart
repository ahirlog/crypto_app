import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/theme/tokens.dart';
import 'package:crypto_app/core/utils/context_ext.dart';
import 'package:crypto_app/core/widgets/coin_avatar.dart';
import 'package:crypto_app/features/alerts/presentation/widgets/alert_editor_sheet.dart';
import 'package:crypto_app/features/market/domain/coin.dart';
import 'package:crypto_app/features/market/presentation/widgets/coin_tile.dart';
import 'package:crypto_app/features/portfolio/presentation/widgets/transaction_editor_sheet.dart';
import 'package:crypto_app/features/search/domain/search_result.dart';
import 'package:crypto_app/features/watchlist/presentation/providers/watchlist_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

SearchResult coinRef(Coin c) => SearchResult(id: c.id, name: c.name, symbol: c.symbol, image: c.image, rank: c.rank);

Future<void> showCoinActions(BuildContext context, Coin coin) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  builder: (_) => _CoinActionsSheet(coin: coin),
);

class _CoinActionsSheet extends ConsumerWidget {
  const _CoinActionsSheet({required this.coin});
  final Coin coin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final watched = ref.watch(isWatchedProvider(coin.id));
    final actions = <(IconData, String, VoidCallback)>[
      (
        watched ? Icons.star_rounded : Icons.star_outline_rounded,
        watched ? l10n.actionRemoveFromWatchlist : l10n.actionAddToWatchlist,
        () => ref.read(watchlistControllerProvider.notifier).toggle(coin.id),
      ),
      (Icons.add_alert_outlined, l10n.actionCreateAlert, () => showAlertEditor(context, coin: coinRef(coin))),
      (Icons.add_card_outlined, l10n.actionAddTransaction, () => showTransactionEditor(context, coin: coinRef(coin))),
      (Icons.open_in_new_rounded, l10n.actionViewDetails, () => openCoin(context, coin, scope: 'sheet')),
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: CoinAvatar(imageUrl: coin.image, symbol: coin.symbol),
              title: Text(coin.name, style: context.text.titleMedium),
              subtitle: Text(coin.ticker),
            ),
            const Divider(),
            for (final (i, a) in actions.indexed)
              ListTile(
                leading: Icon(a.$1),
                title: Text(a.$2),
                onTap: () {
                  Navigator.of(context).pop();
                  a.$3();
                },
              ).animate().fadeIn(delay: (40 * i).ms, duration: 250.ms).slideX(begin: 0.06, end: 0),
          ],
        ),
      ),
    );
  }
}
