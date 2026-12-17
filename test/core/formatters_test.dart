import 'package:crypto_app/core/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Formatters.price', () {
    test('large prices use 2 decimals and grouping', () {
      expect(Formatters.price(67123.456, 'usd'), r'$67,123.46');
    });

    test('tiny prices keep significant digits instead of \$0.00', () {
      expect(Formatters.price(0.00001234, 'usd'), isNot(r'$0.00'));
      expect(Formatters.price(0.00001234, 'usd'), contains('1234'));
    });

    test('sub-dollar prices use 4 decimals', () {
      expect(Formatters.price(0.5123, 'usd'), r'$0.5123');
    });

    test('currency symbol follows the selected currency', () {
      expect(Formatters.price(10, 'eur'), contains('€'));
      expect(Formatters.price(10, 'inr'), contains('₹'));
    });

    test('JPY drops decimals for large values', () {
      expect(Formatters.priceDecimals(15000, currency: 'jpy'), 0);
    });
  });

  test('compactCurrency abbreviates large values', () {
    expect(Formatters.compactCurrency(1.23e12, 'usd'), r'$1.23T');
    expect(Formatters.compactCurrency(4.5e9, 'usd'), r'$4.5B');
  });

  test('percent is signed and null-safe', () {
    expect(Formatters.percent(2.345), '+2.35%');
    expect(Formatters.percent(-1.2), '-1.20%');
    expect(Formatters.percent(null), '—');
  });

  test('amount trims trailing zeros', () {
    expect(Formatters.amount(1.5), '1.5');
    expect(Formatters.amount(2), '2');
    expect(Formatters.amount(0.00012300), '0.000123');
  });

  test('relative time', () {
    final now = DateTime(2026, 1, 1, 12);
    expect(Formatters.relative(now.subtract(const Duration(seconds: 10)), now: now), 'just now');
    expect(Formatters.relative(now.subtract(const Duration(minutes: 5)), now: now), '5m ago');
    expect(Formatters.relative(now.subtract(const Duration(hours: 3)), now: now), '3h ago');
  });
}
