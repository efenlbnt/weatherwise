import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';

part 'daily_forecast.freezed.dart';
part 'daily_forecast.g.dart';

@freezed
abstract class DailyForecast with _$DailyForecast {
  const factory({
    /// Midnight of the day, wall-clock time at the location (UTC-flagged).
    required DateTime date,
    @JsonKey(unknownEnumValue: WeatherCondition.unknown)
    required WeatherCondition condition,

    /// °C.
    required double temperatureMax,

    /// °C.
    required double temperatureMin,

    /// %.
    required int precipitationProbabilityMax,

    /// Wall-clock time at the location, stored as a UTC-flagged value.
    /// Never call `toLocal()` on it or compare it with `DateTime.now()`.
    required DateTime sunrise,

    /// Wall-clock time at the location, stored as a UTC-flagged value.
    /// Never call `toLocal()` on it or compare it with `DateTime.now()`.
    required DateTime sunset,
    required double uvIndexMax,

    /// km/h.
    required double windSpeedMax,
  }) = _DailyForecast;

  factory fromJson(Map<String, dynamic> json) => _$DailyForecastFromJson(json);
}
