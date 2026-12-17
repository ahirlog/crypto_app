import 'package:crypto_app/core/motion/motion.dart';
import 'package:crypto_app/core/motion/staggered_entrance.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/theme/app_typography.dart';
import 'package:crypto_app/core/theme/tokens.dart';
import 'package:crypto_app/core/utils/context_ext.dart';
import 'package:crypto_app/core/utils/formatters.dart';
import 'package:crypto_app/core/widgets/change_badge.dart';
import 'package:crypto_app/features/coin_detail/domain/coin_detail.dart';
import 'package:crypto_app/features/portfolio/domain/portfolio_calculator.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class StatsGrid extends StatelessWidget {
  const StatsGrid({required this.detail, required this.currency, super.key});
  final CoinDetail detail;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String money(double? v) => v == null ? '—' : Formatters.compactCurrency(v, currency);
    String supply(double? v) => v == null ? '∞' : '${Formatters.compact(v)} ${detail.symbol.toUpperCase()}';
    final items = <(String, String, IconData)>[
      (l10n.detailMarketCap, money(detail.marketCap), Icons.pie_chart_outline_rounded),
      (l10n.detailVolume, money(detail.volume24h), Icons.bar_chart_rounded),
      (l10n.detailFdv, money(detail.fdv), Icons.donut_large_rounded),
      (l10n.detailCirculating, supply(detail.circulatingSupply), Icons.loop_rounded),
      (l10n.detailMaxSupply, supply(detail.maxSupply), Icons.all_inclusive_rounded),
      (l10n.detailTotalSupply, supply(detail.totalSupply), Icons.stacked_bar_chart_rounded),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final w = (c.maxWidth - AppSpacing.md) / 2;
        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            for (final (i, item) in items.indexed)
              StaggeredEntrance(
                index: i,
                id: '${detail.id}-$i',
                scope: 'stats',
                child: SizedBox(
                  width: w,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(item.$3, size: 14, color: context.colors.onSurfaceVariant),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(item.$1, style: context.text.labelSmall, overflow: TextOverflow.ellipsis),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            item.$2,
                            style: context.text.titleSmall?.tabular,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Supply progress (circulating / max) with animated fill.
class SupplyBar extends StatelessWidget {
  const SupplyBar({required this.detail, super.key});
  final CoinDetail detail;

  @override
  Widget build(BuildContext context) {
    final max = detail.maxSupply;
    final circ = detail.circulatingSupply;
    if (max == null || circ == null || max <= 0) return const SizedBox.shrink();
    final pct = (circ / max).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(context.l10n.detailCirculating, style: context.text.labelSmall),
              const Spacer(),
              Text('${(pct * 100).toStringAsFixed(1)}%', style: context.text.labelMedium?.tabular),
            ],
          ),
          const SizedBox(height: 6),
          _AnimatedBar(value: pct, color: context.colors.primary),
        ],
      ),
    );
  }
}

class _AnimatedBar extends StatelessWidget {
  const _AnimatedBar({required this.value, required this.color});
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: value),
    duration: Motion.duration(context, const Duration(milliseconds: 900)),
    curve: AppCurves.emphasized,
    builder: (context, v, _) => ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: LinearProgressIndicator(
        value: v,
        minHeight: 6,
        color: color,
        backgroundColor: context.colors.surfaceContainerHigh,
      ),
    ),
  );
}

/// 24h low ··●·· high with an animated marker for the current price.
class DayRangeBar extends StatelessWidget {
  const DayRangeBar({required this.low, required this.high, required this.price, required this.currency, super.key});
  final double low;
  final double high;
  final double price;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = high <= low ? 0.5 : ((price - low) / (high - low)).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.detailRange24h, style: context.text.titleSmall),
        const SizedBox(height: AppSpacing.md),
        LayoutBuilder(
          builder: (context, c) => TweenAnimationBuilder<double>(
            tween: Tween(end: t),
            duration: Motion.duration(context, AppDurations.slow),
            curve: AppCurves.standard,
            builder: (context, v, _) => SizedBox(
              height: 16,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Container(
                    height: 6,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(99),
                      gradient: LinearGradient(colors: [context.market.down, context.market.up]),
                    ),
                  ),
                  Positioned(
                    left: (c.maxWidth - 16) * v,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: context.colors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: context.colors.onSurface, width: 3),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Text('${l10n.detailLow} ${Formatters.price(low, currency)}', style: context.text.labelSmall?.tabular),
            const Spacer(),
            Text('${l10n.detailHigh} ${Formatters.price(high, currency)}', style: context.text.labelSmall?.tabular),
          ],
        ),
      ],
    );
  }
}

class PerformanceRow extends StatelessWidget {
  const PerformanceRow({required this.detail, super.key});
  final CoinDetail detail;

  @override
  Widget build(BuildContext context) {
    final items = [
      ('1h', detail.change1h),
      ('24h', detail.change24h),
      ('7d', detail.change7d),
      ('30d', detail.change30d),
      ('1y', detail.change1y),
    ];
    return Row(
      children: [
        for (final (label, v) in items)
          Expanded(
            child: Column(
              children: [
                Text(label, style: context.text.labelSmall),
                const SizedBox(height: 6),
                FittedBox(child: ChangeBadge(percent: v, dense: true)),
              ],
            ),
          ),
      ],
    );
  }
}

class AthAtlCard extends StatelessWidget {
  const AthAtlCard({required this.detail, required this.currency, super.key});
  final CoinDetail detail;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget row(String label, double? value, DateTime? date, double? pct) => ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: context.text.labelSmall),
      subtitle: Text(value == null ? '—' : Formatters.price(value, currency), style: context.text.titleSmall?.tabular),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          ChangeBadge(percent: pct, dense: true),
          if (date != null) ...[const SizedBox(height: 4), Text(Formatters.date(date), style: context.text.labelSmall)],
        ],
      ),
    );
    return Column(
      children: [
        row(l10n.detailAth, detail.ath, detail.athDate, detail.athChangePercent),
        row(l10n.detailAtl, detail.atl, detail.atlDate, detail.atlChangePercent),
      ],
    );
  }
}

class PositionCard extends StatelessWidget {
  const PositionCard({required this.holding, required this.currency, super.key});
  final Holding holding;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pnlColor = context.market.forChange(holding.unrealizedPnl);
    Widget cell(String label, String value, {Color? color}) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.text.labelSmall),
          const SizedBox(height: 4),
          Text(
            value,
            style: context.text.titleSmall?.tabular.copyWith(color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            cell(l10n.detailHoldings, '${Formatters.amount(holding.amount)} ${holding.symbol.toUpperCase()}'),
            cell(l10n.detailValue, Formatters.price(holding.value, currency)),
            cell(
              l10n.detailProfitLoss,
              '${Formatters.signedPrice(holding.unrealizedPnl, currency)} (${Formatters.percent(holding.unrealizedPnlPercent)})',
              color: pnlColor,
            ),
          ],
        ),
      ),
    );
  }
}

class AboutSection extends StatefulWidget {
  const AboutSection({required this.detail, super.key});
  final CoinDetail detail;

  @override
  State<AboutSection> createState() => _AboutSectionState();
}

class _AboutSectionState extends State<AboutSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final d = widget.detail;
    final text = d.description.isEmpty ? l10n.detailNoDescription : d.description;
    final long = text.length > 280;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.detailAbout(d.name), style: context.text.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        AnimatedSize(
          duration: Motion.duration(context, AppDurations.slow),
          curve: AppCurves.emphasized,
          alignment: Alignment.topCenter,
          child: Text(
            text,
            style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
            maxLines: _expanded || !long ? null : 5,
            overflow: _expanded || !long ? TextOverflow.visible : TextOverflow.fade,
          ),
        ),
        if (long)
          TextButton.icon(
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () => setState(() => _expanded = !_expanded),
            icon: AnimatedRotation(
              turns: _expanded ? 0.5 : 0,
              duration: AppDurations.medium,
              child: const Icon(Icons.expand_more_rounded),
            ),
            label: Text(_expanded ? l10n.detailReadLess : l10n.detailReadMore),
          ),
        if (d.categories.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final c in d.categories.take(8)) Chip(label: Text(c), visualDensity: VisualDensity.compact),
            ],
          ),
        ],
        if (d.genesisDate != null || d.hashingAlgorithm != null) ...[
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              if (d.genesisDate != null)
                Expanded(child: _KeyValue(l10n.detailGenesis, Formatters.date(d.genesisDate!))),
              if (d.hashingAlgorithm != null) Expanded(child: _KeyValue(l10n.detailAlgorithm, d.hashingAlgorithm!)),
            ],
          ),
        ],
      ],
    );
  }
}

class _KeyValue extends StatelessWidget {
  const _KeyValue(this.k, this.v);
  final String k;
  final String v;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(k, style: context.text.labelSmall),
      Text(v, style: context.text.titleSmall),
    ],
  );
}

class LinksSection extends StatelessWidget {
  const LinksSection({required this.links, super.key});
  final CoinLinks links;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = <(String, String?, IconData)>[
      (l10n.detailWebsite, links.homepage, Icons.language_rounded),
      (l10n.detailWhitepaper, links.whitepaper, Icons.description_outlined),
      (l10n.detailExplorer, links.explorer, Icons.travel_explore_rounded),
      ('X', links.twitter, Icons.alternate_email_rounded),
      ('Reddit', links.reddit, Icons.forum_outlined),
      ('GitHub', links.github, Icons.code_rounded),
    ].where((e) => e.$2 != null).toList();
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.detailLinks, style: context.text.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final (label, url, icon) in items)
              ActionChip(
                avatar: Icon(icon, size: 16),
                label: Text(label),
                onPressed: () => launchUrl(Uri.parse(url!), mode: LaunchMode.externalApplication),
              ),
          ],
        ),
      ],
    );
  }
}

class SentimentBar extends StatelessWidget {
  const SentimentBar({required this.upPercent, super.key});
  final double upPercent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = (upPercent / 100).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(l10n.detailSentiment, style: context.text.titleSmall),
            const Spacer(),
            Text(
              l10n.detailBullish('${upPercent.toStringAsFixed(0)}%'),
              style: context.text.labelMedium?.copyWith(color: context.market.up),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.5, end: t),
          duration: Motion.duration(context, const Duration(milliseconds: 900)),
          curve: AppCurves.emphasized,
          builder: (context, v, _) => ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: SizedBox(
              height: 6,
              child: Row(
                children: [
                  Expanded(
                    flex: (v * 1000).round().clamp(1, 1000),
                    child: Container(color: context.market.up),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    flex: ((1 - v) * 1000).round().clamp(1, 1000),
                    child: Container(color: context.market.down),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
