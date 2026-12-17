import 'dart:async';

import 'package:crypto_app/app/router/routes.dart';
import 'package:crypto_app/core/motion/motion.dart';
import 'package:crypto_app/core/theme/app_palette.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/theme/tokens.dart';
import 'package:crypto_app/core/utils/context_ext.dart';
import 'package:crypto_app/core/widgets/brand_logo.dart';
import 'package:crypto_app/features/market/presentation/providers/market_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Animated brand intro that doubles as a warm-up: it waits for the first
/// markets payload (cache or network) for at most a few seconds, so Home
/// opens with data instead of skeletons.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _draw = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  late final AnimationController _orbit = AnimationController(vsync: this, duration: const Duration(seconds: 2));
  late final AnimationController _exit = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));

  static const _minDuration = Duration(milliseconds: 1500);
  static const _maxWait = Duration(seconds: 4);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    final reduced = Motion.reduced(context);
    if (reduced) {
      _draw.value = 1;
    } else {
      unawaited(_draw.forward());
      unawaited(_orbit.repeat());
    }
    final started = DateTime.now();
    try {
      await ref.read(marketsControllerProvider.future).timeout(_maxWait);
    } catch (_) {
      // Home handles errors/offline; never block the user here.
    }
    final elapsed = DateTime.now().difference(started);
    if (!reduced && elapsed < _minDuration) await Future<void>.delayed(_minDuration - elapsed);
    if (!mounted) return;
    if (!reduced) await _exit.forward();
    if (mounted) context.go(AppRoutes.home);
  }

  @override
  void dispose() {
    _draw.dispose();
    _orbit.dispose();
    _exit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _exit,
        builder: (context, child) => Opacity(
          opacity: 1 - _exit.value,
          child: Transform.scale(scale: 1 + 0.08 * Curves.easeIn.transform(_exit.value), child: child),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: 150,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: _orbit,
                      builder: (context, _) => CustomPaint(
                        size: const Size.square(150),
                        painter: _OrbitPainter(
                          rotation: _orbit.value,
                          color: context.colors.primary,
                          opacity: _draw.value,
                        ),
                      ),
                    ),
                    AnimatedBuilder(
                      animation: _draw,
                      builder: (context, _) {
                        final t = _draw.value;
                        return Transform.scale(
                          scale: 0.8 + 0.2 * Curves.easeOutBack.transform(t.clamp(0, 1)),
                          child: BrandLogo(
                            size: 92,
                            progress: Curves.easeInOutCubic.transform((t * 1.2 - 0.2).clamp(0, 1)),
                            glow: t,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                context.l10n.appName,
                style: context.text.headlineMedium,
              ).animate().fadeIn(delay: 300.ms, duration: 500.ms).slideY(begin: 0.3, end: 0, curve: AppCurves.enter),
              const SizedBox(height: AppSpacing.xs),
              Text(
                context.l10n.splashTagline,
                style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
              ).animate().fadeIn(delay: 500.ms, duration: 500.ms).slideY(begin: 0.4, end: 0, curve: AppCurves.enter),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  _OrbitPainter({required this.rotation, required this.color, required this.opacity});
  final double rotation;
  final Color color;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 4;
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = color.withValues(alpha: 0.12 * opacity),
    );
    final sweep = SweepGradient(
      colors: [
        color.withValues(alpha: 0),
        AppPalette.cyan.withValues(alpha: 0.9 * opacity),
      ],
      transform: GradientRotation(rotation * 6.283185307),
    );
    canvas.drawArc(
      rect,
      rotation * 6.283185307,
      2.2,
      false,
      Paint()
        ..shader = sweep.createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(_OrbitPainter old) => old.rotation != rotation || old.opacity != opacity || old.color != color;
}
