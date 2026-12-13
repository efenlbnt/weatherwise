// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'forecast_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ForecastDto _$ForecastDtoFromJson(Map<String, dynamic> json) => _ForecastDto(
  current: json['current'] == null
      ? null
      : CurrentDto.fromJson(json['current'] as Map<String, dynamic>),
  hourly: json['hourly'] == null
      ? null
      : HourlyDto.fromJson(json['hourly'] as Map<String, dynamic>),
  daily: json['daily'] == null
      ? null
      : DailyDto.fromJson(json['daily'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ForecastDtoToJson(_ForecastDto instance) =>
    <String, dynamic>{
      'current': instance.current,
      'hourly': instance.hourly,
      'daily': instance.daily,
    };

_CurrentDto _$CurrentDtoFromJson(Map<String, dynamic> json) => _CurrentDto(
  time: json['time'] as String?,
  temperature: (json['temperature_2m'] as num?)?.toDouble(),
  apparentTemperature: (json['apparent_temperature'] as num?)?.toDouble(),
  weatherCode: (json['weather_code'] as num?)?.toInt(),
  isDay: (json['is_day'] as num?)?.toInt(),
  windSpeed: (json['wind_speed_10m'] as num?)?.toDouble(),
  windDirection: (json['wind_direction_10m'] as num?)?.toInt(),
  humidity: (json['relative_humidity_2m'] as num?)?.toInt(),
  precipitation: (json['precipitation'] as num?)?.toDouble(),
  uvIndex: (json['uv_index'] as num?)?.toDouble(),
);

Map<String, dynamic> _$CurrentDtoToJson(_CurrentDto instance) =>
    <String, dynamic>{
      'time': instance.time,
      'temperature_2m': instance.temperature,
      'apparent_temperature': instance.apparentTemperature,
      'weather_code': instance.weatherCode,
      'is_day': instance.isDay,
      'wind_speed_10m': instance.windSpeed,
      'wind_direction_10m': instance.windDirection,
      'relative_humidity_2m': instance.humidity,
      'precipitation': instance.precipitation,
      'uv_index': instance.uvIndex,
    };

_HourlyDto _$HourlyDtoFromJson(Map<String, dynamic> json) => _HourlyDto(
  time: (json['time'] as List<dynamic>?)?.map((e) => e as String?).toList(),
  temperature: (json['temperature_2m'] as List<dynamic>?)
      ?.map((e) => (e as num?)?.toDouble())
      .toList(),
  apparentTemperature: (json['apparent_temperature'] as List<dynamic>?)
      ?.map((e) => (e as num?)?.toDouble())
      .toList(),
  precipitationProbability:
      (json['precipitation_probability'] as List<dynamic>?)
          ?.map((e) => (e as num?)?.toInt())
          .toList(),
  weatherCode: (json['weather_code'] as List<dynamic>?)
      ?.map((e) => (e as num?)?.toInt())
      .toList(),
  windSpeed: (json['wind_speed_10m'] as List<dynamic>?)
      ?.map((e) => (e as num?)?.toDouble())
      .toList(),
  uvIndex: (json['uv_index'] as List<dynamic>?)
      ?.map((e) => (e as num?)?.toDouble())
      .toList(),
  isDay: (json['is_day'] as List<dynamic>?)
      ?.map((e) => (e as num?)?.toInt())
      .toList(),
);

Map<String, dynamic> _$HourlyDtoToJson(_HourlyDto instance) =>
    <String, dynamic>{
      'time': instance.time,
      'temperature_2m': instance.temperature,
      'apparent_temperature': instance.apparentTemperature,
      'precipitation_probability': instance.precipitationProbability,
      'weather_code': instance.weatherCode,
      'wind_speed_10m': instance.windSpeed,
      'uv_index': instance.uvIndex,
      'is_day': instance.isDay,
    };

_DailyDto _$DailyDtoFromJson(Map<String, dynamic> json) => _DailyDto(
  time: (json['time'] as List<dynamic>?)?.map((e) => e as String?).toList(),
  weatherCode: (json['weather_code'] as List<dynamic>?)
      ?.map((e) => (e as num?)?.toInt())
      .toList(),
  temperatureMax: (json['temperature_2m_max'] as List<dynamic>?)
      ?.map((e) => (e as num?)?.toDouble())
      .toList(),
  temperatureMin: (json['temperature_2m_min'] as List<dynamic>?)
      ?.map((e) => (e as num?)?.toDouble())
      .toList(),
  precipitationProbabilityMax:
      (json['precipitation_probability_max'] as List<dynamic>?)
          ?.map((e) => (e as num?)?.toInt())
          .toList(),
  sunrise: (json['sunrise'] as List<dynamic>?)
      ?.map((e) => e as String?)
      .toList(),
  sunset: (json['sunset'] as List<dynamic>?)?.map((e) => e as String?).toList(),
  uvIndexMax: (json['uv_index_max'] as List<dynamic>?)
      ?.map((e) => (e as num?)?.toDouble())
      .toList(),
  windSpeedMax: (json['wind_speed_10m_max'] as List<dynamic>?)
      ?.map((e) => (e as num?)?.toDouble())
      .toList(),
);

Map<String, dynamic> _$DailyDtoToJson(_DailyDto instance) => <String, dynamic>{
  'time': instance.time,
  'weather_code': instance.weatherCode,
  'temperature_2m_max': instance.temperatureMax,
  'temperature_2m_min': instance.temperatureMin,
  'precipitation_probability_max': instance.precipitationProbabilityMax,
  'sunrise': instance.sunrise,
  'sunset': instance.sunset,
  'uv_index_max': instance.uvIndexMax,
  'wind_speed_10m_max': instance.windSpeedMax,
};
