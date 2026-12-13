import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';

part 'current_weather.freezed.dart';
part 'current_weather.g.dart';

@freezed
abstract class CurrentWeather with _$CurrentWeather {
  const factory({
    /// Wall-clock time at the location, stored as a UTC-flagged value.
    /// Never call `toLocal()` on it or compare it with `DateTime.now()`.
    required DateTime time,

    /// °C.
    required double temperature,

    /// °C.
    required double apparentTemperature,
    @JsonKey(unknownEnumValue: WeatherCondition.unknown)
    required WeatherCondition condition,
    required bool isDay,

    /// km/h.
    required double windSpeed,

    /// Degrees, 0 = north.
    required int windDirection,

    /// Relative humidity, %.
    required int humidity,

    /// mm.
    required double precipitation,
    double? uvIndex,
  }) = _CurrentWeather;

  factory fromJson(Map<String, dynamic> json) => _$CurrentWeatherFromJson(json);
}
