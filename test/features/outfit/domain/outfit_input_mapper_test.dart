import 'package:flutter_test/flutter_test.dart';
import 'package:weatherwise/features/outfit/domain/outfit_input_mapper.dart';
import 'package:weatherwise/features/outfit/domain/thermal_sensitivity.dart';
import 'package:weatherwise/features/weather/domain/hourly_forecast.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';

import '../../../helpers/weather.dart';

/// "Now" of the bundles built here: Sunday 2026-12-13, 14:30 at the location.
final _now = DateTime.utc(2026, 12, 13, 14, 30);

/// An hour of 2026-12-13, or of a later day when [day] is given.
HourlyForecast _hour(
  int hour,
  int probability, {
  int day = 13,
  WeatherCondition condition = WeatherCondition.rain,
  double uv = 0,
}) => HourlyForecast(
  time: DateTime.utc(2026, 12, day, hour),
  temperature: 5,
  apparentTemperature: 3,
  precipitationProbability: probability,
  condition: condition,
  windSpeed: 10,
  uvIndex: uv,
  isDay: true,
);

/// The fixture bundle at [_now] with the given hours.
///
/// Today in the fixture: 2.9° to 7.1°, rain, precipitation up to 100%,
/// UV up to 1.55.
WeatherBundle _bundle(List<HourlyForecast> hourly, {DateTime? now}) {
  final bundle = weatherBundle();
  return bundle.copyWith(
    current: bundle.current.copyWith(time: now ?? _now),
    hourly: hourly,
  );
}

void main() {
  group('outfitInputFrom', () {
    test('takes the feeling and the wind from the current weather, the range '
        'and the UV from today', () {
      final input = outfitInputFrom(_bundle([]), ThermalSensitivity.feelsCold);

      expect(input.apparentTemperature, 0.9);
      expect(input.windSpeed, 2.5);
      expect(input.temperatureMin, 2.9);
      expect(input.temperatureMax, 7.1);
      expect(input.uvIndex, 1.55);
      expect(input.sensitivity, ThermalSensitivity.feelsCold);
    });

    test('fixture: a dry evening, although the day as a whole had 100%', () {
      final input = outfitInputFrom(
        weatherBundle(),
        ThermalSensitivity.neutral,
      );

      expect(input.precipitationProbability, 0);
      expect(input.isSnow, isFalse);
    });

    test('uses the highest probability of the remaining hours of today', () {
      final input = outfitInputFrom(
        _bundle([_hour(14, 10), _hour(15, 70), _hour(16, 40)]),
        ThermalSensitivity.neutral,
      );

      expect(input.precipitationProbability, 70);
      expect(input.isSnow, isFalse);
    });

    test('the hour that has already started still counts', () {
      final input = outfitInputFrom(
        _bundle([_hour(14, 80), _hour(15, 20)]),
        ThermalSensitivity.neutral,
      );

      expect(input.precipitationProbability, 80);
    });

    test('hours that are over and hours of other days are ignored', () {
      final input = outfitInputFrom(
        _bundle([
          _hour(23, 95, day: 12),
          _hour(13, 90),
          _hour(15, 30),
          _hour(0, 100, day: 14),
          _hour(15, 100, day: 14),
        ]),
        ThermalSensitivity.neutral,
      );

      expect(input.precipitationProbability, 30);
    });

    test('at the end of the day only the last hour is left', () {
      final input = outfitInputFrom(
        _bundle([
          _hour(22, 90),
          _hour(23, 20),
          _hour(0, 100, day: 14),
        ], now: DateTime.utc(2026, 12, 13, 23, 45)),
        ThermalSensitivity.neutral,
      );

      expect(input.precipitationProbability, 20);
    });

    test('it is snow when the most likely hour is a snow hour', () {
      final input = outfitInputFrom(
        _bundle([
          _hour(15, 40),
          _hour(16, 80, condition: WeatherCondition.snow),
        ]),
        ThermalSensitivity.neutral,
      );

      expect(input.precipitationProbability, 80);
      expect(input.isSnow, isTrue);
    });

    test('it is not snow when a less likely hour is the snow hour', () {
      final input = outfitInputFrom(
        _bundle([
          _hour(15, 40, condition: WeatherCondition.snow),
          _hour(16, 80),
        ]),
        ThermalSensitivity.neutral,
      );

      expect(input.isSnow, isFalse);
    });

    test('freezing rain is not snow', () {
      final input = outfitInputFrom(
        _bundle([_hour(15, 80, condition: WeatherCondition.freezingRain)]),
        ThermalSensitivity.neutral,
      );

      expect(input.isSnow, isFalse);
    });

    test('on a tie the earliest hour decides', () {
      final input = outfitInputFrom(
        _bundle([
          _hour(15, 60, condition: WeatherCondition.snow),
          _hour(16, 60),
        ]),
        ThermalSensitivity.neutral,
      );

      expect(input.isSnow, isTrue);
    });

    group('UV index', () {
      test('is the highest of the remaining hours, not of the whole day', () {
        final input = outfitInputFrom(
          _bundle([
            _hour(13, 0, uv: 8),
            _hour(21, 0),
            _hour(22, 0, uv: 0.2),
          ], now: DateTime.utc(2026, 12, 13, 21, 15)),
          ThermalSensitivity.neutral,
        );

        expect(input.uvIndex, 0.2);
      });

      test('is the peak still to come at noon', () {
        final input = outfitInputFrom(
          _bundle([
            _hour(10, 0, uv: 9),
            _hour(12, 0, uv: 6),
            _hour(13, 0, uv: 7.5),
            _hour(16, 0, uv: 3),
            _hour(12, 0, day: 14, uv: 9),
          ], now: DateTime.utc(2026, 12, 13, 12, 10)),
          ThermalSensitivity.neutral,
        );

        expect(input.uvIndex, 7.5);
      });

      test('falls back to the maximum of the day without hours for today', () {
        for (final hourly in [
          <HourlyForecast>[],
          [_hour(9, 0, day: 14, uv: 9)],
        ]) {
          final input = outfitInputFrom(
            _bundle(hourly),
            ThermalSensitivity.neutral,
          );

          expect(input.uvIndex, 1.55);
        }
      });
    });

    group('without hourly data for today', () {
      test('falls back to the probability and the condition of the day', () {
        for (final hourly in [
          <HourlyForecast>[],
          [_hour(9, 5, day: 14)],
        ]) {
          final input = outfitInputFrom(
            _bundle(hourly),
            ThermalSensitivity.neutral,
          );

          expect(input.precipitationProbability, 100);
          expect(input.isSnow, isFalse);
        }
      });

      test('it is snow when the day is a snow day', () {
        final bundle = _bundle([]);
        final input = outfitInputFrom(
          bundle.copyWith(
            daily: [
              bundle.daily.first.copyWith(condition: WeatherCondition.snow),
            ],
          ),
          ThermalSensitivity.neutral,
        );

        expect(input.isSnow, isTrue);
      });
    });

    group('without daily data', () {
      test('falls back to the current temperature and UV index', () {
        final bundle = _bundle([]);
        final input = outfitInputFrom(
          bundle.copyWith(
            current: bundle.current.copyWith(uvIndex: 4.5),
            daily: [],
          ),
          ThermalSensitivity.neutral,
        );

        expect(input.temperatureMin, 3.5);
        expect(input.temperatureMax, 3.5);
        expect(input.uvIndex, 4.5);
      });

      test('the remaining hours still give the UV index', () {
        final input = outfitInputFrom(
          _bundle([_hour(15, 0, uv: 3.5)]).copyWith(daily: []),
          ThermalSensitivity.neutral,
        );

        expect(input.uvIndex, 3.5);
      });

      test('a missing current UV index counts as 0', () {
        final bundle = _bundle([]);
        final input = outfitInputFrom(
          bundle.copyWith(
            current: bundle.current.copyWith(uvIndex: null),
            daily: [],
          ),
          ThermalSensitivity.neutral,
        );

        expect(input.uvIndex, 0);
      });

      test('the hourly data still gives the precipitation', () {
        final input = outfitInputFrom(
          _bundle([_hour(15, 60, condition: WeatherCondition.snow)])
              .copyWith(daily: []),
          ThermalSensitivity.neutral,
        );

        expect(input.precipitationProbability, 60);
        expect(input.isSnow, isTrue);
      });

      test('and without hourly data: dry, no snow', () {
        final input = outfitInputFrom(
          _bundle([]).copyWith(daily: []),
          ThermalSensitivity.neutral,
        );

        expect(input.precipitationProbability, 0);
        expect(input.isSnow, isFalse);
      });
    });
  });

  group('peakPrecipitationTime', () {
    test('is the remaining hour of today with the highest probability', () {
      expect(
        peakPrecipitationTime(
          _bundle([
            _hour(13, 90),
            _hour(14, 10),
            _hour(16, 70),
            _hour(18, 40),
            _hour(9, 100, day: 14),
          ]),
        ),
        DateTime.utc(2026, 12, 13, 16),
      );
    });

    test('is the earliest hour on a tie', () {
      expect(
        peakPrecipitationTime(_bundle([_hour(15, 60), _hour(17, 60)])),
        DateTime.utc(2026, 12, 13, 15),
      );
    });

    test('is null when the rest of the day is dry', () {
      expect(peakPrecipitationTime(weatherBundle()), isNull);
      expect(
        peakPrecipitationTime(_bundle([_hour(13, 90), _hour(15, 0)])),
        isNull,
      );
    });

    test('is null without hourly data for today, even on a rainy day', () {
      expect(peakPrecipitationTime(_bundle([])), isNull);
      expect(peakPrecipitationTime(_bundle([_hour(9, 80, day: 14)])), isNull);
    });
  });
}
