import 'dart:async';

import 'package:crypto_app/core/logging/app_logger.dart';
import 'package:crypto_app/core/providers.dart';
import 'package:crypto_app/core/storage/local_collection.dart';
import 'package:crypto_app/core/utils/formatters.dart';
import 'package:crypto_app/features/alerts/domain/alert_evaluator.dart';
import 'package:crypto_app/features/alerts/domain/price_alert.dart';
import 'package:crypto_app/features/market/presentation/providers/live_price_providers.dart';
import 'package:crypto_app/features/market/presentation/providers/market_providers.dart';
import 'package:crypto_app/features/settings/presentation/providers/settings_controller.dart';
import 'package:crypto_app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'alerts_providers.g.dart';

@Riverpod(keepAlive: true)
class AlertsController extends _$AlertsController {
  late LocalCollection<PriceAlert> _store;

  @override
  List<PriceAlert> build() {
    _store = LocalCollection(
      ref.watch(appStorageProvider).alerts,
      fromJson: PriceAlert.fromJson,
      toJson: (a) => a.toJson(),
      idOf: (a) => a.id,
    );
    return _sorted(_store.all());
  }

  static List<PriceAlert> _sorted(List<PriceAlert> list) {
    final copy = [...list]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(copy);
  }

  Future<void> upsert(PriceAlert alert) async {
    state = _sorted([...state.where((a) => a.id != alert.id), alert]);
    await _store.put(alert);
  }

  Future<void> upsertAll(Iterable<PriceAlert> alerts) async {
    final byId = {for (final a in state) a.id: a, for (final a in alerts) a.id: a};
    state = _sorted(byId.values.toList());
    for (final a in alerts) {
      await _store.put(a);
    }
  }

  Future<void> remove(String id) async {
    state = state.where((a) => a.id != id).toList(growable: false);
    await _store.delete(id);
  }

  Future<void> setActive(PriceAlert alert, {required bool active}) =>
      upsert(alert.copyWith(isActive: active, armed: true));
}

class AlertEvent {
  const AlertEvent(this.alert, this.priceUsd);
  final PriceAlert alert;
  final double priceUsd;
}

/// Evaluates alerts against live ticks and a 60s REST poll (for coins
/// without a Binance pair). Emits the last fired [AlertEvent] for in-app UI.
@Riverpod(keepAlive: true)
class AlertEngine extends _$AlertEngine {
  final _referenceUsd = <String, double>{};

  @override
  AlertEvent? build() {
    ref.listen(livePricesProvider, (_, live) {
      final prices = <String, double>{};
      for (final a in ref.read(alertsControllerProvider)) {
        final q = live[a.symbol.toUpperCase()];
        final reference = _referenceUsd[a.coinId];
        if (q == null || reference == null) continue;
        if ((q.priceUsdt - reference).abs() / reference > 0.05) continue;
        prices[a.coinId] = q.priceUsdt;
      }
      _evaluate(prices);
    });
    final timer = Timer.periodic(const Duration(seconds: 60), (_) => _poll());
    final first = Timer(const Duration(seconds: 3), _poll);
    ref.onDispose(() {
      timer.cancel();
      first.cancel();
    });
    return null;
  }

  Future<void> _poll() async {
    if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.paused) return;
    final ids = ref.read(alertsControllerProvider).where((a) => a.isActive).map((a) => a.coinId).toSet().toList();
    if (ids.isEmpty) return;
    try {
      final prices = await ref.read(marketRepositoryProvider).usdPrices(ids);
      if (!ref.mounted) return;
      _referenceUsd.addAll(prices);
      _evaluate(prices);
    } catch (e) {
      AppLogger.d('alert poll failed: $e', tag: 'alerts');
    }
  }

  void _evaluate(Map<String, double> pricesUsd) {
    if (pricesUsd.isEmpty) return;
    final now = DateTime.now();
    final updates = <PriceAlert>[];
    for (final alert in ref.read(alertsControllerProvider)) {
      final price = pricesUsd[alert.coinId];
      if (price == null) continue;
      final decision = AlertEvaluator.decide(alert, price);
      if (decision == AlertDecision.none) continue;
      final next = AlertEvaluator.apply(alert, decision, now);
      updates.add(next);
      if (decision == AlertDecision.trigger) _fire(next, price);
    }
    if (updates.isNotEmpty) unawaited(ref.read(alertsControllerProvider.notifier).upsertAll(updates));
  }

  void _fire(PriceAlert alert, double priceUsd) {
    state = AlertEvent(alert, priceUsd);
    final rate = ref.read(usdtRateOrNullProvider);
    final currency = rate == null ? 'usd' : ref.read(currencyProvider);
    final r = rate ?? 1;
    final l10n = lookupAppLocalizations(const Locale('en'));
    final target = Formatters.price(alert.targetUsd * r, currency);
    final now = Formatters.price(priceUsd * r, currency);
    unawaited(
      ref
          .read(notificationServiceProvider)
          .show(
            id: alert.id.hashCode & 0x7fffffff,
            title: alert.direction == AlertDirection.above
                ? l10n.alertNotificationTitleAbove(alert.symbol.toUpperCase(), target)
                : l10n.alertNotificationTitleBelow(alert.symbol.toUpperCase(), target),
            body: l10n.alertNotificationBody(alert.name, now),
            payload: alert.coinId,
          ),
    );
  }
}
