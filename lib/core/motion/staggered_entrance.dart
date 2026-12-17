import 'dart:math' as math;

import 'package:crypto_app/core/motion/motion.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Fades + slides list items in with a capped stagger. Each [id] animates only
/// the first time it appears in a [scope], so scrolling back is calm.
class StaggeredEntrance extends StatelessWidget {
  const StaggeredEntrance({
    required this.index,
    required this.id,
    required this.child,
    this.scope = 'default',
    this.axis = Axis.vertical,
    super.key,
  });

  final int index;
  final String id;
  final String scope;
  final Axis axis;
  final Widget child;

  static final _seen = <String>{};

  /// Forget everything (e.g. on pull-to-refresh to replay the entrance).
  static void reset(String scope) => _seen.removeWhere((k) => k.startsWith('$scope/'));

  @override
  Widget build(BuildContext context) {
    final key = '$scope/$id';
    if (Motion.reduced(context) || _seen.contains(key)) return child;
    _seen.add(key);
    if (_seen.length > 3000) _seen.remove(_seen.first);
    final delay = AppDurations.stagger * math.min(index, 10);
    final a = child.animate(delay: delay).fadeIn(duration: AppDurations.slow, curve: AppCurves.enter);
    return axis == Axis.vertical
        ? a.slideY(begin: 0.18, end: 0, duration: AppDurations.slow, curve: AppCurves.enter)
        : a.slideX(begin: 0.18, end: 0, duration: AppDurations.slow, curve: AppCurves.enter);
  }
}
