import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/weather/domain/location.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';

abstract interface class WeatherRepository {
  Future<Result<WeatherBundle>> getWeather(Location location);

  /// The last stored forecast of [location], or `null` when there is none.
  /// Never throws.
  Future<WeatherBundle?> getCachedWeather(Location location);

  /// A blank [query] yields an empty list.
  Future<Result<List<Location>>> searchLocations(
    String query, {
    String language = 'en',
  });
}
