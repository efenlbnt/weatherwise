import 'dart:math';

import 'package:weatherwise/features/outfit/domain/outfit_input.dart';
import 'package:weatherwise/features/outfit/domain/thermal_sensitivity.dart';
import 'package:weatherwise/features/weather/domain/hourly_forecast.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';

/// The facts of [bundle] the outfit engine decides on, for today.
OutfitInput outfitInputFrom(
  WeatherBundle bundle,
  ThermalSensitivity sensitivity,
) {
  final current = bundle.current;
  final today = bundle.daily.firstOrNull;
  final peak = _peakPrecipitationHour(bundle);
  final remainingUv = _remainingHours(bundle).map((hour) => hour.uvIndex);

  return OutfitInput(
    apparentTemperature: current.apparentTemperature,
    temperatureMin: today?.temperatureMin ?? current.temperature,
    temperatureMax: today?.temperatureMax ?? current.temperature,
    precipitationProbability:
        peak?.precipitationProbability ??
        today?.precipitationProbabilityMax ??
        0,
    isSnow: (peak?.condition ?? today?.condition) == WeatherCondition.snow,
    windSpeed: current.windSpeed,
    uvIndex: remainingUv.isEmpty
        ? today?.uvIndexMax ?? current.uvIndex ?? 0
        : remainingUv.reduce(max),
    sensitivity: sensitivity,
  );
}

/// When precipitation is most likely during the rest of today; `null` when no
/// precipitation is expected or [bundle] has no hourly data for today.
DateTime? peakPrecipitationTime(WeatherBundle bundle) {
  final peak = _peakPrecipitationHour(bundle);
  return peak == null || peak.precipitationProbability == 0 ? null : peak.time;
}

/// The hours of today that have not ended yet, the one in progress included.
///
/// "Today" and "now" come from `current.time`: all times are wall-clock times
/// at the location, so the device clock is never consulted.
Iterable<HourlyForecast> _remainingHours(WeatherBundle bundle) {
  final now = bundle.current.time;
  final currentHour = DateTime.utc(now.year, now.month, now.day, now.hour);
  final tomorrow = DateTime.utc(now.year, now.month, now.day + 1);

  return bundle.hourly.where(
    (hour) => !hour.time.isBefore(currentHour) && hour.time.isBefore(tomorrow),
  );
}

/// The remaining hour of today with the highest precipitation probability
/// (the earliest one on a tie); `null` without hourly data for today.
HourlyForecast? _peakPrecipitationHour(WeatherBundle bundle) {
  HourlyForecast? peak;
  for (final hour in _remainingHours(bundle)) {
    if (peak == null ||
        hour.precipitationProbability > peak.precipitationProbability) {
      peak = hour;
    }
  }
  return peak;
}
