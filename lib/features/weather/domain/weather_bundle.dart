import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weatherwise/features/weather/domain/current_weather.dart';
import 'package:weatherwise/features/weather/domain/daily_forecast.dart';
import 'package:weatherwise/features/weather/domain/hourly_forecast.dart';
import 'package:weatherwise/features/weather/domain/location.dart';

part 'weather_bundle.freezed.dart';
part 'weather_bundle.g.dart';

@freezed
abstract class WeatherBundle with _$WeatherBundle {
  const factory({
    required Location location,
    required CurrentWeather current,
    required List<HourlyForecast> hourly,
    required List<DailyForecast> daily,
    required DateTime fetchedAt,
  }) = _WeatherBundle;

  factory fromJson(Map<String, dynamic> json) => _$WeatherBundleFromJson(json);
}
