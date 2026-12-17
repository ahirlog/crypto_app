import 'package:crypto_app/core/motion/motion.dart';
import 'package:crypto_app/core/providers.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/theme/tokens.dart';
import 'package:crypto_app/core/utils/context_ext.dart';
import 'package:crypto_app/core/utils/formatters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Slides in when offline or when data is stale (refresh failed).
class ConnectionBanner extends ConsumerWidget {
  const ConnectionBanner({this.isStale = false, this.fetchedAt, super.key});

  final bool isStale;
  final DateTime? fetchedAt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(connectivityProvider).value ?? true;
    final l10n = context.l10n;
    final show = !online || isStale;
    final message = !online ? l10n.offlineBanner : l10n.staleBanner;
    final when = fetchedAt == null ? '' : ' · ${l10n.updatedAgo(Formatters.relative(fetchedAt!))}';
    return AnimatedSize(
      duration: Motion.duration(context, AppDurations.medium),
      curve: AppCurves.standard,
      child: AnimatedSwitcher(
        duration: Motion.duration(context, AppDurations.medium),
        transitionBuilder: (child, a) => SizeTransition(
          sizeFactor: a,
          alignment: Alignment.topCenter,
          child: FadeTransition(opacity: a, child: child),
        ),
        child: !show
            ? const SizedBox(width: double.infinity, key: ValueKey('hidden'))
            : Container(
                key: const ValueKey('banner'),
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.sm),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                decoration: BoxDecoration(
                  color: context.colors.secondary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  children: [
                    Icon(
                      online ? Icons.cloud_sync_outlined : Icons.wifi_off_rounded,
                      size: 18,
                      color: context.colors.secondary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        '$message$when',
                        style: context.text.bodySmall?.copyWith(color: context.colors.onSurface),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
