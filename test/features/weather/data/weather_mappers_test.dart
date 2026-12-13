import 'package:flutter_test/flutter_test.dart';
import 'package:weatherwise/features/weather/data/dto/forecast_dto.dart';
import 'package:weatherwise/features/weather/data/dto/geocoding_dto.dart';
import 'package:weatherwise/features/weather/data/weather_mappers.dart';
import 'package:weatherwise/features/weather/domain/location.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';

import '../../../fixtures/fixture.dart';

const _istanbul = Location(
  id: 745044,
  name: 'Istanbul',
  latitude: 41.01384,
  longitude: 28.94966,
);

final _fetchedAt = DateTime.utc(2026, 12, 13, 17, 30);

WeatherBundle _map(Map<String, dynamic> json) =>
    ForecastDto.fromJson(json)
        .toDomain(location: _istanbul, fetchedAt: _fetchedAt);

Map<String, dynamic> _section(Map<String, dynamic> json, String name) =>
    json[name] as Map<String, dynamic>;

List<dynamic> _column(Map<String, dynamic> json, String section, String name) =>
    _section(json, section)[name] as List<dynamic>;

void main() {
  group('ForecastDto.toDomain', () {
    late WeatherBundle bundle;

    setUp(() => bundle = _map(fixture('forecast_istanbul.json')));

    test('passes location and fetchedAt through', () {
      expect(bundle.location, _istanbul);
      expect(bundle.fetchedAt, _fetchedAt);
    });

    test('maps current weather from the raw values', () {
      final current = bundle.current;

      expect(current.time, DateTime.utc(2026, 12, 13, 20, 30));
      expect(current.temperature, 3.5);
      expect(current.apparentTemperature, 0.9);
      expect(current.condition, WeatherCondition.clear);
      expect(current.isDay, isFalse);
      expect(current.windSpeed, 2.5);
      expect(current.windDirection, 352);
      expect(current.humidity, 74);
      expect(current.precipitation, 0);
      expect(current.uvIndex, 0);
    });

    test('maps 48 hourly entries', () {
      expect(bundle.hourly, hasLength(48));
    });

    test('maps the first, a daytime and the last hour from the raw values', () {
      final first = bundle.hourly.first;
      expect(first.time, DateTime.utc(2026, 12, 13, 20));
      expect(first.temperature, 3.7);
      expect(first.apparentTemperature, 1.1);
      expect(first.precipitationProbability, 0);
      expect(first.condition, WeatherCondition.clear);
      expect(first.windSpeed, 2.5);
      expect(first.uvIndex, 0);
      expect(first.isDay, isFalse);

      final daytime = bundle.hourly[14];
      expect(daytime.time, DateTime.utc(2026, 12, 14, 10));
      expect(daytime.temperature, 4.4);
      expect(daytime.apparentTemperature, 1.8);
      expect(daytime.condition, WeatherCondition.clear);
      expect(daytime.windSpeed, 4.8);
      expect(daytime.uvIndex, 0.55);
      expect(daytime.isDay, isTrue);

      final last = bundle.hourly.last;
      expect(last.time, DateTime.utc(2026, 12, 15, 19));
      expect(last.temperature, 6.7);
      expect(last.apparentTemperature, 2.5);
      expect(last.precipitationProbability, 25);
      expect(last.condition, WeatherCondition.cloudy);
      expect(last.windSpeed, 20.3);
      expect(last.isDay, isFalse);
    });

    test('converts every hourly is_day flag to a bool', () {
      final raw = _column(
        fixture('forecast_istanbul.json'),
        'hourly',
        'is_day',
      );

      expect(bundle.hourly.map((hour) => hour.isDay), raw.map((v) => v == 1));
      expect(raw, containsAll(<int>[0, 1]));
    });

    test('maps 7 daily entries', () {
      expect(bundle.daily, hasLength(7));
    });

    test('maps the first and the last day from the raw values', () {
      final first = bundle.daily.first;
      expect(first.date, DateTime.utc(2026, 12, 13));
      expect(first.condition, WeatherCondition.rain);
      expect(first.temperatureMax, 7.1);
      expect(first.temperatureMin, 2.9);
      expect(first.precipitationProbabilityMax, 100);
      expect(first.sunrise, DateTime.utc(2026, 12, 13, 8, 20));
      expect(first.sunset, DateTime.utc(2026, 12, 13, 17, 36));
      expect(first.uvIndexMax, 1.55);
      expect(first.windSpeedMax, 17.1);

      final last = bundle.daily.last;
      expect(last.date, DateTime.utc(2026, 12, 19));
      expect(last.condition, WeatherCondition.cloudy);
      expect(last.temperatureMax, 12.4);
      expect(last.temperatureMin, 3.0);
      expect(last.precipitationProbabilityMax, 0);
      expect(last.sunrise, DateTime.utc(2026, 12, 19, 8, 24));
      expect(last.sunset, DateTime.utc(2026, 12, 19, 17, 38));
      expect(last.uvIndexMax, 1.85);
      expect(last.windSpeedMax, 6.8);
    });

    test('maps every daily weather code to its condition', () {
      expect(bundle.daily.map((day) => day.condition), [
        WeatherCondition.rain,
        WeatherCondition.cloudy,
        WeatherCondition.rain,
        WeatherCondition.rain,
        WeatherCondition.partlyCloudy,
        WeatherCondition.partlyCloudy,
        WeatherCondition.cloudy,
      ]);
    });

    group('null numerics fall back to 0', () {
      test('hourly precipitation_probability', () {
        final json = fixture('forecast_istanbul.json');
        _column(json, 'hourly', 'precipitation_probability')[47] = null;

        expect(_map(json).hourly[47].precipitationProbability, 0);
      });

      test('hourly uv_index', () {
        final json = fixture('forecast_istanbul.json');
        _column(json, 'hourly', 'uv_index')[14] = null;

        expect(_map(json).hourly[14].uvIndex, 0);
      });

      test('daily precipitation_probability_max', () {
        final json = fixture('forecast_istanbul.json');
        _column(json, 'daily', 'precipitation_probability_max')[0] = null;

        expect(_map(json).daily[0].precipitationProbabilityMax, 0);
      });

      test('daily uv_index_max', () {
        final json = fixture('forecast_istanbul.json');
        _column(json, 'daily', 'uv_index_max')[0] = null;

        expect(_map(json).daily[0].uvIndexMax, 0);
      });
    });

    test('keeps a null current uv_index as null', () {
      final json = fixture('forecast_istanbul.json');
      _section(json, 'current')['uv_index'] = null;

      expect(_map(json).current.uvIndex, isNull);
    });

    group('throws FormatException', () {
      test('when an hourly array is shorter than hourly.time', () {
        final json = fixture('forecast_istanbul.json');
        _column(json, 'hourly', 'temperature_2m').removeLast();

        expect(() => _map(json), throwsFormatException);
      });

      test('when a daily array is longer than daily.time', () {
        final json = fixture('forecast_istanbul.json');
        _column(json, 'daily', 'sunrise').add('2026-12-20T08:24');

        expect(() => _map(json), throwsFormatException);
      });

      for (final section in ['current', 'hourly', 'daily']) {
        test('when "$section" is missing', () {
          final json = fixture('forecast_istanbul.json')..remove(section);

          expect(() => _map(json), throwsFormatException);
        });
      }

      test('when a required current field is missing', () {
        final json = fixture('forecast_istanbul.json');
        _section(json, 'current').remove('temperature_2m');

        expect(() => _map(json), throwsFormatException);
      });

      test('when a required hourly array is missing', () {
        final json = fixture('forecast_istanbul.json');
        _section(json, 'hourly').remove('weather_code');

        expect(() => _map(json), throwsFormatException);
      });

      test('when a required hourly value is null', () {
        final json = fixture('forecast_istanbul.json');
        _column(json, 'hourly', 'temperature_2m')[0] = null;

        expect(() => _map(json), throwsFormatException);
      });

      test('when a time cannot be parsed', () {
        final json = fixture('forecast_istanbul.json');
        _column(json, 'daily', 'sunset')[0] = 'not a time';

        expect(() => _map(json), throwsFormatException);
      });
    });
  });

  group('GeocodingResponseDto.toDomain', () {
    test('maps every result of the fixture', () {
      final locations = GeocodingResponseDto.fromJson(
        fixture('geocoding_istanbul.json'),
      ).toDomain();

      expect(locations, hasLength(5));
      expect(
        locations.first,
        const Location(
          id: 745044,
          name: 'Istanbul',
          latitude: 41.01384,
          longitude: 28.94966,
          country: 'Republic of Türkiye',
          admin1: 'Istanbul',
          timezone: 'Europe/Istanbul',
        ),
      );
      expect(locations.map((location) => location.name), [
        'Istanbul',
        'İstanbulboğazı',
        'Istanbul Airport',
        'Istanbul Old Town',
        'Istanbul Atatürk Airport',
      ]);
      expect(locations[1].admin1, 'Ordu');
    });

    test('returns an empty list when the response has no results', () {
      final json = fixture('geocoding_empty.json');
      expect(json.containsKey('results'), isFalse);

      expect(GeocodingResponseDto.fromJson(json).toDomain(), isEmpty);
    });

    test('keeps optional fields null when they are absent', () {
      final json = fixture('geocoding_istanbul.json');
      (json['results'] as List<dynamic>).first as Map<String, dynamic>
        ..remove('country')
        ..remove('admin1')
        ..remove('timezone');

      final location = GeocodingResponseDto.fromJson(json).toDomain().first;

      expect(location.country, isNull);
      expect(location.admin1, isNull);
      expect(location.timezone, isNull);
    });

    for (final field in ['id', 'name', 'latitude', 'longitude']) {
      test('throws FormatException when a result has no "$field"', () {
        final json = fixture('geocoding_istanbul.json');
        ((json['results'] as List<dynamic>).first as Map<String, dynamic>)
            .remove(field);

        expect(
          () => GeocodingResponseDto.fromJson(json).toDomain(),
          throwsFormatException,
        );
      });
    }
  });
}
