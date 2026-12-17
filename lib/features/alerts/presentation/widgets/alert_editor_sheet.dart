import 'package:crypto_app/core/motion/haptics.dart';
import 'package:crypto_app/core/motion/motion.dart';
import 'package:crypto_app/core/providers.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/theme/app_typography.dart';
import 'package:crypto_app/core/theme/tokens.dart';
import 'package:crypto_app/core/utils/context_ext.dart';
import 'package:crypto_app/core/utils/formatters.dart';
import 'package:crypto_app/core/utils/ids.dart';
import 'package:crypto_app/core/widgets/coin_avatar.dart';
import 'package:crypto_app/features/alerts/domain/alert_evaluator.dart';
import 'package:crypto_app/features/alerts/domain/price_alert.dart';
import 'package:crypto_app/features/alerts/presentation/providers/alerts_providers.dart';
import 'package:crypto_app/features/market/presentation/providers/live_price_providers.dart';
import 'package:crypto_app/features/market/presentation/providers/market_providers.dart';
import 'package:crypto_app/features/search/domain/search_result.dart';
import 'package:crypto_app/features/search/presentation/widgets/coin_picker_sheet.dart';
import 'package:crypto_app/features/settings/presentation/providers/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> showAlertEditor(BuildContext context, {SearchResult? coin}) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  builder: (_) => _AlertEditor(coin: coin),
);

class _AlertEditor extends ConsumerStatefulWidget {
  const _AlertEditor({this.coin});
  final SearchResult? coin;

  @override
  ConsumerState<_AlertEditor> createState() => _AlertEditorState();
}

class _AlertEditorState extends ConsumerState<_AlertEditor> {
  final _target = TextEditingController();
  SearchResult? _coin;
  double? _current;
  bool _repeat = false;
  bool _loading = false;
  String? _error;
  int _shake = 0;

  double get _rate => ref.read(usdtRateOrNullProvider) ?? 1;

  @override
  void initState() {
    super.initState();
    _coin = widget.coin;
    if (_coin != null) WidgetsBinding.instance.addPostFrameCallback((_) => _loadPrice());
  }

  @override
  void dispose() {
    _target.dispose();
    super.dispose();
  }

  Future<void> _loadPrice() async {
    final coin = _coin;
    if (coin == null) return;
    final known = ref.read(marketCoinProvider(coin.id));
    if (known != null) {
      setState(() => _current = known.price);
      return;
    }
    setState(() => _loading = true);
    try {
      final r = await ref.read(marketRepositoryProvider).getCoinsByIds([coin.id], currency: ref.read(currencyProvider));
      if (mounted && r.data.isNotEmpty) setState(() => _current = r.data.first.price);
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _applyPercent(double pct) {
    final c = _current;
    if (c == null) return;
    Haptics.selection();
    final v = c * (1 + pct / 100);
    _target.text = Formatters.amount(v, maxDecimals: Formatters.priceDecimals(v));
    setState(() => _error = null);
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final target = parseDecimal(_target.text);
    String? err;
    if (_coin == null) {
      err = l10n.txErrorNoCoin;
    } else if (target == null) {
      err = l10n.txErrorRequired;
    } else if (target <= 0) {
      err = l10n.txErrorPositive;
    } else if (_current != null && (target - _current!).abs() / _current! < 0.0005) {
      err = l10n.alertTargetEqualsCurrent;
    }
    if (err != null) {
      Haptics.heavy();
      setState(() {
        _error = err;
        _shake++;
      });
      return;
    }
    final coin = _coin!;
    final targetUsd = target! / _rate;
    final currentUsd = (_current ?? target) / _rate;
    final alert = PriceAlert(
      id: newId(),
      coinId: coin.id,
      symbol: coin.symbol,
      name: coin.name,
      image: coin.image,
      targetUsd: targetUsd,
      direction: AlertEvaluator.directionFor(targetUsd: targetUsd, currentUsd: currentUsd),
      repeat: _repeat ? AlertRepeat.always : AlertRepeat.once,
      createdAt: DateTime.now(),
    );
    final notifications = ref.read(notificationServiceProvider);
    await ref.read(alertsControllerProvider.notifier).upsert(alert);
    Haptics.medium();
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final granted = await notifications.isPermissionGranted();
    if (!granted && mounted) {
      final allow = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const Icon(Icons.notifications_active_outlined),
          title: Text(l10n.alertPermissionTitle),
          content: Text(l10n.alertPermissionMessage),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.commonCancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.alertPermissionAllow)),
          ],
        ),
      );
      final ok = allow ?? false ? await notifications.requestPermission() : false;
      if (!ok) messenger.showSnackBar(SnackBar(content: Text(l10n.alertPermissionDenied)));
    }
    navigator.pop();
    messenger.showSnackBar(SnackBar(content: Text(l10n.alertCreated)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currency = ref.watch(usdtRateOrNullProvider) == null ? 'usd' : ref.watch(currencyProvider);
    final coin = _coin;
    final live = coin == null || _current == null
        ? null
        : ref.watch(livePriceProvider(symbol: coin.symbol.toUpperCase(), reference: _current!))?.price;
    final current = live ?? _current;

    final form = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.alertNew, style: context.text.titleLarge),
        const SizedBox(height: AppSpacing.lg),
        InkWell(
          onTap: () async {
            final picked = await pickCoin(context);
            if (picked == null || !mounted) return;
            setState(() {
              _coin = picked;
              _current = null;
              _error = null;
            });
            await _loadPrice();
          },
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: InputDecorator(
            decoration: InputDecoration(labelText: l10n.txCoin, suffixIcon: const Icon(Icons.unfold_more_rounded)),
            child: coin == null
                ? Text(l10n.txSelectCoin, style: TextStyle(color: context.colors.onSurfaceVariant))
                : Row(
                    children: [
                      CoinAvatar(imageUrl: coin.image, symbol: coin.symbol, size: 22),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: Text(coin.name, overflow: TextOverflow.ellipsis)),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AnimatedSwitcher(
          duration: AppDurations.fast,
          child: _loading
              ? const LinearProgressIndicator(minHeight: 2)
              : current == null
              ? const SizedBox.shrink()
              : Text(
                  l10n.alertCurrentPrice(Formatters.price(current, currency)),
                  key: const ValueKey('price'),
                  style: context.text.bodySmall?.tabular,
                ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _target,
          autofocus: coin != null,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
          onChanged: (_) => setState(() => _error = null),
          decoration: InputDecoration(
            labelText: l10n.alertTargetPrice,
            errorText: _error,
            prefixText: '${Formatters.currencySymbol(currency)} ',
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            for (final p in const [-10.0, -5.0, 5.0, 10.0])
              ActionChip(
                label: Text(Formatters.percent(p, decimals: 0)),
                onPressed: current == null ? null : () => _applyPercent(p),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        ListenableBuilder(
          listenable: _target,
          builder: (context, _) {
            final t = parseDecimal(_target.text);
            if (t == null || current == null || t == current) return const SizedBox.shrink();
            final above = t > current;
            final color = above ? context.market.up : context.market.down;
            final distance = (t - current) / current * 100;
            return AnimatedContainer(
              duration: Motion.duration(context, AppDurations.medium),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                children: [
                  AnimatedRotation(
                    turns: above ? 0 : 0.5,
                    duration: Motion.duration(context, AppDurations.medium),
                    curve: AppCurves.overshoot,
                    child: Icon(Icons.trending_up_rounded, color: color),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      above ? l10n.alertAbove : l10n.alertBelow,
                      style: context.text.titleSmall?.copyWith(color: color),
                    ),
                  ),
                  Text(l10n.alertDistance(Formatters.percent(distance)), style: context.text.labelMedium?.tabular),
                ],
              ),
            );
          },
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _repeat,
          onChanged: (v) => setState(() => _repeat = v),
          title: Text(l10n.alertRepeat),
          subtitle: Text(l10n.alertRepeatHint),
        ),
        const SizedBox(height: AppSpacing.md),
        FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.notifications_active_outlined),
          label: Text(l10n.commonSave),
        ),
      ],
    );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
        child: _shake == 0
            ? form
            : form.animate(key: ValueKey(_shake)).shake(hz: 5, offset: const Offset(8, 0), duration: 420.ms),
      ),
    );
  }
}
