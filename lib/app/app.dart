import 'package:crypto_app/app/router/app_router.dart';
import 'package:crypto_app/app/router/routes.dart';
import 'package:crypto_app/core/providers.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/core/utils/formatters.dart';
import 'package:crypto_app/features/alerts/presentation/providers/alerts_providers.dart';
import 'package:crypto_app/features/market/presentation/providers/live_price_providers.dart';
import 'package:crypto_app/features/settings/presentation/providers/settings_controller.dart';
import 'package:crypto_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final rootMessengerKey = GlobalKey<ScaffoldMessengerState>();

class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Save battery & data: drop the socket in background, resume on return.
    _lifecycle = AppLifecycleListener(
      onHide: () => ref.read(binanceSocketProvider).pause(),
      onShow: () => ref.read(binanceSocketProvider).resume(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final launchCoin = ref.read(notificationServiceProvider).takeLaunchPayload();
      if (launchCoin != null) ref.read(routerProvider).push(AppRoutes.coin(launchCoin));
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(settingsControllerProvider.select((s) => s.themeMode));

    // Long-lived background services.
    ref
      ..watch(liveSubscriptionsProvider)
      ..listen(alertEngineProvider, (_, event) {
        if (event == null) return;
        final rate = ref.read(usdtRateOrNullProvider);
        final currency = rate == null ? 'usd' : ref.read(currencyProvider);
        final ctx = rootMessengerKey.currentContext;
        if (ctx == null) return;
        final l10n = AppLocalizations.of(ctx);
        rootMessengerKey.currentState?.showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.notifications_active_rounded, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.alertFired(
                      event.alert.symbol.toUpperCase(),
                      Formatters.price(event.priceUsd * (rate ?? 1), currency),
                    ),
                  ),
                ),
              ],
            ),
            action: SnackBarAction(
              label: l10n.actionViewDetails,
              onPressed: () => router.push(AppRoutes.coin(event.alert.coinId)),
            ),
          ),
        );
      });

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      scaffoldMessengerKey: rootMessengerKey,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      themeAnimationDuration: const Duration(milliseconds: 450),
      themeAnimationCurve: Curves.easeInOutCubic,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
