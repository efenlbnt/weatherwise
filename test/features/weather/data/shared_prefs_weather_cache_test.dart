import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
// The in-memory platform is the supported way to test SharedPreferencesAsync
// and ships only in the (transitive) platform interface package.
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// Same reason as above.
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:weatherwise/features/weather/data/shared_prefs_weather_cache.dart';
import 'package:weatherwise/features/weather/domain/location.dart';

import '../../../helpers/locations.dart';
import '../../../helpers/weather.dart';

void main() {
  late SharedPreferencesAsync prefs;
  late SharedPrefsWeatherCache cache;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    prefs = SharedPreferencesAsync();
    cache = SharedPrefsWeatherCache(prefs);
  });

  test('read returns null when nothing is stored', () async {
    expect(await cache.read(istanbul), isNull);
  });

  test('read returns what write stored, UTC flags included', () async {
    final bundle = weatherBundle();
    await cache.write(bundle);

    final read = await cache.read(istanbul);

    expect(read, bundle);
    expect(read!.current.time.isUtc, isTrue);
    expect(read.fetchedAt.isAtSameMomentAs(bundle.fetchedAt), isTrue);
  });

  test('a new cache instance reads what another wrote', () async {
    await cache.write(weatherBundle());

    final other = SharedPrefsWeatherCache(SharedPreferencesAsync());

    expect(await other.read(istanbul), weatherBundle());
  });

  test('locations are stored under separate keys', () async {
    final istanbulBundle = weatherBundleAt(1);
    final ankaraBundle = weatherBundleAt(2, location: ankara);
    await cache.write(istanbulBundle);
    await cache.write(ankaraBundle);

    expect(await cache.read(istanbul), istanbulBundle);
    expect(await cache.read(ankara), ankaraBundle);
    expect(await cache.read(izmir), isNull);
    expect(await prefs.getString('weather_cache_${istanbul.id}'), isNotNull);
    expect(await prefs.getString('weather_cache_${ankara.id}'), isNotNull);
  });

  test('write replaces the previous bundle of the location', () async {
    await cache.write(weatherBundleAt(1));
    await cache.write(weatherBundleAt(2));

    expect(await cache.read(istanbul), weatherBundleAt(2));
  });

  test('a record holding another location is not returned', () async {
    await cache.write(weatherBundleAt(1, location: ankara));
    final raw = await prefs.getString('weather_cache_${ankara.id}');
    await prefs.setString('weather_cache_${istanbul.id}', raw!);

    expect(await cache.read(istanbul), isNull);
  });

  group(
    'the current position (id 0) moves, so the stored place must be near',
    () {
      const nearby = Location(
        id: Location.currentLocationId,
        name: '',
        latitude: 40.25,
        longitude: 29.1,
      );
      const farAway = Location(
        id: Location.currentLocationId,
        name: '',
        latitude: 39.92,
        longitude: 32.85,
      );

      test('a bundle of a few kilometres away is returned', () async {
        final bundle = weatherBundle(location: devicePosition);
        await cache.write(bundle);

        expect(await cache.read(nearby), bundle);
      });

      test('a bundle of another city is not returned', () async {
        await cache.write(weatherBundle(location: devicePosition));

        expect(await cache.read(farAway), isNull);
      });
    },
  );

  group('read returns null for unreadable data:', () {
    const corrupt = {
      'malformed JSON': '{"location": ',
      'a JSON list instead of an object': '[1, 2]',
      'an object with missing fields': '{"fetchedAt": "2026-12-13T17:30:00Z"}',
      'wrongly typed fields': '{"location": 1, "current": 2}',
    };

    for (final MapEntry(key: description, value: raw) in corrupt.entries) {
      test(description, () async {
        await prefs.setString('weather_cache_${istanbul.id}', raw);

        expect(await cache.read(istanbul), isNull);
      });
    }
  });
}
