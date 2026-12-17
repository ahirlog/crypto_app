import 'dart:math' as math;

import 'package:crypto_app/core/motion/motion.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/theme/app_typography.dart';
import 'package:crypto_app/core/utils/context_ext.dart';
import 'package:flutter/material.dart';

/// Semicircle gauge with an animated needle sweeping to [value] (0–100).
class FearGreedGauge extends StatelessWidget {
  const FearGreedGauge({required this.value, super.key});
  final int value;

  static const _colors = [
    Color(0xFFEA3943),
    Color(0xFFF58C33),
    Color(0xFFF5D142),
    Color(0xFF93D900),
    Color(0xFF16C784),
  ];

  String _label(BuildContext context) {
    final l10n = context.l10n;
    return switch (value) {
      < 25 => l10n.fearGreedExtremeFear,
      < 45 => l10n.fearGreedFear,
      < 56 => l10n.fearGreedNeutral,
      < 76 => l10n.fearGreedGreed,
      _ => l10n.fearGreedExtremeGreed,
    };
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0, 100).toDouble()),
      duration: Motion.duration(context, const Duration(milliseconds: 1400)),
      curve: Curves.easeOutBack,
      builder: (context, v, _) {
        final color = _colorAt(v / 100);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 120,
              height: 66,
              child: CustomPaint(painter: _GaugePainter(v / 100, context.colors.onSurface)),
            ),
            Text(v.round().toString(), style: context.text.titleLarge?.tabular.copyWith(color: color)),
            Text(_label(context), style: context.text.labelSmall),
          ],
        );
      },
    );
  }

  static Color _colorAt(double t) {
    final x = t.clamp(0.0, 1.0) * (_colors.length - 1);
    final i = x.floor().clamp(0, _colors.length - 2);
    return Color.lerp(_colors[i], _colors[i + 1], x - i)!;
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.t, this.needle);
  final double t;
  final Color needle;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 6);
    final radius = math.min(size.width / 2, size.height) - 6;
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(
      rect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..shader = const SweepGradient(
          startAngle: math.pi,
          endAngle: math.pi * 2,
          colors: FearGreedGauge._colors,
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round,
    );
    final angle = math.pi + math.pi * t.clamp(0.0, 1.0);
    final tip = center + Offset(math.cos(angle), math.sin(angle)) * (radius - 14);
    canvas.drawLine(
      center,
      tip,
      Paint()
        ..color = needle
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(center, 5, Paint()..color = needle);
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.t != t || old.needle != needle;
}
