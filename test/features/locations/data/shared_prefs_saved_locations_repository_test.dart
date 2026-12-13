import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
// The in-memory platform is the supported way to test SharedPreferencesAsync
// and ships only in the (transitive) platform interface package.
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// Same reason as above.
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:weatherwise/features/locations/data/shared_prefs_saved_locations_repository.dart';

import '../../../helpers/locations.dart';

/// Storage key of the repository; changing it would orphan users' saved cities.
const _key = 'saved_locations';

void main() {
  late SharedPreferencesAsync prefs;
  late SharedPrefsSavedLocationsRepository repository;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    prefs = SharedPreferencesAsync();
    repository = SharedPrefsSavedLocationsRepository(prefs);
  });

  test('load returns an empty list when nothing is stored', () async {
    expect(await repository.load(), isEmpty);
  });

  test('load returns what save stored, in the same order', () async {
    await repository.save([izmir, istanbul, ankara]);

    expect(await repository.load(), [izmir, istanbul, ankara]);
  });

  test('a new repository instance reads the stored list', () async {
    await repository.save([istanbul, ankara]);

    final other = SharedPrefsSavedLocationsRepository(SharedPreferencesAsync());

    expect(await other.load(), [istanbul, ankara]);
  });

  test('save replaces the previous list', () async {
    await repository.save([istanbul, ankara, izmir]);
    await repository.save([izmir, istanbul]);

    expect(await repository.load(), [izmir, istanbul]);
  });

  test('saving an empty list clears the stored locations', () async {
    await repository.save([istanbul]);
    await repository.save([]);

    expect(await repository.load(), isEmpty);
  });

  group('load returns an empty list for unreadable data:', () {
    const corrupt = {
      'malformed JSON': '[{"id": 1, "name"',
      'a JSON object instead of a list': '{"id": 1}',
      'a list of non-objects': '[1, 2, 3]',
      'an item with missing fields': '[{"id": 1, "name": "Nowhere"}]',
      'an item with wrongly typed fields':
          '[{"id": "1", "name": "X", "latitude": 1.0, "longitude": 2.0}]',
    };

    for (final MapEntry(key: description, value: raw) in corrupt.entries) {
      test(description, () async {
        await prefs.setString(_key, raw);

        expect(await repository.load(), isEmpty);
      });
    }
  });
}
