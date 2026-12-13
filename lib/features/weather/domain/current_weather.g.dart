// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'current_weather.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CurrentWeather _$CurrentWeatherFromJson(Map<String, dynamic> json) =>
    _CurrentWeather(
      time: DateTime.parse(json['time'] as String),
      temperature: (json['temperature'] as num).toDouble(),
      apparentTemperature: (json['apparentTemperature'] as num).toDouble(),
      condition: $enumDecode(
        _$WeatherConditionEnumMap,
        json['condition'],
        unknownValue: WeatherCondition.unknown,
      ),
      isDay: json['isDay'] as bool,
      windSpeed: (json['windSpeed'] as num).toDouble(),
      windDirection: (json['windDirection'] as num).toInt(),
      humidity: (json['humidity'] as num).toInt(),
      precipitation: (json['precipitation'] as num).toDouble(),
      uvIndex: (json['uvIndex'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$CurrentWeatherToJson(_CurrentWeather instance) =>
    <String, dynamic>{
      'time': instance.time.toIso8601String(),
      'temperature': instance.temperature,
      'apparentTemperature': instance.apparentTemperature,
      'condition': _$WeatherConditionEnumMap[instance.condition]!,
      'isDay': instance.isDay,
      'windSpeed': instance.windSpeed,
      'windDirection': instance.windDirection,
      'humidity': instance.humidity,
      'precipitation': instance.precipitation,
      'uvIndex': instance.uvIndex,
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
