// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_forecast.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DailyForecast _$DailyForecastFromJson(Map<String, dynamic> json) =>
    _DailyForecast(
      date: DateTime.parse(json['date'] as String),
      condition: $enumDecode(
        _$WeatherConditionEnumMap,
        json['condition'],
        unknownValue: WeatherCondition.unknown,
      ),
      temperatureMax: (json['temperatureMax'] as num).toDouble(),
      temperatureMin: (json['temperatureMin'] as num).toDouble(),
      precipitationProbabilityMax: (json['precipitationProbabilityMax'] as num)
          .toInt(),
      sunrise: DateTime.parse(json['sunrise'] as String),
      sunset: DateTime.parse(json['sunset'] as String),
      uvIndexMax: (json['uvIndexMax'] as num).toDouble(),
      windSpeedMax: (json['windSpeedMax'] as num).toDouble(),
    );

Map<String, dynamic> _$DailyForecastToJson(_DailyForecast instance) =>
    <String, dynamic>{
      'date': instance.date.toIso8601String(),
      'condition': _$WeatherConditionEnumMap[instance.condition]!,
      'temperatureMax': instance.temperatureMax,
      'temperatureMin': instance.temperatureMin,
      'precipitationProbabilityMax': instance.precipitationProbabilityMax,
      'sunrise': instance.sunrise.toIso8601String(),
      'sunset': instance.sunset.toIso8601String(),
      'uvIndexMax': instance.uvIndexMax,
      'windSpeedMax': instance.windSpeedMax,
    };

const _$WeatherConditionEnumMap = {
  WeatherCondition.clear: 'clear',
  WeatherCondition.partlyCloudy: 'partlyCloudy',
  WeatherCondition.cloudy: 'cloudy',
  WeatherCondition.fog: 'fog',
  WeatherCondition.drizzle: 'drizzle',
  WeatherCondition.rain: 'rain',
  WeatherCondition.freezingRain: 'freezingRain',
  WeatherCondition.snow: 'snow',
  WeatherCondition.showers: 'showers',
  WeatherCondition.thunderstorm: 'thunderstorm',
  WeatherCondition.unknown: 'unknown',
};
