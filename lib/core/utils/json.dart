/// Defensive JSON helpers for third-party payloads.
double? asDouble(Object? v) => switch (v) {
  num() => v.toDouble(),
  String() => double.tryParse(v),
  _ => null,
};

int? asInt(Object? v) => switch (v) {
  int() => v,
  num() => v.toInt(),
  String() => int.tryParse(v),
  _ => null,
};

DateTime? asDate(Object? v) => v is String ? DateTime.tryParse(v) : null;

Map<String, Object?> asMap(Object? v) => v is Map ? v.cast<String, Object?>() : const {};

List<Object?> asList(Object? v) => v is List ? v.cast<Object?>() : const [];

String asString(Object? v, [String fallback = '']) => v is String ? v : fallback;
