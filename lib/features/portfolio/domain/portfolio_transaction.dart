import 'package:freezed_annotation/freezed_annotation.dart';

part 'portfolio_transaction.freezed.dart';
part 'portfolio_transaction.g.dart';

enum TransactionType { buy, sell }

/// A buy/sell entry. Money values are stored in USD so totals stay consistent
/// when the display currency changes.
@freezed
abstract class PortfolioTransaction with _$PortfolioTransaction {
  const factory PortfolioTransaction({
    required String id,
    required String coinId,
    required String symbol,
    required String name,
    required String image,
    required TransactionType type,
    required double amount,
    required double priceUsd,
    @Default(0) double feeUsd,
    required DateTime date,
    String? note,
  }) = _PortfolioTransaction;

  const PortfolioTransaction._();

  factory PortfolioTransaction.fromJson(Map<String, Object?> json) => _$PortfolioTransactionFromJson(json);

  double get totalUsd => amount * priceUsd;
}
