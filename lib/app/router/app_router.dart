import 'dart:async';

import 'package:animations/animations.dart';
import 'package:crypto_app/app/router/routes.dart';
import 'package:crypto_app/app/shell/app_shell.dart';
import 'package:crypto_app/core/providers.dart';
import 'package:crypto_app/features/alerts/presentation/screens/alerts_screen.dart';
import 'package:crypto_app/features/coin_detail/presentation/screens/coin_detail_screen.dart';
import 'package:crypto_app/features/market/domain/coin.dart';
import 'package:crypto_app/features/market/presentation/screens/markets_screen.dart';
import 'package:crypto_app/features/overview/presentation/screens/home_screen.dart';
import 'package:crypto_app/features/portfolio/presentation/screens/portfolio_screen.dart';
import 'package:crypto_app/features/search/presentation/screens/search_screen.dart';
import 'package:crypto_app/features/settings/presentation/screens/settings_screen.dart';
import 'package:crypto_app/features/splash/presentation/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) => const NoTransitionPage(child: SplashScreen()),
      ),
      StatefulShellRoute(
        builder: (context, state, shell) => AppShell(shell: shell),
        navigatorContainerBuilder: (context, shell, children) =>
            FadeThroughBranches(currentIndex: shell.currentIndex, children: children),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: AppRoutes.home, builder: (context, state) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: AppRoutes.markets, builder: (context, state) => const MarketsScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: AppRoutes.portfolio, builder: (context, state) => const PortfolioScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: AppRoutes.alerts, builder: (context, state) => const AlertsScreen())],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.coinPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => CoinDetailScreen(
          coinId: state.pathParameters['id']!,
          initial: state.extra is Coin ? state.extra! as Coin : null,
          heroScope: state.uri.queryParameters['from'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.search,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => _sharedAxis(state, const SearchScreen(), SharedAxisTransitionType.vertical),
      ),
      GoRoute(
        path: AppRoutes.settings,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => _sharedAxis(state, const SettingsScreen(), SharedAxisTransitionType.scaled),
      ),
    ],
  );

  // Notification taps deep-link into the coin.
  final notifications = ref.read(notificationServiceProvider);
  final sub = notifications.taps.listen((id) => router.push(AppRoutes.coin(id)));
  ref.onDispose(() {
    unawaited(sub.cancel());
    router.dispose();
  });
  return router;
}

CustomTransitionPage<void> _sharedAxis(GoRouterState state, Widget child, SharedAxisTransitionType type) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 380),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (context, animation, secondary, child) => SharedAxisTransition(
        animation: animation,
        secondaryAnimation: secondary,
        transitionType: type,
        fillColor: Theme.of(context).scaffoldBackgroundColor,
        child: child,
      ),
    );
