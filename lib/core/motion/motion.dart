import 'package:flutter/material.dart';

/// Motion tokens. Every animated widget reads durations through
/// [Motion.duration] so "Reduce motion" disables them globally.
abstract final class AppDurations {
  static const fast = Duration(milliseconds: 150);
  static const medium = Duration(milliseconds: 280);
  static const slow = Duration(milliseconds: 450);
  static const chart = Duration(milliseconds: 650);
  static const flash = Duration(milliseconds: 750);
  static const stagger = Duration(milliseconds: 40);
}

abstract final class AppCurves {
  static const standard = Curves.easeOutCubic;
  static const emphasized = Curves.easeInOutCubicEmphasized;
  static const enter = Curves.easeOutQuart;
  static const exit = Curves.easeInCubic;
  static const bounce = Curves.elasticOut;
  static const overshoot = Curves.easeOutBack;
}

abstract final class Motion {
  /// True when the OS asks for reduced motion.
  static bool reduced(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration duration(BuildContext context, Duration d) => reduced(context) ? Duration.zero : d;
}
