import 'dart:ui' as ui;

import 'package:crypto_app/core/motion/motion.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Minimal line chart that draws itself in (path-metric reveal) and fills a
/// soft gradient below. Colour follows the trend unless [color] is given.
class Sparkline extends StatefulWidget {
  const Sparkline({
    required this.points,
    this.color,
    this.strokeWidth = 1.6,
    this.fill = true,
    this.animate = true,
    super.key,
  });

  final List<double> points;
  final Color? color;
  final double strokeWidth;
  final bool fill;
  final bool animate;

  @override
  State<Sparkline> createState() => _SparklineState();
}

class _SparklineState extends State<Sparkline> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: AppDurations.chart);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_c.isAnimating && _c.value == 0) {
      if (widget.animate && !Motion.reduced(context)) {
        _c.forward();
      } else {
        _c.value = 1;
      }
    }
  }

  @override
  void didUpdateWidget(Sparkline old) {
    super.didUpdateWidget(old);
    if (old.points.length != widget.points.length && widget.animate && !Motion.reduced(context)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.points.length < 2) return const SizedBox.shrink();
    final up = widget.points.last >= widget.points.first;
    final color = widget.color ?? (up ? context.market.up : context.market.down);
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => CustomPaint(
          size: Size.infinite,
          painter: _SparklinePainter(
            points: widget.points,
            color: color,
            strokeWidth: widget.strokeWidth,
            fill: widget.fill,
            progress: Curves.easeOutCubic.transform(_c.value),
          ),
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({
    required this.points,
    required this.color,
    required this.strokeWidth,
    required this.fill,
    required this.progress,
  });

  final List<double> points;
  final Color color;
  final double strokeWidth;
  final bool fill;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    var min = points.first;
    var max = points.first;
    for (final p in points) {
      if (p < min) min = p;
      if (p > max) max = p;
    }
    final span = (max - min).abs() < 1e-12 ? 1.0 : max - min;
    final pad = strokeWidth;
    final h = size.height - pad * 2;
    final dx = size.width / (points.length - 1);
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final x = i * dx;
      final y = pad + h - (points[i] - min) / span * h;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }

    final metric = path.computeMetrics().firstOrNull;
    if (metric == null) return;
    final visible = metric.extractPath(0, metric.length * progress);

    if (fill && progress > 0) {
      final end = metric.getTangentForOffset(metric.length * progress)?.position ?? Offset(size.width, 0);
      final area = Path.from(visible)
        ..lineTo(end.dx, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        area,
        Paint()
          ..shader = ui.Gradient.linear(Offset.zero, Offset(0, size.height), [
            color.withValues(alpha: 0.28 * progress),
            color.withValues(alpha: 0),
          ]),
      );
    }
    canvas.drawPath(
      visible,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      old.progress != progress || old.color != color || !identical(old.points, points);
}
