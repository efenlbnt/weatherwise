import 'package:flutter_test/flutter_test.dart';
import 'package:weatherwise/features/weather/domain/daily_forecast.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';
import 'package:weatherwise/features/weather/presentation/widgets/daily_range.dart';

import '../../../../helpers/weather.dart';

DailyForecast _day(double min, double max) => DailyForecast(
  date: DateTime.utc(2026, 12, 13),
  condition: WeatherCondition.clear,
  temperatureMax: max,
  temperatureMin: min,
  precipitationProbabilityMax: 0,
  sunrise: DateTime.utc(2026, 12, 13, 8),
  sunset: DateTime.utc(2026, 12, 13, 17),
  uvIndexMax: 0,
  windSpeedMax: 0,
);

void main() {
  group('overallTemperatureRange', () {
    test('is the lowest minimum and the highest maximum', () {
      expect(overallTemperatureRange([_day(2, 7), _day(-3, 4), _day(1, 12)]), (
        min: -3.0,
        max: 12.0,
      ));
    });

    test('of a single day is that day', () {
      expect(overallTemperatureRange([_day(-8, -2)]), (min: -8.0, max: -2.0));
    });

    test('of an empty list is 0 to 0', () {
      expect(overallTemperatureRange(const []), (min: 0.0, max: 0.0));
    });

    test('of the fixture week', () {
      expect(overallTemperatureRange(weatherBundle().daily), (
        min: 0.7,
        max: 12.4,
      ));
    });
  });

  group('dailyRangeFractions', () {
    const overall = (min: 0.0, max: 10.0);

    test('places the bar proportionally on the track', () {
      final bar = dailyRangeFractions(min: 2, max: 8, overall: overall);

      expect(bar.start, closeTo(0.2, 1e-9));
      expect(bar.end, closeTo(0.8, 1e-9));
    });

    test('the day spanning the whole range fills the track', () {
      expect(dailyRangeFractions(min: 0, max: 10, overall: overall), (
        start: 0.0,
        end: 1.0,
      ));
    });

    test('handles negative temperatures', () {
      final bar = dailyRangeFractions(
        min: -5,
        max: 0,
        overall: (min: -10.0, max: 0.0),
      );

      expect(bar.start, closeTo(0.5, 1e-9));
      expect(bar.end, 1);
    });

    test('fills the track when the overall range has no spread', () {
      expect(
        dailyRangeFractions(min: 5, max: 5, overall: (min: 5.0, max: 5.0)),
        (start: 0.0, end: 1.0),
      );
      expect(
        dailyRangeFractions(min: 0, max: 0, overall: (min: 0.0, max: 0.0)),
        (start: 0.0, end: 1.0),
      );
    });

    test('is clamped to the track for values outside the overall range', () {
      expect(dailyRangeFractions(min: -5, max: 15, overall: overall), (
        start: 0.0,
        end: 1.0,
      ));
      expect(dailyRangeFractions(min: 12, max: 15, overall: overall), (
        start: 1.0,
        end: 1.0,
      ));
      expect(dailyRangeFractions(min: -5, max: -2, overall: overall), (
        start: 0.0,
        end: 0.0,
      ));
    });

    test('a day with min == max is a point', () {
      final bar = dailyRangeFractions(min: 4, max: 4, overall: overall);

      expect(bar.start, closeTo(0.4, 1e-9));
      expect(bar.end, bar.start);
    });

    test('never ends before it starts, even with min above max', () {
      final bar = dailyRangeFractions(min: 8, max: 2, overall: overall);

      expect(bar.start, closeTo(0.8, 1e-9));
      expect(bar.end, greaterThanOrEqualTo(bar.start));
    });

    test('every day of the fixture week stays on the track', () {
      final daily = weatherBundle().daily;
      final range = overallTemperatureRange(daily);

      for (final day in daily) {
        final bar = dailyRangeFractions(
          min: day.temperatureMin,
          max: day.temperatureMax,
          overall: range,
        );
        expect(bar.start, inInclusiveRange(0, 1));
        expect(bar.end, inInclusiveRange(bar.start, 1));
      }
    });
  });
}
