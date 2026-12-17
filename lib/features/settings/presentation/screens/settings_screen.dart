import 'package:crypto_app/core/config/app_config.dart';
import 'package:crypto_app/core/motion/haptics.dart';
import 'package:crypto_app/core/providers.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/theme/tokens.dart';
import 'package:crypto_app/core/utils/context_ext.dart';
import 'package:crypto_app/core/utils/formatters.dart';
import 'package:crypto_app/core/widgets/brand_logo.dart';
import 'package:crypto_app/features/coin_detail/domain/chart_range.dart';
import 'package:crypto_app/features/market/presentation/providers/market_providers.dart';
import 'package:crypto_app/features/settings/presentation/providers/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';

final _packageInfoProvider = FutureProvider<PackageInfo>((ref) => PackageInfo.fromPlatform());
final _notificationsAllowedProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(notificationServiceProvider).isPermissionGranted(),
);

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final s = ref.watch(settingsControllerProvider);
    final ctrl = ref.read(settingsControllerProvider.notifier);
    final notificationsOn = ref.watch(_notificationsAllowedProvider).value ?? false;
    final version = ref.watch(_packageInfoProvider).value;

    final sections = <Widget>[
      _Section(
        title: l10n.settingsGeneral,
        children: [
          ListTile(
            leading: const Icon(Icons.payments_outlined),
            title: Text(l10n.settingsCurrency),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${s.currency.toUpperCase()} ${Formatters.currencySymbol(s.currency)}',
                  style: context.text.labelLarge,
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
            onTap: () async {
              final picked = await _pickCurrency(context, s.currency);
              if (picked != null) await ctrl.setCurrency(picked);
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.bolt_rounded),
            title: Text(l10n.settingsLiveUpdates),
            subtitle: Text(l10n.settingsLiveUpdatesHint),
            value: s.liveUpdates,
            onChanged: (v) => ctrl.setLiveUpdates(enabled: v),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.settingsDefaultRange, style: context.text.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    for (final r in ChartRange.values)
                      ChoiceChip(
                        label: Text(r.label),
                        selected: s.defaultRange == r,
                        showCheckmark: false,
                        onSelected: (_) => ctrl.setDefaultRange(r),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      _Section(
        title: l10n.settingsAppearance,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
            child: SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(l10n.settingsThemeSystem),
                  icon: const Icon(Icons.brightness_auto_rounded),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(l10n.settingsThemeLight),
                  icon: const Icon(Icons.light_mode_rounded),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(l10n.settingsThemeDark),
                  icon: const Icon(Icons.dark_mode_rounded),
                ),
              ],
              selected: {s.themeMode},
              onSelectionChanged: (v) {
                Haptics.selection();
                ctrl.setThemeMode(v.first);
              },
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.vibration_rounded),
            title: Text(l10n.settingsHaptics),
            value: s.haptics,
            onChanged: (v) => ctrl.setHaptics(enabled: v),
          ),
        ],
      ),
      _Section(
        title: l10n.settingsNotifications,
        children: [
          ListTile(
            leading: Icon(notificationsOn ? Icons.notifications_active_outlined : Icons.notifications_off_outlined),
            title: Text(l10n.settingsNotifications),
            subtitle: Text(notificationsOn ? l10n.settingsNotificationsOn : l10n.settingsNotificationsOff),
            onTap: notificationsOn
                ? null
                : () async {
                    await ref.read(notificationServiceProvider).requestPermission();
                    ref.invalidate(_notificationsAllowedProvider);
                  },
          ),
        ],
      ),
      _Section(
        title: l10n.settingsData,
        children: [
          ListTile(
            leading: const Icon(Icons.cleaning_services_outlined),
            title: Text(l10n.settingsClearCache),
            subtitle: Text('${NumberFormat.compact().format(ref.read(cacheStoreProvider).approximateBytes)}B'),
            onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(l10n.settingsClearCache),
                  content: Text(l10n.settingsClearCacheConfirm),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.commonCancel)),
                    FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.commonClear)),
                  ],
                ),
              );
              if (ok != true) return;
              await ref.read(cacheStoreProvider).clear();
              PaintingBinding.instance.imageCache.clear();
              ref.invalidate(marketsControllerProvider);
              if (context.mounted) context.showSnack(l10n.settingsCacheCleared, icon: Icons.check_circle_rounded);
            },
          ),
        ],
      ),
      _Section(
        title: l10n.settingsAbout,
        children: [
          ListTile(
            leading: const BrandLogo(size: 32),
            title: const Text(AppConfig.appName),
            subtitle: Text(
              '${l10n.settingsVersion} ${version == null ? '' : '${version.version} (${version.buildNumber})'}',
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
            child: Text(l10n.settingsAttribution, style: context.text.bodySmall),
          ),
        ],
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          for (final (i, w) in sections.indexed)
            w.animate().fadeIn(delay: (60 * i).ms, duration: 300.ms).slideY(begin: 0.06, end: 0),
        ],
      ),
    );
  }

  Future<String?> _pickCurrency(BuildContext context, String current) => showModalBottomSheet<String>(
    context: context,
    builder: (ctx) {
      final list = AppConfig.supportedCurrencies.toList();
      return SafeArea(
        child: RadioGroup<String>(
          groupValue: current,
          onChanged: (v) => Navigator.pop(ctx, v),
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final c in list)
                RadioListTile<String>(
                  value: c,
                  title: Text(c.toUpperCase()),
                  secondary: Text(Formatters.currencySymbol(c), style: ctx.text.titleMedium),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.sm),
          child: Text(title.toUpperCase(), style: context.text.labelSmall?.copyWith(letterSpacing: 1.1)),
        ),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(children: children),
        ),
      ],
    ),
  );
}
