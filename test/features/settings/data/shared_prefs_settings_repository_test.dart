import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
// The in-memory platform is the supported way to test SharedPreferencesAsync
// and ships only in the (transitive) platform interface package.
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// Same reason as above.
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:weatherwise/features/settings/data/shared_prefs_settings_repository.dart';
import 'package:weatherwise/features/settings/domain/app_settings.dart';

/// Storage key of the repository; changing it would reset users' settings.
const _key = 'app_settings';

void main() {
  late SharedPreferencesAsync prefs;
  late SharedPrefsSettingsRepository repository;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    prefs = SharedPreferencesAsync();
    repository = SharedPrefsSettingsRepository(prefs);
  });

  const chosen = AppSettings(
    temperatureUnit: TemperatureUnit.fahrenheit,
    windSpeedUnit: WindSpeedUnit.mph,
    themeMode: AppThemeMode.dark,
    languageCode: 'tr',
  );

  test('load returns the defaults when nothing is stored', () async {
    expect(await repository.load(), const AppSettings());
  });

  test('the defaults are metric, system theme, device language', () async {
    final settings = await repository.load();

    expect(settings.temperatureUnit, TemperatureUnit.celsius);
    expect(settings.windSpeedUnit, WindSpeedUnit.kmh);
    expect(settings.themeMode, AppThemeMode.system);
    expect(settings.languageCode, isNull);
  });

  test('load returns what was saved, every field', () async {
    await repository.save(chosen);

    expect(await repository.load(), chosen);
  });

  test('a null language code survives a round trip', () async {
    await repository.save(chosen.copyWith(languageCode: null));

    expect((await repository.load()).languageCode, isNull);
  });

  for (final code in supportedLanguageCodes) {
    test('the language code $code survives a round trip', () async {
      await repository.save(AppSettings(languageCode: code));

      expect((await repository.load()).languageCode, code);
    });
  }

  for (final mode in AppThemeMode.values) {
    test('the theme mode ${mode.name} survives a round trip', () async {
      await repository.save(AppSettings(themeMode: mode));

      expect((await repository.load()).themeMode, mode);
    });
  }

  test('a new repository instance reads the stored settings', () async {
    await repository.save(chosen);

    final other = SharedPrefsSettingsRepository(SharedPreferencesAsync());

    expect(await other.load(), chosen);
  });

  test('save replaces the previous settings', () async {
    await repository.save(chosen);
    const next = AppSettings(windSpeedUnit: WindSpeedUnit.mph);
    await repository.save(next);

    expect(await repository.load(), next);
  });

  test('the settings are stored as JSON under app_settings', () async {
    await repository.save(chosen);

    final raw = await prefs.getString(_key);

    expect(jsonDecode(raw!), {
      'temperatureUnit': 'fahrenheit',
      'windSpeedUnit': 'mph',
      'themeMode': 'dark',
      'languageCode': 'tr',
    });
  });

  group('load returns the defaults for settings that cannot be read:', () {
    const corrupt = {
      'an empty string': '',
      'text that is not JSON': 'not json',
      'truncated JSON': '{"temperatureUnit": "fahrenhe',
      'a JSON list': '["fahrenheit", "mph"]',
      'a JSON string': '"fahrenheit"',
      'a JSON number': '42',
      'JSON null': 'null',
    };

    for (final MapEntry(:key, :value) in corrupt.entries) {
      test(key, () async {
        await prefs.setString(_key, value);

        expect(await repository.load(), const AppSettings());
      });
    }
  });

  group('one bad field falls back alone:', () {
    /// Stores [changes] on top of the valid [chosen] JSON.
    Future<AppSettings> loadWith(Map<String, Object?> changes) async {
      await prefs.setString(
        _key,
        jsonEncode({
          'temperatureUnit': 'fahrenheit',
          'windSpeedUnit': 'mph',
          'themeMode': 'dark',
          'languageCode': 'tr',
          ...changes,
        }),
      );
      return await repository.load();
    }

    test('an unknown temperature unit', () async {
      expect(
        await loadWith({'temperatureUnit': 'kelvin'}),
        chosen.copyWith(temperatureUnit: TemperatureUnit.celsius),
      );
    });

    test('an unknown wind speed unit', () async {
      expect(
        await loadWith({'windSpeedUnit': 'knots'}),
        chosen.copyWith(windSpeedUnit: WindSpeedUnit.kmh),
      );
    });

    test('an unknown theme mode', () async {
      expect(
        await loadWith({'themeMode': 'sepia'}),
        chosen.copyWith(themeMode: AppThemeMode.system),
      );
    });

    test('an unsupported language code', () async {
      expect(
        await loadWith({'languageCode': 'de'}),
        chosen.copyWith(languageCode: null),
      );
    });

    test('a language code of the wrong type', () async {
      expect(
        await loadWith({'languageCode': 1}),
        chosen.copyWith(languageCode: null),
      );
    });

    test('a unit of the wrong type', () async {
      expect(
        await loadWith({'temperatureUnit': 1, 'windSpeedUnit': true}),
        chosen.copyWith(
          temperatureUnit: TemperatureUnit.celsius,
          windSpeedUnit: WindSpeedUnit.kmh,
        ),
      );
    });

    test('a null theme mode', () async {
      expect(
        await loadWith({'themeMode': null}),
        chosen.copyWith(themeMode: AppThemeMode.system),
      );
    });

    test('missing fields', () async {
      await prefs.setString(_key, jsonEncode({'themeMode': 'light'}));

      expect(
        await repository.load(),
        const AppSettings(themeMode: AppThemeMode.light),
      );
    });

    test('extra fields are ignored', () async {
      expect(await loadWith({'fontSize': 12}), chosen);
    });
  });
}
