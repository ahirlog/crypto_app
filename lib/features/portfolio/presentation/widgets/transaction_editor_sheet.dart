import 'package:crypto_app/core/motion/haptics.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/theme/app_typography.dart';
import 'package:crypto_app/core/theme/tokens.dart';
import 'package:crypto_app/core/utils/context_ext.dart';
import 'package:crypto_app/core/utils/formatters.dart';
import 'package:crypto_app/core/utils/ids.dart';
import 'package:crypto_app/core/widgets/coin_avatar.dart';
import 'package:crypto_app/features/market/presentation/providers/live_price_providers.dart';
import 'package:crypto_app/features/market/presentation/providers/market_providers.dart';
import 'package:crypto_app/features/portfolio/domain/portfolio_calculator.dart';
import 'package:crypto_app/features/portfolio/domain/portfolio_transaction.dart';
import 'package:crypto_app/features/portfolio/presentation/providers/portfolio_providers.dart';
import 'package:crypto_app/features/search/domain/search_result.dart';
import 'package:crypto_app/features/search/presentation/widgets/coin_picker_sheet.dart';
import 'package:crypto_app/features/settings/presentation/providers/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> showTransactionEditor(
  BuildContext context, {
  SearchResult? coin,
  PortfolioTransaction? existing,
  TransactionType? type,
}) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  builder: (_) => _TransactionEditor(coin: coin, existing: existing, initialType: type),
);

class _TransactionEditor extends ConsumerStatefulWidget {
  const _TransactionEditor({this.coin, this.existing, this.initialType});
  final SearchResult? coin;
  final PortfolioTransaction? existing;
  final TransactionType? initialType;

  @override
  ConsumerState<_TransactionEditor> createState() => _TransactionEditorState();
}

class _TransactionEditorState extends ConsumerState<_TransactionEditor> {
  final _amount = TextEditingController();
  final _price = TextEditingController();
  final _fee = TextEditingController();
  final _note = TextEditingController();
  SearchResult? _coin;
  late TransactionType _type;
  late DateTime _date;
  double? _marketPrice;
  bool _loadingPrice = false;
  int _shake = 0;
  String? _coinError;
  String? _amountError;
  String? _priceError;

  double get _rate => ref.read(usdtRateOrNullProvider) ?? 1;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _type = e?.type ?? widget.initialType ?? TransactionType.buy;
    _date = e?.date ?? DateTime.now();
    if (e != null) {
      _coin = SearchResult(id: e.coinId, name: e.name, symbol: e.symbol, image: e.image);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _amount.text = Formatters.amount(e.amount);
        _price.text = _trim(e.priceUsd * _rate);
        if (e.feeUsd > 0) _fee.text = _trim(e.feeUsd * _rate);
        _note.text = e.note ?? '';
      });
    } else if (widget.coin != null) {
      _coin = widget.coin;
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadMarketPrice(prefill: true));
    }
  }

  String _trim(double v) => Formatters.amount(v, maxDecimals: Formatters.priceDecimals(v));

  @override
  void dispose() {
    _amount.dispose();
    _price.dispose();
    _fee.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _loadMarketPrice({bool prefill = false}) async {
    final coin = _coin;
    if (coin == null) return;
    final cached = ref.read(marketCoinProvider(coin.id));
    if (cached != null) {
      _setMarketPrice(cached.price, prefill);
      return;
    }
    setState(() => _loadingPrice = true);
    try {
      final r = await ref.read(marketRepositoryProvider).getCoinsByIds([coin.id], currency: ref.read(currencyProvider));
      if (mounted && r.data.isNotEmpty) _setMarketPrice(r.data.first.price, prefill);
    } catch (_) {
      // user can type the price manually
    } finally {
      if (mounted) setState(() => _loadingPrice = false);
    }
  }

  void _setMarketPrice(double p, bool prefill) {
    setState(() {
      _marketPrice = p;
      if (prefill || _price.text.isEmpty) _price.text = _trim(p);
      _priceError = null;
    });
  }

  Future<void> _chooseCoin() async {
    final picked = await pickCoin(context);
    if (picked == null || !mounted) return;
    setState(() {
      _coin = picked;
      _coinError = null;
      _price.clear();
    });
    await _loadMarketPrice(prefill: true);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(now) ? now : _date,
      firstDate: DateTime(2009),
      lastDate: now,
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_date));
    setState(() => _date = DateTime(d.year, d.month, d.day, t?.hour ?? _date.hour, t?.minute ?? _date.minute));
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final amount = parseDecimal(_amount.text);
    final price = parseDecimal(_price.text);
    final fee = parseDecimal(_fee.text) ?? 0;
    String? coinErr;
    String? amountErr;
    String? priceErr;
    if (_coin == null) coinErr = l10n.txErrorNoCoin;
    if (amount == null) {
      amountErr = l10n.txErrorRequired;
    } else if (amount <= 0) {
      amountErr = l10n.txErrorPositive;
    }
    if (price == null) {
      priceErr = l10n.txErrorRequired;
    } else if (price < 0) {
      priceErr = l10n.txErrorPositive;
    }
    if (coinErr == null && amountErr == null && _type == TransactionType.sell) {
      final held = PortfolioCalculator.holdingAmount(
        ref.read(transactionsControllerProvider),
        _coin!.id,
        excludingId: widget.existing?.id,
      );
      if (amount! > held + 1e-12) amountErr = l10n.txErrorExceedsHoldings(Formatters.amount(held));
    }
    if (coinErr != null || amountErr != null || priceErr != null) {
      Haptics.heavy();
      setState(() {
        _coinError = coinErr;
        _amountError = amountErr;
        _priceError = priceErr;
        _shake++;
      });
      return;
    }
    final coin = _coin!;
    final tx = PortfolioTransaction(
      id: widget.existing?.id ?? newId(),
      coinId: coin.id,
      symbol: coin.symbol,
      name: coin.name,
      image: coin.image,
      type: _type,
      amount: amount!,
      priceUsd: price! / _rate,
      feeUsd: fee / _rate,
      date: _date,
      note: _note.text.trim().isEmpty ? null : _note.text.trim(),
    );
    await ref.read(transactionsControllerProvider.notifier).upsert(tx);
    Haptics.medium();
    if (!mounted) return;
    Navigator.of(context).pop();
    context.showSnack(l10n.txSaved, icon: Icons.check_circle_rounded);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currency = ref.watch(usdtRateOrNullProvider) == null ? 'usd' : ref.watch(currencyProvider);
    final symbol = Formatters.currencySymbol(currency);
    final decimal = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];

    final form = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.existing == null ? l10n.txAddTitle : l10n.txEditTitle, style: context.text.titleLarge),
        const SizedBox(height: AppSpacing.lg),
        SegmentedButton<TransactionType>(
          segments: [
            ButtonSegment(
              value: TransactionType.buy,
              label: Text(l10n.txBuy),
              icon: const Icon(Icons.south_west_rounded),
            ),
            ButtonSegment(
              value: TransactionType.sell,
              label: Text(l10n.txSell),
              icon: const Icon(Icons.north_east_rounded),
            ),
          ],
          selected: {_type},
          onSelectionChanged: (s) {
            Haptics.selection();
            setState(() {
              _type = s.first;
              _amountError = null;
            });
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        _CoinField(coin: _coin, error: _coinError, onTap: widget.existing == null ? _chooseCoin : null),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: decimal,
          onChanged: (_) => setState(() => _amountError = null),
          decoration: InputDecoration(
            labelText: l10n.txAmount,
            errorText: _amountError,
            suffixText: _coin?.symbol.toUpperCase(),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _price,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: decimal,
          onChanged: (_) => setState(() => _priceError = null),
          decoration: InputDecoration(
            labelText: l10n.txPricePerCoin,
            errorText: _priceError,
            prefixText: '$symbol ',
            suffixIcon: _loadingPrice
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                  )
                : _marketPrice == null
                ? null
                : IconButton(
                    tooltip: l10n.txUseMarketPrice,
                    icon: const Icon(Icons.sync_rounded),
                    onPressed: () => _setMarketPrice(_marketPrice!, true),
                  ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _fee,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: decimal,
                decoration: InputDecoration(labelText: l10n.txFee, prefixText: '$symbol '),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: InputDecorator(
                  decoration: InputDecoration(labelText: l10n.txDate, suffixIcon: const Icon(Icons.event_rounded)),
                  child: Text(Formatters.date(_date), maxLines: 1),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _note,
          decoration: InputDecoration(labelText: l10n.txNote),
          maxLength: 120,
        ),
        ListenableBuilder(
          listenable: Listenable.merge([_amount, _price, _fee]),
          builder: (context, _) {
            final a = parseDecimal(_amount.text) ?? 0;
            final p = parseDecimal(_price.text) ?? 0;
            final f = parseDecimal(_fee.text) ?? 0;
            final total = _type == TransactionType.buy ? a * p + f : a * p - f;
            return Row(
              children: [
                Text(l10n.txTotal, style: context.text.titleSmall),
                const Spacer(),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder: (c, an) => FadeTransition(
                    opacity: an,
                    child: SlideTransition(
                      position: Tween(begin: const Offset(0, 0.3), end: Offset.zero).animate(an),
                      child: c,
                    ),
                  ),
                  child: Text(
                    Formatters.price(total, currency),
                    key: ValueKey(total),
                    style: context.text.titleLarge?.tabular,
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton(onPressed: _save, child: Text(l10n.commonSave)),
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

class _CoinField extends StatelessWidget {
  const _CoinField({required this.coin, required this.error, required this.onTap});
  final SearchResult? coin;
  final String? error;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: l10n.txCoin,
          errorText: error,
          suffixIcon: onTap == null ? null : const Icon(Icons.unfold_more_rounded),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: coin == null
              ? Text(
                  l10n.txSelectCoin,
                  key: const ValueKey('none'),
                  style: TextStyle(color: context.colors.onSurfaceVariant),
                )
              : Row(
                  key: ValueKey(coin!.id),
                  children: [
                    CoinAvatar(imageUrl: coin!.image, symbol: coin!.symbol, size: 22),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(child: Text(coin!.name, overflow: TextOverflow.ellipsis)),
                    const SizedBox(width: AppSpacing.xs),
                    Text(coin!.symbol.toUpperCase(), style: context.text.labelSmall),
                  ],
                ),
        ),
      ),
    );
  }
}
