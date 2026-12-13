import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weatherwise/core/error/app_failure.dart';
import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/weather/data/open_meteo_weather_repository.dart';
import 'package:weatherwise/features/weather/data/weather_api.dart';
import 'package:weatherwise/features/weather/domain/location.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';

import '../../../fixtures/fixture.dart';

class _MockDio extends Mock implements Dio;

const _istanbul = Location(
  id: 745044,
  name: 'Istanbul',
  latitude: 41.01384,
  longitude: 28.94966,
);

final _now = DateTime.utc(2026, 12, 13, 17, 30);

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
    repository = OpenMeteoWeatherRepository(WeatherApi(dio), now: () => _now);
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
