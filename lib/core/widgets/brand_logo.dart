import 'dart:math' as math;

import 'package:crypto_app/core/theme/app_palette.dart';
import 'package:flutter/material.dart';

/// The app mark: gradient squircle with a rising pulse line. Shared by the
/// animated splash, in-app branding and the generated launcher icon.
class BrandLogoPainter extends CustomPainter {
  const BrandLogoPainter({
    this.progress = 1,
    this.background = true,
    this.glow = 0,
    this.cornerRadius = 0.28,
    this.lineColor,
  });

  /// 0..1 reveal of the pulse line.
  final double progress;
  final bool background;

  /// 0..1 halo intensity (splash only).
  final double glow;

  /// Corner radius as a fraction of size (0 = full-bleed square for icons).
  final double cornerRadius;
  final Color? lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final rect = Offset.zero & Size.square(s);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(s * cornerRadius));

    if (glow > 0) {
      canvas.drawRRect(
        rrect.inflate(s * 0.06 * glow),
        Paint()
          ..color = AppPalette.brand.withValues(alpha: 0.35 * glow)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.12),
      );
    }
    if (background) {
      canvas.drawRRect(rrect, Paint()..shader = AppPalette.brandGradient.createShader(rect));
      // Soft top highlight for depth.
      canvas.drawRRect(
        rrect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white.withValues(alpha: 0.18), Colors.white.withValues(alpha: 0)],
            stops: const [0, 0.55],
          ).createShader(rect),
      );
    }

    // Pulse line: calm → spike → rising trend.
    final pts = <Offset>[
      const Offset(0.18, 0.62),
      const Offset(0.34, 0.62),
      const Offset(0.42, 0.44),
      const Offset(0.50, 0.74),
      const Offset(0.60, 0.50),
      const Offset(0.70, 0.56),
      const Offset(0.82, 0.30),
    ].map((p) => Offset(p.dx * s, p.dy * s)).toList();
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final p in pts.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    final metric = path.computeMetrics().first;
    final t = progress.clamp(0.0, 1.0);
    final visible = metric.extractPath(0, metric.length * t);
    final color = lineColor ?? (background ? Colors.white : AppPalette.brand);
    canvas.drawPath(
      visible,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.075
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    if (t > 0.02) {
      final head = metric.getTangentForOffset(metric.length * t)!.position;
      final r = s * 0.065 * (t >= 1 ? 1 : math.min(1, t * 2));
      canvas.drawCircle(head, r * 1.9, Paint()..color = color.withValues(alpha: 0.25));
      canvas.drawCircle(head, r, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(BrandLogoPainter old) =>
      old.progress != progress ||
      old.background != background ||
      old.glow != glow ||
      old.cornerRadius != cornerRadius ||
      old.lineColor != lineColor;
}

class BrandLogo extends StatelessWidget {
  const BrandLogo({this.size = 40, this.progress = 1, this.glow = 0, super.key});
  final double size;
  final double progress;
  final double glow;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(
      painter: BrandLogoPainter(progress: progress, glow: glow),
    ),
  );
}
