import 'package:crypto_app/core/motion/haptics.dart';
import 'package:crypto_app/core/motion/motion.dart';
import 'package:flutter/material.dart';

/// Scales its child down slightly while pressed — tactile feedback for cards.
class Pressable extends StatefulWidget {
  const Pressable({
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = 0.97,
    this.haptic = false,
    this.borderRadius,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final bool haptic;
  final BorderRadius? borderRadius;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _down ? widget.scale : 1,
      duration: Motion.duration(context, AppDurations.fast),
      curve: AppCurves.standard,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: widget.borderRadius,
          onTapDown: (_) => _set(true),
          onTapUp: (_) => _set(false),
          onTapCancel: () => _set(false),
          onTap: widget.onTap == null
              ? null
              : () {
                  if (widget.haptic) Haptics.selection();
                  widget.onTap!();
                },
          onLongPress: widget.onLongPress == null
              ? null
              : () {
                  _set(false);
                  Haptics.medium();
                  widget.onLongPress!();
                },
          child: widget.child,
        ),
      ),
    );
  }
}
