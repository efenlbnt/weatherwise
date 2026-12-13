import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:weatherwise/features/settings/domain/app_settings.dart';
import 'package:weatherwise/features/settings/domain/settings_repository.dart';

class SharedPrefsSettingsRepository implements SettingsRepository {
  new(this._prefs);

  final SharedPreferencesAsync _prefs;

  static const _key = 'app_settings';

  @override
  Future<AppSettings> load() async {
    final raw = await _prefs.getString(_key);
    if (raw == null) return const AppSettings();
    final Object? json;
    try {
      json = jsonDecode(raw);
    } on FormatException {
      return const AppSettings();
    }
    if (json is! Map<String, dynamic>) return const AppSettings();

    final language = json['languageCode'];
    return AppSettings(
      temperatureUnit:
          TemperatureUnit.values.asNameMap()[json['temperatureUnit']] ??
          TemperatureUnit.celsius,
      windSpeedUnit:
          WindSpeedUnit.values.asNameMap()[json['windSpeedUnit']] ??
          WindSpeedUnit.kmh,
      themeMode:
          AppThemeMode.values.asNameMap()[json['themeMode']] ??
          AppThemeMode.system,
      languageCode: supportedLanguageCodes.contains(language)
          ? language as String
          : null,
    );
  }

  @override
  Future<void> save(AppSettings settings) => _prefs.setString(
    _key,
    jsonEncode({
      'temperatureUnit': settings.temperatureUnit.name,
      'windSpeedUnit': settings.windSpeedUnit.name,
      'themeMode': settings.themeMode.name,
      'languageCode': settings.languageCode,
    }),
  );
}
