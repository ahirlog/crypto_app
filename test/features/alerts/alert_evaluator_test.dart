import 'package:crypto_app/features/alerts/domain/alert_evaluator.dart';
import 'package:crypto_app/features/alerts/domain/price_alert.dart';
import 'package:flutter_test/flutter_test.dart';

PriceAlert alert({
  AlertDirection direction = AlertDirection.above,
  AlertRepeat repeat = AlertRepeat.once,
  double target = 100,
}) => PriceAlert(
  id: '1',
  coinId: 'bitcoin',
  symbol: 'btc',
  name: 'Bitcoin',
  image: '',
  targetUsd: target,
  direction: direction,
  repeat: repeat,
  createdAt: DateTime(2026),
);

void main() {
  final now = DateTime(2026, 2);

  test('above alert fires on reaching target', () {
    final a = alert();
    expect(AlertEvaluator.decide(a, 99), AlertDecision.none);
    expect(AlertEvaluator.decide(a, 100), AlertDecision.trigger);
  });

  test('below alert mirrors', () {
    final a = alert(direction: AlertDirection.below);
    expect(AlertEvaluator.decide(a, 101), AlertDecision.none);
    expect(AlertEvaluator.decide(a, 95), AlertDecision.trigger);
  });

  test('one-shot deactivates after firing', () {
    final fired = AlertEvaluator.apply(alert(), AlertDecision.trigger, now);
    expect(fired.isActive, isFalse);
    expect(fired.triggerCount, 1);
    expect(fired.lastTriggeredAt, now);
    expect(AlertEvaluator.decide(fired, 150), AlertDecision.none);
  });

  test('repeating alert does not spam while hovering; re-arms past band', () {
    var a = AlertEvaluator.apply(alert(repeat: AlertRepeat.always), AlertDecision.trigger, now);
    expect(a.isActive, isTrue);
    expect(a.armed, isFalse);
    expect(AlertEvaluator.decide(a, 101), AlertDecision.none);
    expect(AlertEvaluator.decide(a, 99.5), AlertDecision.none, reason: 'inside 1% hysteresis band');
    final d = AlertEvaluator.decide(a, 98.9);
    expect(d, AlertDecision.rearm);
    a = AlertEvaluator.apply(a, d, now);
    expect(AlertEvaluator.decide(a, 100.2), AlertDecision.trigger);
  });

  test('inactive alerts and bad prices never fire', () {
    expect(AlertEvaluator.decide(alert().copyWith(isActive: false), 500), AlertDecision.none);
    expect(AlertEvaluator.decide(alert(direction: AlertDirection.below), 0), AlertDecision.none);
  });

  test('direction and progress helpers', () {
    expect(AlertEvaluator.directionFor(targetUsd: 110, currentUsd: 100), AlertDirection.above);
    expect(AlertEvaluator.directionFor(targetUsd: 90, currentUsd: 100), AlertDirection.below);
    expect(AlertEvaluator.progress(alert(), 90, 80), closeTo(0.5, 1e-9));
    expect(AlertEvaluator.progress(alert(), 70, 80), 0);
  });

  test('json roundtrip', () {
    final a = alert(repeat: AlertRepeat.always);
    expect(PriceAlert.fromJson(a.toJson()), a);
  });
}
