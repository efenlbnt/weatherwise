// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weather_bundle.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WeatherBundle _$WeatherBundleFromJson(Map<String, dynamic> json) =>
    _WeatherBundle(
      location: Location.fromJson(json['location'] as Map<String, dynamic>),
      current: CurrentWeather.fromJson(json['current'] as Map<String, dynamic>),
      hourly: (json['hourly'] as List<dynamic>)
          .map((e) => HourlyForecast.fromJson(e as Map<String, dynamic>))
          .toList(),
      daily: (json['daily'] as List<dynamic>)
          .map((e) => DailyForecast.fromJson(e as Map<String, dynamic>))
          .toList(),
      fetchedAt: DateTime.parse(json['fetchedAt'] as String),
    );

Map<String, dynamic> _$WeatherBundleToJson(_WeatherBundle instance) =>
    <String, dynamic>{
      'location': instance.location,
      'current': instance.current,
      'hourly': instance.hourly,
      'daily': instance.daily,
      'fetchedAt': instance.fetchedAt.toIso8601String(),
    };
