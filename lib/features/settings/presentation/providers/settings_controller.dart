import 'dart:convert';

import 'package:crypto_app/core/motion/haptics.dart';
import 'package:crypto_app/core/providers.dart';
import 'package:crypto_app/features/coin_detail/domain/chart_range.dart';
import 'package:crypto_app/features/settings/domain/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'settings_controller.g.dart';

@Riverpod(keepAlive: true)
class SettingsController extends _$SettingsController {
  static const _key = 'app_settings';

  @override
  AppSettings build() {
    final raw = ref.watch(appStorageProvider).settings.get(_key);
    var settings = const AppSettings();
    if (raw != null) {
      try {
        settings = AppSettings.fromJson(jsonDecode(raw) as Map<String, Object?>);
      } catch (_) {}
    }
    Haptics.enabled = settings.haptics;
    return settings;
  }

  Future<void> _save(AppSettings next) async {
    state = next;
    Haptics.enabled = next.haptics;
    await ref.read(appStorageProvider).settings.put(_key, jsonEncode(next.toJson()));
  }

  Future<void> setCurrency(String currency) => _save(state.copyWith(currency: currency));
  Future<void> setThemeMode(ThemeMode mode) => _save(state.copyWith(themeMode: mode));
  Future<void> setHaptics({required bool enabled}) => _save(state.copyWith(haptics: enabled));
  Future<void> setLiveUpdates({required bool enabled}) => _save(state.copyWith(liveUpdates: enabled));
  Future<void> setDefaultRange(ChartRange range) => _save(state.copyWith(defaultRange: range));
  Future<void> setChartStyle(ChartStyle style) => _save(state.copyWith(chartStyle: style));
}

/// Selected fiat currency code (lowercase, e.g. `usd`).
@Riverpod(keepAlive: true)
String currency(Ref ref) => ref.watch(settingsControllerProvider.select((s) => s.currency));
