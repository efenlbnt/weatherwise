import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
// The in-memory platform is the supported way to test SharedPreferencesAsync
// and ships only in the (transitive) platform interface package.
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// Same reason as above.
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:weatherwise/core/error/app_failure.dart';
import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/weather/data/open_meteo_weather_repository.dart';
import 'package:weatherwise/features/weather/data/shared_prefs_weather_cache.dart';
import 'package:weatherwise/features/weather/data/weather_api.dart';
import 'package:weatherwise/features/weather/domain/location.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';

import '../../../fixtures/fixture.dart';
import '../../../helpers/fakes.dart';
import '../../../helpers/locations.dart';
import '../../../helpers/weather.dart';

class _MockDio extends Mock implements Dio;

const _istanbul = Location(
  id: 745044,
  name: 'Istanbul',
  latitude: 41.01384,
  longitude: 28.94966,
);

final _now = DateTime.utc(2026, 12, 13, 17, 30);

/// Stores nothing: every write fails, as a full or blocked storage would.
base class _WriteFailingPlatform extends InMemorySharedPreferencesAsync {
  new() : super.empty();

  @override
  Future<bool> setString(
    String key,
    String value,
    SharedPreferencesOptions options,
  ) async => throw StateError('storage is full');
}

DioException _dioException(DioExceptionType type, {Object? error}) =>
    DioException(requestOptions: RequestOptions(), type: type, error: error);

Matcher _isFailure<T extends AppFailure>() =>
    isA<Failure<Object?>>().having((f) => f.failure, 'failure', isA<T>());

void main() {
  late _MockDio dio;
  late OpenMeteoWeatherRepository repository;

  // The real WeatherApi sits between the repository and the mocked Dio, so
  // nothing here touches the network.
  When<Future<Response<Map<String, dynamic>>>> whenGet() => when(
    () => dio.get<Map<String, dynamic>>(
      any(),
      queryParameters: any(named: 'queryParameters'),
    ),
  );

  void stubBody(Map<String, dynamic>? body) {
    whenGet().thenAnswer(
      (_) async => Response(
        data: body,
        statusCode: 200,
        requestOptions: RequestOptions(),
      ),
    );
  }

  setUp(() {
    dio = _MockDio();
    repository = OpenMeteoWeatherRepository(
      WeatherApi(dio),
      FakeWeatherCache(),
      now: () => _now,
    );
  });

  group('getWeather', () {
    test('returns the mapped bundle stamped with the injected now', () async {
      stubBody(fixture('forecast_istanbul.json'));

      final result = await repository.getWeather(_istanbul);

      final bundle = (result as Success<WeatherBundle>).value;
      expect(bundle.fetchedAt, _now);
      expect(bundle.location, _istanbul);
      expect(bundle.current.temperature, 3.5);
      expect(bundle.hourly, hasLength(48));
      expect(bundle.daily, hasLength(7));
    });

    test('stamps fetchedAt as a UTC instant even when now is local', () async {
      // A local DateTime would be stored without an offset, so the age would
      // shift as soon as the device time zone (or DST) changes.
      final localNow = DateTime(2026, 12, 13, 20, 30);
      repository = OpenMeteoWeatherRepository(
        WeatherApi(dio),
        FakeWeatherCache(),
        now: () => localNow,
      );
      stubBody(fixture('forecast_istanbul.json'));

      final result = await repository.getWeather(_istanbul);

      final bundle = (result as Success<WeatherBundle>).value;
      expect(localNow.isUtc, isFalse);
      expect(bundle.fetchedAt.isUtc, isTrue);
      expect(bundle.fetchedAt.isAtSameMomentAs(localNow), isTrue);
    });

    test('requests the coordinates of the location', () async {
      stubBody(fixture('forecast_istanbul.json'));

      await repository.getWeather(_istanbul);

      final query =
          verify(
                () => dio.get<Map<String, dynamic>>(
                  any(),
                  queryParameters: captureAny(named: 'queryParameters'),
                ),
              ).captured.single
              as Map<String, dynamic>;
      expect(query['latitude'], _istanbul.latitude);
      expect(query['longitude'], _istanbul.longitude);
    });

    for (final type in [
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
      DioExceptionType.connectionError,
    ]) {
      test('maps DioException ${type.name} to NetworkFailure', () async {
        whenGet().thenThrow(_dioException(type));

        expect(
          await repository.getWeather(_istanbul),
          _isFailure<NetworkFailure>(),
        );
      });
    }

    test('maps DioException badResponse to ServerFailure', () async {
      whenGet().thenThrow(_dioException(DioExceptionType.badResponse));

      expect(
        await repository.getWeather(_istanbul),
        _isFailure<ServerFailure>(),
      );
    });

    for (final type in [
      DioExceptionType.badCertificate,
      DioExceptionType.cancel,
      DioExceptionType.unknown,
    ]) {
      test('maps DioException ${type.name} to UnknownFailure', () async {
        whenGet().thenThrow(_dioException(type));

        expect(
          await repository.getWeather(_istanbul),
          _isFailure<UnknownFailure>(),
        );
      });
    }

    test('maps a body Dio could not decode to ParsingFailure', () async {
      whenGet().thenThrow(
        _dioException(
          DioExceptionType.unknown,
          error: const FormatException('Unexpected character'),
        ),
      );

      expect(
        await repository.getWeather(_istanbul),
        _isFailure<ParsingFailure>(),
      );
    });

    test('maps an empty body to ParsingFailure', () async {
      stubBody(null);

      expect(
        await repository.getWeather(_istanbul),
        _isFailure<ParsingFailure>(),
      );
    });

    test('maps a body without required sections to ParsingFailure', () async {
      stubBody(fixture('forecast_istanbul.json')..remove('hourly'));

      expect(
        await repository.getWeather(_istanbul),
        _isFailure<ParsingFailure>(),
      );
    });

    test('maps inconsistent array lengths to ParsingFailure', () async {
      final json = fixture('forecast_istanbul.json');
      ((json['hourly'] as Map<String, dynamic>)['temperature_2m']
              as List<dynamic>)
          .removeLast();
      stubBody(json);

      expect(
        await repository.getWeather(_istanbul),
        _isFailure<ParsingFailure>(),
      );
    });

    test('maps a value of the wrong type to ParsingFailure', () async {
      final json = fixture('forecast_istanbul.json');
      (json['current'] as Map<String, dynamic>)['temperature_2m'] = 'warm';
      stubBody(json);

      expect(
        await repository.getWeather(_istanbul),
        _isFailure<ParsingFailure>(),
      );
    });

    test('maps an unexpected error to UnknownFailure', () async {
      whenGet().thenThrow(StateError('boom'));

      expect(
        await repository.getWeather(_istanbul),
        _isFailure<UnknownFailure>(),
      );
    });
  });

  group('cache (FakeWeatherCache)', () {
    late FakeWeatherCache cache;

    setUp(() {
      cache = FakeWeatherCache();
      repository = OpenMeteoWeatherRepository(
        WeatherApi(dio),
        cache,
        now: () => _now,
      );
    });

    test('a successful fetch is written to the cache', () async {
      stubBody(fixture('forecast_istanbul.json'));

      final result = await repository.getWeather(_istanbul);

      final bundle = (result as Success<WeatherBundle>).value;
      expect(cache.stored, {_istanbul.id: bundle});
      expect(await repository.getCachedWeather(_istanbul), bundle);
    });

    test('nothing is cached before the first fetch', () async {
      expect(await repository.getCachedWeather(_istanbul), isNull);
    });

    test('a network failure after a success keeps the stored bundle', () async {
      stubBody(fixture('forecast_istanbul.json'));
      final stored = ((await repository.getWeather(
        _istanbul,
      )) as Success<WeatherBundle>).value;
      whenGet().thenThrow(_dioException(DioExceptionType.connectionError));

      final result = await repository.getWeather(_istanbul);

      expect(result, _isFailure<NetworkFailure>());
      expect(await repository.getCachedWeather(_istanbul), stored);
      expect(cache.stored, {_istanbul.id: stored});
    });

    for (final (name, failing) in <(String, void Function())>[
      (
        'a server error',
        () => whenGet().thenThrow(_dioException(DioExceptionType.badResponse)),
      ),
      ('an empty body', () => stubBody(null)),
      ('an unexpected error', () => whenGet().thenThrow(StateError('boom'))),
    ]) {
      test('$name does not touch the stored bundle', () async {
        final stored = weatherBundleAt(1);
        cache.stored[_istanbul.id] = stored;
        failing();

        final result = await repository.getWeather(_istanbul);

        expect(result, isA<Failure<WeatherBundle>>());
        expect(cache.stored, {_istanbul.id: stored});
      });
    }

    test('a network failure with nothing stored is a Failure and the cache '
        'stays empty', () async {
      whenGet().thenThrow(_dioException(DioExceptionType.connectionTimeout));

      final result = await repository.getWeather(_istanbul);

      expect(result, _isFailure<NetworkFailure>());
      expect(await repository.getCachedWeather(_istanbul), isNull);
      expect(cache.stored, isEmpty);
    });

    test('each location has its own cached bundle', () async {
      stubBody(fixture('forecast_istanbul.json'));
      final istanbulBundle = ((await repository.getWeather(
        istanbul,
      )) as Success<WeatherBundle>).value;
      final ankaraBundle = ((await repository.getWeather(
        ankara,
      )) as Success<WeatherBundle>).value;

      expect(await repository.getCachedWeather(istanbul), istanbulBundle);
      expect(await repository.getCachedWeather(ankara), ankaraBundle);
      expect(istanbulBundle.location, istanbul);
      expect(ankaraBundle.location, ankara);
      expect(await repository.getCachedWeather(izmir), isNull);
    });
  });

  // The stored forecast only counts for the day it describes: the position's
  // "now" is current.time plus the time elapsed since fetchedAt.
  group('cache age (getCachedWeather)', () {
    late FakeWeatherCache cache;
    late DateTime now;

    /// current.time is 20:30 (wall clock of the place), fetched at 17:30Z.
    WeatherBundle stored({DateTime? currentTime}) {
      final bundle = weatherBundle();
      return currentTime == null
          ? bundle
          : bundle.copyWith(
              current: bundle.current.copyWith(time: currentTime),
            );
    }

    setUp(() {
      cache = FakeWeatherCache();
      now = _now;
      repository = OpenMeteoWeatherRepository(
        WeatherApi(dio),
        cache,
        now: () => now,
      );
    });

    test('is returned later on the same day', () async {
      final bundle = stored();
      cache.stored[_istanbul.id] = bundle;
      now = _now.add(const Duration(hours: 3));

      expect(await repository.getCachedWeather(_istanbul), bundle);
    });

    test('is dropped once the place has passed midnight', () async {
      cache.stored[_istanbul.id] = stored(
        currentTime: DateTime.utc(2026, 12, 13, 23, 30),
      );
      now = _now.add(const Duration(minutes: 45));

      expect(await repository.getCachedWeather(_istanbul), isNull);
    });

    test('is returned just before midnight', () async {
      final bundle = stored(currentTime: DateTime.utc(2026, 12, 13, 23, 30));
      cache.stored[_istanbul.id] = bundle;
      now = _now.add(const Duration(minutes: 29));

      expect(await repository.getCachedWeather(_istanbul), bundle);
    });

    test('is dropped three days later', () async {
      cache.stored[_istanbul.id] = stored();
      now = _now.add(const Duration(days: 3));

      expect(await repository.getCachedWeather(_istanbul), isNull);
    });

    test('is dropped when the clock was set back', () async {
      cache.stored[_istanbul.id] = stored();
      now = _now.subtract(const Duration(minutes: 1));

      expect(await repository.getCachedWeather(_istanbul), isNull);
    });
  });

  group('cache (SharedPrefsWeatherCache)', () {
    late SharedPreferencesAsync prefs;

    OpenMeteoWeatherRepository newRepository() => OpenMeteoWeatherRepository(
      WeatherApi(dio),
      SharedPrefsWeatherCache(SharedPreferencesAsync()),
      now: () => _now,
    );

    setUp(() {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      prefs = SharedPreferencesAsync();
      repository = newRepository();
    });

    test(
      'a fetched bundle is read back equal, wall-clock fields UTC',
      () async {
        stubBody(fixture('forecast_istanbul.json'));
        final fetched = ((await repository.getWeather(
          _istanbul,
        )) as Success<WeatherBundle>).value;

        final cached = await repository.getCachedWeather(_istanbul);

        expect(cached, fetched);
        expect(cached!.fetchedAt, _now);
        expect(cached.current.time.isUtc, isTrue);
        expect(cached.hourly.every((hour) => hour.time.isUtc), isTrue);
        expect(cached.daily.every((day) => day.date.isUtc), isTrue);
      },
    );

    test(
      'a local now is read back from the cache as the same UTC instant',
      () async {
        final localNow = DateTime(2026, 12, 13, 20, 30);
        repository = OpenMeteoWeatherRepository(
          WeatherApi(dio),
          SharedPrefsWeatherCache(SharedPreferencesAsync()),
          now: () => localNow,
        );
        stubBody(fixture('forecast_istanbul.json'));
        await repository.getWeather(_istanbul);

        final cached = await repository.getCachedWeather(_istanbul);

        expect(cached!.fetchedAt.isUtc, isTrue);
        expect(cached.fetchedAt.isAtSameMomentAs(localNow), isTrue);
      },
    );

    test('after a restart a new repository reads the previous data, also '
        'while offline', () async {
      stubBody(fixture('forecast_istanbul.json'));
      final fetched = ((await repository.getWeather(
        _istanbul,
      )) as Success<WeatherBundle>).value;

      final reopened = newRepository();
      whenGet().thenThrow(_dioException(DioExceptionType.connectionError));

      expect(await reopened.getCachedWeather(_istanbul), fetched);
      expect(
        await reopened.getWeather(_istanbul),
        _isFailure<NetworkFailure>(),
      );
      expect(await reopened.getCachedWeather(_istanbul), fetched);
    });

    test('a corrupt record reads as nothing cached', () async {
      await prefs.setString('weather_cache_${_istanbul.id}', '{"location": ');

      expect(await repository.getCachedWeather(_istanbul), isNull);
    });

    test('a corrupt record is replaced by the next successful fetch', () async {
      await prefs.setString('weather_cache_${_istanbul.id}', 'not json');
      stubBody(fixture('forecast_istanbul.json'));

      final fetched = ((await repository.getWeather(
        _istanbul,
      )) as Success<WeatherBundle>).value;

      expect(await repository.getCachedWeather(_istanbul), fetched);
    });

    test('a failing cache write still returns the fetched bundle', () async {
      SharedPreferencesAsyncPlatform.instance = _WriteFailingPlatform();
      repository = newRepository();
      stubBody(fixture('forecast_istanbul.json'));

      final result = await repository.getWeather(_istanbul);

      expect(result, isA<Success<WeatherBundle>>());
      expect(await repository.getCachedWeather(_istanbul), isNull);
    });
  });

  group('searchLocations', () {
    test('returns the mapped locations', () async {
      stubBody(fixture('geocoding_istanbul.json'));

      final result = await repository.searchLocations('Istanbul');

      final locations = (result as Success<List<Location>>).value;
      expect(locations, hasLength(5));
      expect(locations.first.id, 745044);
      expect(locations.first.name, 'Istanbul');
    });

    test('returns an empty list when nothing matches', () async {
      stubBody(fixture('geocoding_empty.json'));

      final result = await repository.searchLocations('zzqxjwvk');

      expect((result as Success<List<Location>>).value, isEmpty);
    });

    test('sends the trimmed query and the language', () async {
      stubBody(fixture('geocoding_istanbul.json'));

      await repository.searchLocations('  Istanbul ', language: 'tr');

      final query =
          verify(
                () => dio.get<Map<String, dynamic>>(
                  any(),
                  queryParameters: captureAny(named: 'queryParameters'),
                ),
              ).captured.single
              as Map<String, dynamic>;
      expect(query['name'], 'Istanbul');
      expect(query['language'], 'tr');
    });

    for (final query in ['', '   ', '\t\n']) {
      test('returns an empty list without a request for "$query"', () async {
        final result = await repository.searchLocations(query);

        expect((result as Success<List<Location>>).value, isEmpty);
        verifyNever(
          () => dio.get<Map<String, dynamic>>(
            any(),
            queryParameters: any(named: 'queryParameters'),
          ),
        );
      });
    }

    test('maps DioException connectionError to NetworkFailure', () async {
      whenGet().thenThrow(_dioException(DioExceptionType.connectionError));

      expect(
        await repository.searchLocations('Istanbul'),
        _isFailure<NetworkFailure>(),
      );
    });

    test('maps DioException badResponse to ServerFailure', () async {
      whenGet().thenThrow(_dioException(DioExceptionType.badResponse));

      expect(
        await repository.searchLocations('Istanbul'),
        _isFailure<ServerFailure>(),
      );
    });

    test('maps a result without an id to ParsingFailure', () async {
      final json = fixture('geocoding_istanbul.json');
      ((json['results'] as List<dynamic>).first as Map<String, dynamic>).remove(
        'id',
      );
      stubBody(json);

      expect(
        await repository.searchLocations('Istanbul'),
        _isFailure<ParsingFailure>(),
      );
    });

    test('maps an unexpected error to UnknownFailure', () async {
      whenGet().thenThrow(StateError('boom'));

      expect(
        await repository.searchLocations('Istanbul'),
        _isFailure<UnknownFailure>(),
      );
    });
  });
}
