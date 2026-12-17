import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/theme/app_typography.dart';
import 'package:crypto_app/core/theme/tokens.dart';
import 'package:crypto_app/core/utils/formatters.dart';
import 'package:crypto_app/core/widgets/animated_price_text.dart';
import 'package:crypto_app/core/widgets/change_badge.dart';
import 'package:crypto_app/core/widgets/coin_avatar.dart';
import 'package:crypto_app/core/widgets/pressable.dart';
import 'package:crypto_app/features/portfolio/domain/portfolio_calculator.dart';
import 'package:flutter/material.dart';

class HoldingTile extends StatelessWidget {
  const HoldingTile({required this.holding, required this.currency, required this.onTap, super.key});
  final Holding holding;
  final String currency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final h = holding;
    return Pressable(
      onTap: onTap,
      scale: 0.985,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        child: Row(
          children: [
            CoinAvatar(
              imageUrl: h.image,
              symbol: h.symbol,
              size: 38,
              heroTag: CoinAvatar.heroTagFor(h.coinId, 'portfolio'),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(h.name, style: context.text.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(
                    '${Formatters.amount(h.amount)} ${h.symbol.toUpperCase()}',
                    style: context.text.labelSmall?.tabular,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                AnimatedPriceText(value: h.value, currency: currency, style: context.text.titleSmall),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      Formatters.signedPrice(h.unrealizedPnl, currency),
                      style: context.text.labelSmall?.tabular.copyWith(
                        color: context.market.forChange(h.unrealizedPnl),
                      ),
                    ),
                    const SizedBox(width: 4),
                    ChangeBadge(percent: h.unrealizedPnlPercent, dense: true),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
