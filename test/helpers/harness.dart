import 'package:crypto_app/core/providers.dart';
import 'package:crypto_app/core/storage/app_storage.dart';
import 'package:crypto_app/core/theme/app_theme.dart';
import 'package:crypto_app/features/market/domain/market_repository.dart';
import 'package:crypto_app/features/market/presentation/providers/live_price_providers.dart';
import 'package:crypto_app/features/market/presentation/providers/market_providers.dart';
import 'package:crypto_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

/// Base overrides: real Hive storage in a temp dir + fake market data.
List<Override> baseOverrides(AppStorage storage, MarketRepository repo) => [
  appStorageProvider.overrideWithValue(storage),
  marketRepositoryProvider.overrideWithValue(repo),
  usdtRateOrNullProvider.overrideWithValue(1),
];

ProviderContainer makeContainer(AppStorage storage, MarketRepository repo, {List<Override> extra = const []}) {
  final c = ProviderContainer(overrides: [...baseOverrides(storage, repo), ...extra], retry: (_, _) => null);
  return c;
}

/// Material shell with app theme + localizations.
Widget testApp(Widget child, {required List<Override> overrides}) => ProviderScope(
  overrides: overrides,
  retry: (_, _) => null,
  child: MaterialApp(
    theme: AppTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  ),
);
