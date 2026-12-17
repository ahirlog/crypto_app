import 'package:crypto_app/features/alerts/domain/price_alert.dart';

enum AlertDecision { none, trigger, rearm }

/// Pure, state-based alert logic with hysteresis so an alert never spams
/// while price hovers around the target.
abstract final class AlertEvaluator {
  static const rearmBand = 0.01;

  static AlertDecision decide(PriceAlert alert, double priceUsd) {
    if (!alert.isActive || priceUsd <= 0) return AlertDecision.none;
    final target = alert.targetUsd;
    final reached = switch (alert.direction) {
      AlertDirection.above => priceUsd >= target,
      AlertDirection.below => priceUsd <= target,
    };
    if (alert.armed) return reached ? AlertDecision.trigger : AlertDecision.none;
    final backAcross = switch (alert.direction) {
      AlertDirection.above => priceUsd < target * (1 - rearmBand),
      AlertDirection.below => priceUsd > target * (1 + rearmBand),
    };
    return backAcross ? AlertDecision.rearm : AlertDecision.none;
  }

  /// State after a decision has been applied.
  static PriceAlert apply(PriceAlert alert, AlertDecision decision, DateTime now) => switch (decision) {
    AlertDecision.none => alert,
    AlertDecision.rearm => alert.copyWith(armed: true),
    AlertDecision.trigger => alert.copyWith(
      armed: false,
      isActive: alert.repeat == AlertRepeat.always,
      lastTriggeredAt: now,
      triggerCount: alert.triggerCount + 1,
    ),
  };

  /// Direction implied by target vs current price.
  static AlertDirection directionFor({required double targetUsd, required double currentUsd}) =>
      targetUsd >= currentUsd ? AlertDirection.above : AlertDirection.below;

  /// Progress toward the target (0..1) measured from [referenceUsd].
  static double progress(PriceAlert alert, double currentUsd, double referenceUsd) {
    final span = (alert.targetUsd - referenceUsd).abs();
    if (span == 0) return 1;
    final moved = alert.direction == AlertDirection.above ? currentUsd - referenceUsd : referenceUsd - currentUsd;
    return (moved / span).clamp(0.0, 1.0);
  }
}
