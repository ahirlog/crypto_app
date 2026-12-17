import 'package:crypto_app/app/router/routes.dart';
import 'package:crypto_app/core/motion/motion.dart';
import 'package:crypto_app/core/motion/staggered_entrance.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/theme/app_typography.dart';
import 'package:crypto_app/core/theme/tokens.dart';
import 'package:crypto_app/core/utils/context_ext.dart';
import 'package:crypto_app/core/utils/formatters.dart';
import 'package:crypto_app/core/widgets/coin_avatar.dart';
import 'package:crypto_app/core/widgets/section_header.dart';
import 'package:crypto_app/core/widgets/state_views.dart';
import 'package:crypto_app/features/alerts/domain/price_alert.dart';
import 'package:crypto_app/features/alerts/presentation/providers/alerts_providers.dart';
import 'package:crypto_app/features/alerts/presentation/widgets/alert_editor_sheet.dart';
import 'package:crypto_app/features/market/presentation/providers/live_price_providers.dart';
import 'package:crypto_app/features/market/presentation/providers/market_providers.dart';
import 'package:crypto_app/features/settings/presentation/providers/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AlertsScreen extends ConsumerWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final alerts = ref.watch(alertsControllerProvider);
    final active = alerts.where((a) => a.isActive).toList();
    final triggered = alerts.where((a) => !a.isActive).toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.alertsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'alerts-fab',
        onPressed: () => showAlertEditor(context),
        icon: const Icon(Icons.add_alert_rounded),
        label: Text(l10n.alertNew),
      ).animate().scale(delay: 200.ms, curve: Curves.easeOutBack),
      body: alerts.isEmpty
          ? EmptyView(
              icon: Icons.notifications_none_rounded,
              title: l10n.alertsEmptyTitle,
              message: l10n.alertsEmptyMessage,
            )
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, 0),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline_rounded, size: 16, color: context.colors.onSurfaceVariant),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(child: Text(l10n.alertsForegroundNote, style: context.text.bodySmall)),
                      ],
                    ),
                  ),
                ),
                if (active.isNotEmpty) ...[
                  SliverToBoxAdapter(child: SectionHeader(title: '${l10n.alertsActive} · ${active.length}')),
                  _AlertList(alerts: active, scope: 'active'),
                ],
                if (triggered.isNotEmpty) ...[
                  SliverToBoxAdapter(child: SectionHeader(title: '${l10n.alertsTriggered} · ${triggered.length}')),
                  _AlertList(alerts: triggered, scope: 'triggered'),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 96)),
              ],
            ),
    );
  }
}

class _AlertList extends ConsumerWidget {
  const _AlertList({required this.alerts, required this.scope});
  final List<PriceAlert> alerts;
  final String scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return SliverList.builder(
      itemCount: alerts.length,
      itemBuilder: (context, i) {
        final a = alerts[i];
        return StaggeredEntrance(
          key: ValueKey(a.id),
          index: i,
          id: a.id,
          scope: 'alerts-$scope',
          child: Dismissible(
            key: ValueKey('dismiss-${a.id}'),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: AppSpacing.xl),
              color: context.colors.error.withValues(alpha: 0.15),
              child: Icon(Icons.delete_outline_rounded, color: context.colors.error),
            ),
            onDismissed: (_) {
              final ctrl = ref.read(alertsControllerProvider.notifier);
              ctrl.remove(a.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.alertDeleted),
                  action: SnackBarAction(label: l10n.commonUndo, onPressed: () => ctrl.upsert(a)),
                ),
              );
            },
            child: _AlertTile(alert: a),
          ),
        );
      },
    );
  }
}

class _AlertTile extends ConsumerWidget {
  const _AlertTile({required this.alert});
  final PriceAlert alert;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final rate = ref.watch(usdtRateOrNullProvider);
    final currency = rate == null ? 'usd' : ref.watch(currencyProvider);
    final r = rate ?? 1;
    final market = ref.watch(marketCoinProvider(alert.coinId));
    final live = market == null ? null : ref.watch(livePriceProvider(symbol: market.ticker, reference: market.price));
    final current = live?.price ?? market?.price;
    final target = alert.targetUsd * r;
    final above = alert.direction == AlertDirection.above;
    final color = above ? context.market.up : context.market.down;
    final distance = current == null || current == 0 ? null : (target - current) / current * 100;

    return InkWell(
      onTap: () => context.push(AppRoutes.coin(alert.coinId)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                CoinAvatar(imageUrl: alert.image, symbol: alert.symbol, size: 38),
                Positioned(
                  right: -4,
                  bottom: -4,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(color: context.colors.surface, shape: BoxShape.circle),
                    child: Icon(
                      above ? Icons.arrow_circle_up_rounded : Icons.arrow_circle_down_rounded,
                      size: 16,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${alert.symbol.toUpperCase()} · ${above ? l10n.alertAbove : l10n.alertBelow}',
                    style: context.text.labelMedium?.copyWith(color: context.colors.onSurfaceVariant),
                  ),
                  Text(Formatters.price(target, currency), style: context.text.titleMedium?.tabular),
                  const SizedBox(height: 4),
                  if (!alert.isActive && alert.lastTriggeredAt != null)
                    Text(
                      l10n.alertTriggeredAt(Formatters.relative(alert.lastTriggeredAt!)),
                      style: context.text.labelSmall,
                    )
                  else if (current != null)
                    Row(
                      children: [
                        Text(Formatters.price(current, currency), style: context.text.labelSmall?.tabular),
                        if (distance != null) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            l10n.alertDistance(Formatters.percent(distance)),
                            style: context.text.labelSmall?.copyWith(color: color),
                          ),
                        ],
                      ],
                    ),
                  if (alert.isActive && distance != null) ...[
                    const SizedBox(height: 6),
                    TweenAnimationBuilder<double>(
                      tween: Tween(end: (1 - (distance.abs() / 20)).clamp(0.02, 1.0)),
                      duration: Motion.duration(context, AppDurations.slow),
                      curve: AppCurves.standard,
                      builder: (context, v, _) => ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: v,
                          minHeight: 4,
                          color: color,
                          backgroundColor: context.colors.surfaceContainerHigh,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Switch(
              value: alert.isActive,
              onChanged: (v) => ref.read(alertsControllerProvider.notifier).setActive(alert, active: v),
            ),
          ],
        ),
      ),
    );
  }
}
