import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
// The in-memory platform is the supported way to test SharedPreferencesAsync
// and ships only in the (transitive) platform interface package.
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// Same reason as above.
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:weatherwise/features/outfit/data/shared_prefs_sensitivity_repository.dart';
import 'package:weatherwise/features/outfit/domain/thermal_sensitivity.dart';

/// Storage key of the repository; changing it would reset users' preference.
const _key = 'thermal_sensitivity';

void main() {
  late SharedPreferencesAsync prefs;
  late SharedPrefsSensitivityRepository repository;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    prefs = SharedPreferencesAsync();
    repository = SharedPrefsSensitivityRepository(prefs);
  });

  test('load returns neutral when nothing is stored', () async {
    expect(await repository.load(), ThermalSensitivity.neutral);
  });

  for (final sensitivity in ThermalSensitivity.values) {
    test('load returns ${sensitivity.name} after it was saved', () async {
      await repository.save(sensitivity);

      expect(await repository.load(), sensitivity);
    });
  }

  test('a new repository instance reads the stored value', () async {
    await repository.save(ThermalSensitivity.feelsWarm);

    final other = SharedPrefsSensitivityRepository(SharedPreferencesAsync());

    expect(await other.load(), ThermalSensitivity.feelsWarm);
  });

  test('save replaces the previous value', () async {
    await repository.save(ThermalSensitivity.feelsCold);
    await repository.save(ThermalSensitivity.feelsWarm);

    expect(await repository.load(), ThermalSensitivity.feelsWarm);
  });

  test('the value is stored as the enum name', () async {
    await repository.save(ThermalSensitivity.feelsCold);

    expect(await prefs.getString(_key), 'feelsCold');
  });

  group('load returns neutral for an unknown stored value:', () {
    const corrupt = {
      'an empty string': '',
      'a name that no longer exists': 'alwaysFreezing',
      'a differently cased name': 'FeelsCold',
    };

    for (final MapEntry(key: description, value: raw) in corrupt.entries) {
      test(description, () async {
        await prefs.setString(_key, raw);

        expect(await repository.load(), ThermalSensitivity.neutral);
      });
    }
  });
}
