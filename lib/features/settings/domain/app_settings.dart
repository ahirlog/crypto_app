import 'package:crypto_app/features/coin_detail/domain/chart_range.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_settings.freezed.dart';
part 'app_settings.g.dart';

@freezed
abstract class AppSettings with _$AppSettings {
  const factory AppSettings({
    @Default('usd') String currency,
    @Default(ThemeMode.system) ThemeMode themeMode,
    @Default(true) bool haptics,
    @Default(true) bool liveUpdates,
    @Default(ChartRange.week) ChartRange defaultRange,
    @Default(ChartStyle.line) ChartStyle chartStyle,
  }) = _AppSettings;

  factory AppSettings.fromJson(Map<String, Object?> json) => _$AppSettingsFromJson(json);
}
