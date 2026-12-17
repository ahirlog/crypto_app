import 'dart:math' as math;

import 'package:intl/intl.dart';

/// Currency-aware number formatting.
abstract final class Formatters {
  static final _symbolCache = <String, String>{};

  static String currencySymbol(String currency) => _symbolCache.putIfAbsent(
    currency,
    () => NumberFormat.simpleCurrency(name: currency.toUpperCase()).currencySymbol,
  );

  /// Decimal places that keep small prices meaningful:
  /// 67,123.45 · 1.2345 · 0.004213 · 0.00000001234
  static int priceDecimals(double value, {String currency = 'usd'}) {
    final v = value.abs();
    final zeroDecimalCurrency = currency == 'jpy' || currency == 'krw';
    if (v == 0) return 2;
    if (v >= 1000) return zeroDecimalCurrency ? 0 : 2;
    if (v >= 1) return 2;
    if (v >= 0.01) return 4;
    final leadingZeros = (-math.log(v) / math.ln10).floor();
    return math.min(leadingZeros + 4, 12);
  }

  static String price(double value, String currency) {
    final digits = priceDecimals(value, currency: currency);
    return NumberFormat.currency(
      name: currency.toUpperCase(),
      symbol: currencySymbol(currency),
      decimalDigits: digits,
    ).format(value);
  }

  /// Large money values: $1.23T, €456.7B.
  static String compactCurrency(double value, String currency) {
    if (value.abs() < 100000) return price(value, currency);
    return NumberFormat.compactCurrency(symbol: currencySymbol(currency), decimalDigits: 2).format(value);
  }

  static String compact(double value) => NumberFormat.compact().format(value);

  static String percent(double? value, {bool signed = true, int decimals = 2}) {
    if (value == null || value.isNaN) return '—';
    final sign = signed && value > 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(decimals)}%';
  }

  /// Crypto amounts: up to 8 decimals, trailing zeros trimmed.
  static String amount(double value, {int maxDecimals = 8}) {
    final f = NumberFormat.decimalPatternDigits(decimalDigits: maxDecimals);
    var s = f.format(value);
    if (s.contains('.')) {
      s = s.replaceFirst(RegExp(r'0+$'), '');
      if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    }
    return s;
  }

  static String signedPrice(double value, String currency) =>
      '${value >= 0 ? '+' : '−'}${price(value.abs(), currency)}';

  static String date(DateTime d) => DateFormat.yMMMd().format(d);
  static String dateTime(DateTime d) => DateFormat.yMMMd().add_Hm().format(d);
  static String time(DateTime d) => DateFormat.Hm().format(d);
  static String shortDate(DateTime d) => DateFormat.MMMd().format(d);

  /// "just now", "5m ago", "3h ago", "2d ago".
  static String relative(DateTime d, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(d);
    if (diff.inSeconds < 45) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 30) return '${diff.inDays}d ago';
    return date(d);
  }
}
