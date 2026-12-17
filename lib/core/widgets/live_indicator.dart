import 'package:crypto_app/core/motion/motion.dart';
import 'package:crypto_app/core/providers.dart';
import 'package:crypto_app/core/realtime/binance_ticker_socket.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/utils/context_ext.dart';
import 'package:crypto_app/features/settings/presentation/providers/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Pulsing status pill: green "Live" when streaming, amber when delayed.
class LiveIndicator extends ConsumerWidget {
  const LiveIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(settingsControllerProvider.select((s) => s.liveUpdates));
    final status = ref.watch(socketStatusProvider).value ?? SocketStatus.idle;
    final l10n = context.l10n;
    final (label, color) = !enabled
        ? (l10n.liveStatusOff, context.market.neutral)
        : switch (status) {
            SocketStatus.live => (l10n.liveStatusLive, context.market.up),
            SocketStatus.connecting || SocketStatus.idle => (l10n.liveStatusConnecting, context.market.neutral),
            SocketStatus.degraded => (l10n.liveStatusDelayed, context.colors.secondary),
            SocketStatus.paused => (l10n.liveStatusPaused, context.market.neutral),
          };
    final pulsing = enabled && status == SocketStatus.live && !Motion.reduced(context);
    Widget dot = Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
    if (pulsing) {
      dot = Stack(
        alignment: Alignment.center,
        children: [
          Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              )
              .animate(onPlay: (c) => c.repeat())
              .scaleXY(begin: 1, end: 2.6, duration: 1400.ms, curve: Curves.easeOut)
              .fadeOut(duration: 1400.ms),
          dot,
        ],
      );
    }
    return Semantics(
      label: label,
      child: AnimatedContainer(
        duration: AppDurations.medium,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(99)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(dimension: 12, child: Center(child: dot)),
            const SizedBox(width: 6),
            AnimatedSwitcher(
              duration: AppDurations.medium,
              child: Text(
                label,
                key: ValueKey(label),
                style: context.text.labelMedium?.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
