import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';

part 'hourly_forecast.freezed.dart';

@freezed
abstract class HourlyForecast with _$HourlyForecast {
  const factory({
    /// Wall-clock time at the location, stored as a UTC-flagged value.
    /// Never call `toLocal()` on it or compare it with `DateTime.now()`.
    required DateTime time,

    /// °C.
    required double temperature,

    /// °C.
    required double apparentTemperature,

    /// %.
    required int precipitationProbability,
    required WeatherCondition condition,

    /// km/h.
    required double windSpeed,
    required double uvIndex,
    required bool isDay,
  }) = _HourlyForecast;
}
