import 'dart:math' as math;

import 'package:crypto_app/core/motion/haptics.dart';
import 'package:crypto_app/core/motion/motion.dart';
import 'package:crypto_app/core/theme/app_palette.dart';
import 'package:flutter/material.dart';

/// Star toggle with a springy pop and a radial particle burst on add.
class FavoriteButton extends StatefulWidget {
  const FavoriteButton({required this.isFavorite, required this.onToggle, this.size = 24, this.tooltip, super.key});

  final bool isFavorite;
  final VoidCallback onToggle;
  final double size;
  final String? tooltip;

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> with SingleTickerProviderStateMixin {
  // 1 → 0.7 → 1.25 → 1 pop.
  static final _pop = TweenSequence<double>([
    TweenSequenceItem(tween: Tween<double>(begin: 1, end: 0.7).chain(CurveTween(curve: Curves.easeIn)), weight: 20),
    TweenSequenceItem(tween: Tween<double>(begin: 0.7, end: 1.25).chain(CurveTween(curve: Curves.easeOut)), weight: 35),
    TweenSequenceItem(
      tween: Tween<double>(begin: 1.25, end: 1).chain(CurveTween(curve: Curves.elasticOut)),
      weight: 45,
    ),
  ]);

  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));

  @override
  void didUpdateWidget(FavoriteButton old) {
    super.didUpdateWidget(old);
    if (!old.isFavorite && widget.isFavorite && !Motion.reduced(context)) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.isFavorite ? AppPalette.accent : Theme.of(context).colorScheme.onSurfaceVariant;
    return IconButton(
      tooltip: widget.tooltip,
      onPressed: () {
        Haptics.light();
        widget.onToggle();
      },
      icon: AnimatedBuilder(
        animation: _c,
        builder: (context, child) {
          final t = _c.value;
          final scale = _pop.transform(t);
          return CustomPaint(
            painter: _BurstPainter(progress: t, color: AppPalette.accent),
            child: Transform.scale(scale: scale, child: child),
          );
        },
        child: Icon(
          widget.isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
          color: color,
          size: widget.size,
        ),
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter({required this.progress, required this.color});
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final center = size.center(Offset.zero);
    final t = Curves.easeOutCubic.transform(progress);
    final radius = size.width * (0.4 + 0.6 * t);
    final paint = Paint()..color = color.withValues(alpha: (1 - progress).clamp(0, 1));
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      final p = center + Offset(math.cos(a), math.sin(a)) * radius;
      canvas.drawCircle(p, 2.2 * (1 - t) + 0.6, paint);
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.progress != progress;
}
