import 'package:freezed_annotation/freezed_annotation.dart';

part 'price_alert.freezed.dart';
part 'price_alert.g.dart';

enum AlertDirection { above, below }

enum AlertRepeat { once, always }

/// Target stored in USD; evaluated against USD(T) prices.
@freezed
abstract class PriceAlert with _$PriceAlert {
  const factory PriceAlert({
    required String id,
    required String coinId,
    required String symbol,
    required String name,
    required String image,
    required double targetUsd,
    required AlertDirection direction,
    @Default(AlertRepeat.once) AlertRepeat repeat,
    @Default(true) bool isActive,

    /// Re-armed alerts can fire; set false right after firing (repeat mode)
    /// until price moves back across the target by the hysteresis band.
    @Default(true) bool armed,
    required DateTime createdAt,
    DateTime? lastTriggeredAt,
    @Default(0) int triggerCount,
  }) = _PriceAlert;

  factory PriceAlert.fromJson(Map<String, Object?> json) => _$PriceAlertFromJson(json);
}
