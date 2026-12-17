import 'dart:math' as math;

final _rng = math.Random();

/// Short, sortable, collision-resistant local id.
String newId() =>
    '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}${_rng.nextInt(1 << 32).toRadixString(36)}';

/// Lenient decimal parsing ("1,5" and "1 000.25" accepted).
double? parseDecimal(String raw) => double.tryParse(raw.trim().replaceAll(' ', '').replaceAll(',', '.'));
