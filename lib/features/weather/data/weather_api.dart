import 'package:dio/dio.dart';
import 'package:weatherwise/features/weather/data/dto/forecast_dto.dart';
import 'package:weatherwise/features/weather/data/dto/geocoding_dto.dart';

/// Thin client for the Open-Meteo forecast and geocoding endpoints.
///
/// Units are the API defaults: °C and km/h.
class WeatherApi {
  new(this._dio);

  final Dio _dio;

  static const _forecastUrl = 'https://api.open-meteo.com/v1/forecast';
  static const _geocodingUrl = 'https://geocoding-api.open-meteo.com/v1/search';

  Future<ForecastDto> fetchForecast({
    required double latitude,
    required double longitude,
  }) async {
    final json = await _get(_forecastUrl, {
      'latitude': latitude,
      'longitude': longitude,
      'current':
          'temperature_2m,apparent_temperature,weather_code,is_day,'
          'wind_speed_10m,wind_direction_10m,relative_humidity_2m,'
          'precipitation,uv_index',
      'hourly':
          'temperature_2m,apparent_temperature,precipitation_probability,'
          'weather_code,wind_speed_10m,uv_index,is_day',
      'daily':
          'weather_code,temperature_2m_max,temperature_2m_min,'
          'precipitation_probability_max,sunrise,sunset,uv_index_max,'
          'wind_speed_10m_max',
      'timezone': 'auto',
      'forecast_hours': 48,
      'forecast_days': 7,
    });
    return ForecastDto.fromJson(json);
  }

  Future<GeocodingResponseDto> searchLocations(
    String query, {
    String language = 'en',
  }) async {
    final json = await _get(_geocodingUrl, {
      'name': query,
      'count': 10,
      'language': language,
      'format': 'json',
    });
    return GeocodingResponseDto.fromJson(json);
  }

  Future<Map<String, dynamic>> _get(
    String url,
    Map<String, dynamic> queryParameters,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      url,
      queryParameters: queryParameters,
    );
    final data = response.data;
    if (data == null) throw const FormatException('Empty response body');
    return data;
  }
}
