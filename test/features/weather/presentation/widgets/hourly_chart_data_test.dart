import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weatherwise/features/weather/domain/hourly_forecast.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';
import 'package:weatherwise/features/weather/presentation/widgets/hourly_chart_data.dart';

import '../../../../helpers/weather.dart';

List<HourlyForecast> _hours(List<double> temperatures) => [
  for (final (index, temperature) in temperatures.indexed)
    HourlyForecast(
      time: DateTime.utc(2026, 12, 13, index),
      temperature: temperature,
      apparentTemperature: temperature,
      precipitationProbability: 0,
      condition: WeatherCondition.clear,
      windSpeed: 0,
      uvIndex: 0,
      isDay: true,
    ),
];

void main() {
  group('temperatureSpots', () {
    test('makes one spot per hour, in order: x = index, y = temperature', () {
      expect(temperatureSpots(_hours([3.7, -1.5, 0, 12])), const [
        FlSpot(0, 3.7),
        FlSpot(1, -1.5),
        FlSpot(2, 0),
        FlSpot(3, 12),
      ]);
    });

    test('an empty forecast has no spots', () {
      expect(temperatureSpots(const []), isEmpty);
    });

    test('maps every hour of the fixture', () {
      final hourly = weatherBundle().hourly;
      final spots = temperatureSpots(hourly);

      expect(spots, hasLength(hourly.length));
      expect(spots.map((spot) => spot.x), [
        for (var i = 0; i < hourly.length; i++) i.toDouble(),
      ]);
      expect(spots.map((spot) => spot.y), hourly.map((h) => h.temperature));
    });
  });

  group('temperatureAxisRange', () {
    test('pads the lowest and highest temperature by 15% of the spread', () {
      final range = temperatureAxisRange(_hours([10, 20, 15]));

      expect(range.min, closeTo(8.5, 1e-9));
      expect(range.max, closeTo(21.5, 1e-9));
    });

    test('pads by at least 1° when the spread is small', () {
      final range = temperatureAxisRange(_hours([10, 12]));

      expect(range.min, closeTo(9, 1e-9));
      expect(range.max, closeTo(13, 1e-9));
    });

    test('a flat forecast still has a range', () {
      expect(temperatureAxisRange(_hours([5, 5, 5])), (min: 4.0, max: 6.0));
    });

    test('a single hour gets 1° on each side', () {
      expect(temperatureAxisRange(_hours([-3])), (min: -4.0, max: -2.0));
    });

    test('an empty forecast yields 0 to 1', () {
      expect(temperatureAxisRange(const []), (min: 0.0, max: 1.0));
    });

    test('handles negative temperatures', () {
      final range = temperatureAxisRange(_hours([-10, -2, -6]));

      expect(range.min, closeTo(-11.2, 1e-9));
      expect(range.max, closeTo(-0.8, 1e-9));
    });

    test('every spot lies strictly inside the range', () {
      final hourly = weatherBundle().hourly;
      final range = temperatureAxisRange(hourly);

      for (final spot in temperatureSpots(hourly)) {
        expect(spot.y, greaterThan(range.min));
        expect(spot.y, lessThan(range.max));
      }
    });
  });

  group('temperatureFraction', () {
    const range = (min: -10.0, max: 10.0);

    test('is 0 at the bottom, 1 at the top and linear in between', () {
      expect(temperatureFraction(-10, range), 0);
      expect(temperatureFraction(0, range), 0.5);
      expect(temperatureFraction(5, range), 0.75);
      expect(temperatureFraction(10, range), 1);
    });

    test('is clamped for temperatures outside the range', () {
      expect(temperatureFraction(-25, range), 0);
      expect(temperatureFraction(40, range), 1);
    });
  });

  group('precipitationFraction', () {
    test('turns a percentage into a fraction', () {
      expect(precipitationFraction(0), 0);
      expect(precipitationFraction(45), 0.45);
      expect(precipitationFraction(100), 1);
    });

    test('is clamped to 0–1', () {
      expect(precipitationFraction(-5), 0);
      expect(precipitationFraction(150), 1);
    });
  });
}
