import 'dart:async';

import 'package:crypto_app/core/config/app_config.dart';
import 'package:crypto_app/core/providers.dart';
import 'package:crypto_app/features/alerts/presentation/providers/alerts_providers.dart';
import 'package:crypto_app/features/market/presentation/providers/market_providers.dart';
import 'package:crypto_app/features/portfolio/presentation/providers/portfolio_providers.dart';
import 'package:crypto_app/features/settings/presentation/providers/settings_controller.dart';
import 'package:crypto_app/features/watchlist/presentation/providers/watchlist_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'live_price_providers.g.dart';

class LiveQuote {
  const LiveQuote({required this.priceUsdt, required this.change24h, required this.time});
  final double priceUsdt;
  final double change24h;
  final DateTime time;
}

class LivePrice {
  const LivePrice({required this.price, required this.change24h});

  /// In the display currency.
  final double price;
  final double change24h;
}

/// Latest Binance quotes by base symbol (`BTC`), flushed in 250ms batches so
/// bursts of ticks cause one rebuild.
@Riverpod(keepAlive: true)
class LivePrices extends _$LivePrices {
  final _pending = <String, LiveQuote>{};

  @override
  Map<String, LiveQuote> build() {
    final socket = ref.watch(binanceSocketProvider);
    final sub = socket.ticks.listen((t) {
      _pending[t.base] = LiveQuote(priceUsdt: t.close, change24h: t.changePercent, time: t.eventTime);
    });
    final flush = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (_pending.isEmpty) return;
      state = {...state, ..._pending};
      _pending.clear();
    });
    ref.onDispose(() {
      unawaited(sub.cancel());
      flush.cancel();
    });
    return const {};
  }
}

/// 1 USDT in the display currency.
@Riverpod(keepAlive: true)
Future<double> usdtRate(Ref ref) {
  final currency = ref.watch(currencyProvider);
  return ref.watch(marketRepositoryProvider).usdtRate(currency);
}

/// Synchronous rate with a USD fallback while loading.
@Riverpod(keepAlive: true)
double? usdtRateOrNull(Ref ref) {
  final currency = ref.watch(currencyProvider);
  return ref.watch(usdtRateProvider).value ?? (currency == 'usd' ? 1 : null);
}

/// Live price for a symbol, converted to the display currency and validated
/// against the REST [reference] price (guards against symbol collisions).
@riverpod
LivePrice? livePrice(Ref ref, {required String symbol, required double reference}) {
  final quote = ref.watch(livePricesProvider.select((m) => m[symbol.toUpperCase()]));
  if (quote == null) return null;
  final rate = ref.watch(usdtRateOrNullProvider);
  if (rate == null) return null;
  final price = quote.priceUsdt * rate;
  if (reference > 0 && (price - reference).abs() / reference > AppConfig.liveDeviationGuard) return null;
  return LivePrice(price: price, change24h: quote.change24h);
}

/// Keeps the socket subscribed to exactly the symbols the user can see or
/// cares about: top coins, watchlist, holdings, alert coins.
@Riverpod(keepAlive: true)
Set<String> liveSubscriptions(Ref ref) {
  final socket = ref.watch(binanceSocketProvider);
  final enabled = ref.watch(settingsControllerProvider.select((s) => s.liveUpdates));
  if (!enabled) {
    socket.setSymbols(const {});
    return const {};
  }
  final top = ref.watch(
    marketsControllerProvider.select((s) => s.value?.coins.take(AppConfig.liveTopCoins).map((c) => c.ticker).join(',')),
  );
  final watched = ref.watch(watchlistCoinsProvider.select((s) => s.value?.map((c) => c.ticker).join(',')));
  final held = ref.watch(
    transactionsControllerProvider.select((t) => t.map((x) => x.symbol.toUpperCase()).toSet().join(',')),
  );
  final alerting = ref.watch(
    alertsControllerProvider.select(
      (a) => a.where((x) => x.isActive).map((x) => x.symbol.toUpperCase()).toSet().join(','),
    ),
  );
  final symbols = [top, watched, held, alerting]
      .whereType<String>()
      .expand((s) => s.split(','))
      .where((s) => s.isNotEmpty && !AppConfig.stablecoins.contains(s))
      .toSet();
  socket.setSymbols(symbols);
  return symbols;
}
