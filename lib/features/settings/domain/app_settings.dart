import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_settings.freezed.dart';

enum TemperatureUnit { celsius, fahrenheit }

enum WindSpeedUnit { kmh, mph }

enum AppThemeMode { system, light, dark }

/// Language codes the app is translated into.
const supportedLanguageCodes = ['en', 'tr'];

/// What the user chose in the settings. Weather values stay in °C and km/h
/// everywhere; the units only apply when they are shown.
@freezed
abstract class AppSettings with _$AppSettings {
  const factory({
    @Default(TemperatureUnit.celsius) TemperatureUnit temperatureUnit,
    @Default(WindSpeedUnit.kmh) WindSpeedUnit windSpeedUnit,
    @Default(AppThemeMode.system) AppThemeMode themeMode,

    /// One of [supportedLanguageCodes]; null follows the device language.
    String? languageCode,
  }) = _AppSettings;
}
