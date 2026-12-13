import 'package:freezed_annotation/freezed_annotation.dart';

part 'forecast_dto.freezed.dart';
part 'forecast_dto.g.dart';

/// Open-Meteo `/v1/forecast` response.
///
/// Every field is nullable on purpose: validation happens in the mapper, which
/// reports missing data as a `FormatException`.
@freezed
abstract class ForecastDto with _$ForecastDto {
  const factory({CurrentDto? current, HourlyDto? hourly, DailyDto? daily}) =
      _ForecastDto;

  factory fromJson(Map<String, dynamic> json) => _$ForecastDtoFromJson(json);
}

@freezed
abstract class CurrentDto with _$CurrentDto {
  const factory({
    String? time,
    @JsonKey(name: 'temperature_2m') double? temperature,
    @JsonKey(name: 'apparent_temperature') double? apparentTemperature,
    @JsonKey(name: 'weather_code') int? weatherCode,
    @JsonKey(name: 'is_day') int? isDay,
    @JsonKey(name: 'wind_speed_10m') double? windSpeed,
    @JsonKey(name: 'wind_direction_10m') int? windDirection,
    @JsonKey(name: 'relative_humidity_2m') int? humidity,
    double? precipitation,
    @JsonKey(name: 'uv_index') double? uvIndex,
  }) = _CurrentDto;

  factory fromJson(Map<String, dynamic> json) => _$CurrentDtoFromJson(json);
}

/// Parallel arrays, one entry per hour.
@freezed
abstract class HourlyDto with _$HourlyDto {
  const factory({
    List<String?>? time,
    @JsonKey(name: 'temperature_2m') List<double?>? temperature,
    @JsonKey(name: 'apparent_temperature') List<double?>? apparentTemperature,
    @JsonKey(name: 'precipitation_probability')
    List<int?>? precipitationProbability,
    @JsonKey(name: 'weather_code') List<int?>? weatherCode,
    @JsonKey(name: 'wind_speed_10m') List<double?>? windSpeed,
    @JsonKey(name: 'uv_index') List<double?>? uvIndex,
    @JsonKey(name: 'is_day') List<int?>? isDay,
  }) = _HourlyDto;

  factory fromJson(Map<String, dynamic> json) => _$HourlyDtoFromJson(json);
}

/// Parallel arrays, one entry per day.
@freezed
abstract class DailyDto with _$DailyDto {
  const factory({
    List<String?>? time,
    @JsonKey(name: 'weather_code') List<int?>? weatherCode,
    @JsonKey(name: 'temperature_2m_max') List<double?>? temperatureMax,
    @JsonKey(name: 'temperature_2m_min') List<double?>? temperatureMin,
    @JsonKey(name: 'precipitation_probability_max')
    List<int?>? precipitationProbabilityMax,
    List<String?>? sunrise,
    List<String?>? sunset,
    @JsonKey(name: 'uv_index_max') List<double?>? uvIndexMax,
    @JsonKey(name: 'wind_speed_10m_max') List<double?>? windSpeedMax,
  }) = _DailyDto;

  factory fromJson(Map<String, dynamic> json) => _$DailyDtoFromJson(json);
}
