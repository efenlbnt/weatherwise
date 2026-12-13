import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weatherwise/features/weather/data/weather_api.dart';

import '../../../fixtures/fixture.dart';

class _MockDio extends Mock implements Dio;

const _forecastUrl = 'https://api.open-meteo.com/v1/forecast';
const _geocodingUrl = 'https://geocoding-api.open-meteo.com/v1/search';

void main() {
  late _MockDio dio;
  late WeatherApi api;

  void stubGet(Map<String, dynamic>? body) {
    when(
      () => dio.get<Map<String, dynamic>>(
        any(),
        queryParameters: any(named: 'queryParameters'),
      ),
    ).thenAnswer(
      (_) async => Response(
        data: body,
        statusCode: 200,
        requestOptions: RequestOptions(),
      ),
    );
  }

  /// The URL and query parameters of the single GET that was sent.
  (String, Map<String, dynamic>) capturedGet() {
    final captured = verify(
      () => dio.get<Map<String, dynamic>>(
        captureAny(),
        queryParameters: captureAny(named: 'queryParameters'),
      ),
    ).captured;
    expect(captured, hasLength(2), reason: 'expected exactly one GET');
    return (captured[0] as String, captured[1] as Map<String, dynamic>);
  }

  setUp(() {
    dio = _MockDio();
    api = WeatherApi(dio);
  });

  group('fetchForecast', () {
    test('requests the forecast endpoint with the coordinates', () async {
      stubGet(fixture('forecast_istanbul.json'));

      await api.fetchForecast(latitude: 41.01, longitude: 28.98);

      final (url, query) = capturedGet();
      expect(url, _forecastUrl);
      expect(query['latitude'], 41.01);
      expect(query['longitude'], 28.98);
    });

    test('asks for local time, 48 hours and 7 days', () async {
      stubGet(fixture('forecast_istanbul.json'));

      await api.fetchForecast(latitude: 41.01, longitude: 28.98);

      final (_, query) = capturedGet();
      expect(query['timezone'], 'auto');
      expect(query['forecast_hours'], 48);
      expect(query['forecast_days'], 7);
    });

    test('asks for every variable the mapper needs', () async {
      stubGet(fixture('forecast_istanbul.json'));

      await api.fetchForecast(latitude: 41.01, longitude: 28.98);

      final (_, query) = capturedGet();
      expect((query['current'] as String).split(','), [
        'temperature_2m',
        'apparent_temperature',
        'weather_code',
        'is_day',
        'wind_speed_10m',
        'wind_direction_10m',
        'relative_humidity_2m',
        'precipitation',
        'uv_index',
      ]);
      expect((query['hourly'] as String).split(','), [
        'temperature_2m',
        'apparent_temperature',
        'precipitation_probability',
        'weather_code',
        'wind_speed_10m',
        'uv_index',
        'is_day',
      ]);
      expect((query['daily'] as String).split(','), [
        'weather_code',
        'temperature_2m_max',
        'temperature_2m_min',
        'precipitation_probability_max',
        'sunrise',
        'sunset',
        'uv_index_max',
        'wind_speed_10m_max',
      ]);
    });

    test('does not override the default °C and km/h units', () async {
      stubGet(fixture('forecast_istanbul.json'));

      await api.fetchForecast(latitude: 41.01, longitude: 28.98);

      final (_, query) = capturedGet();
      expect(query, isNot(contains('temperature_unit')));
      expect(query, isNot(contains('wind_speed_unit')));
    });

    test('parses the response body into a DTO', () async {
      stubGet(fixture('forecast_istanbul.json'));

      final dto = await api.fetchForecast(latitude: 41.01, longitude: 28.98);

      expect(dto.current?.temperature, 3.5);
      expect(dto.hourly?.time, hasLength(48));
      expect(dto.daily?.time, hasLength(7));
    });

    test('throws FormatException on an empty body', () {
      stubGet(null);

      expect(
        api.fetchForecast(latitude: 41.01, longitude: 28.98),
        throwsFormatException,
      );
    });
  });

  group('searchLocations', () {
    test('requests the geocoding endpoint with the query', () async {
      stubGet(fixture('geocoding_istanbul.json'));

      await api.searchLocations('Istanbul');

      final (url, query) = capturedGet();
      expect(url, _geocodingUrl);
      expect(query['name'], 'Istanbul');
      expect(query['format'], 'json');
    });

    test('defaults the language to en', () async {
      stubGet(fixture('geocoding_istanbul.json'));

      await api.searchLocations('Istanbul');

      final (_, query) = capturedGet();
      expect(query['language'], 'en');
    });

    test('sends the given language', () async {
      stubGet(fixture('geocoding_istanbul.json'));

      await api.searchLocations('İstanbul', language: 'tr');

      final (_, query) = capturedGet();
      expect(query['name'], 'İstanbul');
      expect(query['language'], 'tr');
    });

    test('parses the response body into a DTO', () async {
      stubGet(fixture('geocoding_istanbul.json'));

      final dto = await api.searchLocations('Istanbul');

      expect(dto.results, hasLength(5));
      expect(dto.results.first.id, 745044);
    });

    test('parses a response without results', () async {
      stubGet(fixture('geocoding_empty.json'));

      final dto = await api.searchLocations('zzqxjwvk');

      expect(dto.results, isEmpty);
    });
  });
}
