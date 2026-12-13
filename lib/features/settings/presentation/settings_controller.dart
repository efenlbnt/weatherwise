import 'dart:developer';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:weatherwise/features/settings/data/settings_providers.dart';
import 'package:weatherwise/features/settings/domain/app_settings.dart';

part 'settings_controller.g.dart';

/// The user's settings: the defaults until the stored ones have been read,
/// and when they cannot be read.
@Riverpod(keepAlive: true)
class Settings extends _$Settings {
  /// The read of the stored settings while it is going on; a choice made
  /// meanwhile waits for it. `null` once it is over.
  Future<void>? _loading;

  @override
  AppSettings build() {
    _loading = _load();
    return const AppSettings();
  }

  Future<void> _load() async {
    try {
      final stored = await ref.read(settingsRepositoryProvider).load();
      if (ref.mounted) state = stored;
    } on Object catch (error, stackTrace) {
      log(
        'Loading the settings failed',
        name: 'Settings',
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      _loading = null;
    }
  }

  Future<void> setTemperatureUnit(TemperatureUnit unit) =>
      _update((settings) => settings.copyWith(temperatureUnit: unit));

  Future<void> setWindSpeedUnit(WindSpeedUnit unit) =>
      _update((settings) => settings.copyWith(windSpeedUnit: unit));

  Future<void> setThemeMode(AppThemeMode mode) =>
      _update((settings) => settings.copyWith(themeMode: mode));

  /// `null` follows the device language.
  Future<void> setLanguageCode(String? code) =>
      _update((settings) => settings.copyWith(languageCode: code));

  /// Applies [change] to the settings, once the stored ones have been read,
  /// then stores the result. A failed save keeps it for this session.
  Future<void> _update(AppSettings Function(AppSettings) change) async {
    if (_loading case final loading?) {
      await loading;
      if (!ref.mounted) return;
    }
    final settings = change(state);
    state = settings;
    try {
      await ref.read(settingsRepositoryProvider).save(settings);
    } on Object catch (error, stackTrace) {
      log(
        'Saving the settings failed',
        name: 'Settings',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
