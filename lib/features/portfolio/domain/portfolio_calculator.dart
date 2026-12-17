import 'package:crypto_app/features/portfolio/domain/portfolio_transaction.dart';

/// Per-coin position (all money in the display currency).
class Holding {
  const Holding({
    required this.coinId,
    required this.symbol,
    required this.name,
    required this.image,
    required this.amount,
    required this.averageCost,
    required this.costBasis,
    required this.price,
    required this.realizedPnl,
    this.change24h,
    this.allocation = 0,
  });

  final String coinId;
  final String symbol;
  final String name;
  final String image;
  final double amount;
  final double averageCost;
  final double costBasis;

  /// Current price; 0 when unknown.
  final double price;
  final double realizedPnl;
  final double? change24h;

  /// Share of total portfolio value, 0..1.
  final double allocation;

  double get value => amount * price;
  double get unrealizedPnl => value - costBasis;
  double get unrealizedPnlPercent => costBasis == 0 ? 0 : unrealizedPnl / costBasis * 100;

  /// Value change over 24h implied by [change24h].
  double get change24hValue {
    final c = change24h;
    if (c == null || c <= -100) return 0;
    return value - value / (1 + c / 100);
  }

  Holding withAllocation(double a) => Holding(
    coinId: coinId,
    symbol: symbol,
    name: name,
    image: image,
    amount: amount,
    averageCost: averageCost,
    costBasis: costBasis,
    price: price,
    realizedPnl: realizedPnl,
    change24h: change24h,
    allocation: a,
  );
}

class PortfolioSummary {
  const PortfolioSummary({required this.holdings, required this.realizedPnl});

  static const empty = PortfolioSummary(holdings: [], realizedPnl: 0);

  /// Open positions sorted by value (desc).
  final List<Holding> holdings;
  final double realizedPnl;

  double get totalValue => holdings.fold(0, (s, h) => s + h.value);
  double get totalCost => holdings.fold(0, (s, h) => s + h.costBasis);
  double get unrealizedPnl => totalValue - totalCost;
  double get unrealizedPnlPercent => totalCost == 0 ? 0 : unrealizedPnl / totalCost * 100;
  double get change24hValue => holdings.fold(0, (s, h) => s + h.change24hValue);
  double get change24hPercent {
    final before = totalValue - change24hValue;
    return before <= 0 ? 0 : change24hValue / before * 100;
  }

  bool get isEmpty => holdings.isEmpty;
}

class CoinQuote {
  const CoinQuote({required this.price, this.change24h});
  final double price;
  final double? change24h;
}

/// Pure portfolio maths using the weighted-average cost method.
abstract final class PortfolioCalculator {
  static const _dust = 1e-12;

  /// [quotes] are in the display currency; [usdRate] converts stored USD
  /// values into that currency.
  static PortfolioSummary compute(
    List<PortfolioTransaction> transactions,
    Map<String, CoinQuote> quotes, {
    double usdRate = 1,
  }) {
    final sorted = [...transactions]..sort((a, b) => a.date.compareTo(b.date));
    final positions = <String, _Position>{};
    var realized = 0.0;

    for (final tx in sorted) {
      final p = positions.putIfAbsent(tx.coinId, () => _Position(tx));
      final price = tx.priceUsd * usdRate;
      final fee = tx.feeUsd * usdRate;
      switch (tx.type) {
        case TransactionType.buy:
          p.amount += tx.amount;
          p.cost += tx.amount * price + fee;
        case TransactionType.sell:
          final qty = tx.amount > p.amount ? p.amount : tx.amount;
          final avg = p.amount > _dust ? p.cost / p.amount : 0.0;
          final pnl = qty * (price - avg) - fee;
          p.realized += pnl;
          realized += pnl;
          p.amount -= qty;
          p.cost -= qty * avg;
          if (p.amount <= _dust) {
            p.amount = 0;
            p.cost = 0;
          }
      }
    }

    final holdings = <Holding>[
      for (final p in positions.values)
        if (p.amount > _dust)
          Holding(
            coinId: p.meta.coinId,
            symbol: p.meta.symbol,
            name: p.meta.name,
            image: p.meta.image,
            amount: p.amount,
            averageCost: p.cost / p.amount,
            costBasis: p.cost,
            price: quotes[p.meta.coinId]?.price ?? 0,
            change24h: quotes[p.meta.coinId]?.change24h,
            realizedPnl: p.realized,
          ),
    ];
    final total = holdings.fold<double>(0, (s, h) => s + h.value);
    final withAlloc = [for (final h in holdings) h.withAllocation(total == 0 ? 0 : h.value / total)]
      ..sort((a, b) => b.value.compareTo(a.value));
    return PortfolioSummary(holdings: withAlloc, realizedPnl: realized);
  }

  /// Amount of [coinId] held, optionally ignoring one transaction (editing).
  static double holdingAmount(List<PortfolioTransaction> txs, String coinId, {String? excludingId}) {
    final relevant = txs.where((t) => t.coinId == coinId && t.id != excludingId).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    var amount = 0.0;
    for (final t in relevant) {
      amount += t.type == TransactionType.buy ? t.amount : -t.amount;
      if (amount < 0) amount = 0;
    }
    return amount;
  }
}

class _Position {
  _Position(this.meta);
  final PortfolioTransaction meta;
  double amount = 0;
  double cost = 0;
  double realized = 0;
}
