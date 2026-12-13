import 'package:weatherwise/features/weather/data/dto/forecast_dto.dart';
import 'package:weatherwise/features/weather/data/dto/geocoding_dto.dart';
import 'package:weatherwise/features/weather/domain/current_weather.dart';
import 'package:weatherwise/features/weather/domain/daily_forecast.dart';
import 'package:weatherwise/features/weather/domain/hourly_forecast.dart';
import 'package:weatherwise/features/weather/domain/location.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';

extension ForecastDtoMapper on ForecastDto {
  /// Throws a [FormatException] when a required field is missing or the
  /// parallel arrays disagree in length.
  WeatherBundle toDomain({
    required Location location,
    required DateTime fetchedAt,
  }) {
    return WeatherBundle(
      location: location,
      current: _require(current, 'current')._toDomain(),
      hourly: _require(hourly, 'hourly')._toDomain(),
      daily: _require(daily, 'daily')._toDomain(),
      fetchedAt: fetchedAt,
    );
  }
}

extension GeocodingResponseDtoMapper on GeocodingResponseDto {
  /// Throws a [FormatException] when a result lacks a required field.
  List<Location> toDomain() => [
    for (final result in results)
      Location(
        id: _require(result.id, 'results.id'),
        name: _require(result.name, 'results.name'),
        latitude: _require(result.latitude, 'results.latitude'),
        longitude: _require(result.longitude, 'results.longitude'),
        country: result.country,
        admin1: result.admin1,
        timezone: result.timezone,
      ),
  ];
}

extension on CurrentDto {
  CurrentWeather _toDomain() => CurrentWeather(
    time: _wallClock(_require(time, 'current.time')),
    temperature: _require(temperature, 'current.temperature_2m'),
    apparentTemperature: _require(
      apparentTemperature,
      'current.apparent_temperature',
    ),
    condition: WeatherCondition.fromWmoCode(
      _require(weatherCode, 'current.weather_code'),
    ),
    isDay: _require(isDay, 'current.is_day') == 1,
    windSpeed: _require(windSpeed, 'current.wind_speed_10m'),
    windDirection: _require(windDirection, 'current.wind_direction_10m'),
    humidity: _require(humidity, 'current.relative_humidity_2m'),
    precipitation: _require(precipitation, 'current.precipitation'),
    uvIndex: uvIndex,
  );
}

extension on HourlyDto {
  List<HourlyForecast> _toDomain() {
    final time = _require(this.time, 'hourly.time');
    final length = time.length;
    final temperature = _column(
      this.temperature,
      'hourly.temperature_2m',
      length,
    );
    final apparentTemperature = _column(
      this.apparentTemperature,
      'hourly.apparent_temperature',
      length,
    );
    final precipitationProbability = _column(
      this.precipitationProbability,
      'hourly.precipitation_probability',
      length,
    );
    final weatherCode = _column(
      this.weatherCode,
      'hourly.weather_code',
      length,
    );
    final windSpeed = _column(this.windSpeed, 'hourly.wind_speed_10m', length);
    final uvIndex = _column(this.uvIndex, 'hourly.uv_index', length);
    final isDay = _column(this.isDay, 'hourly.is_day', length);

    return [
      for (var i = 0; i < length; i++)
        HourlyForecast(
          time: _wallClock(_require(time[i], 'hourly.time')),
          temperature: _require(temperature[i], 'hourly.temperature_2m'),
          apparentTemperature: _require(
            apparentTemperature[i],
            'hourly.apparent_temperature',
          ),
          precipitationProbability: precipitationProbability[i] ?? 0,
          condition: WeatherCondition.fromWmoCode(
            _require(weatherCode[i], 'hourly.weather_code'),
          ),
          windSpeed: _require(windSpeed[i], 'hourly.wind_speed_10m'),
          uvIndex: uvIndex[i] ?? 0,
          isDay: _require(isDay[i], 'hourly.is_day') == 1,
        ),
    ];
  }
}

extension on DailyDto {
  List<DailyForecast> _toDomain() {
    final time = _require(this.time, 'daily.time');
    final length = time.length;
    final weatherCode = _column(this.weatherCode, 'daily.weather_code', length);
    final temperatureMax = _column(
      this.temperatureMax,
      'daily.temperature_2m_max',
      length,
    );
    final temperatureMin = _column(
      this.temperatureMin,
      'daily.temperature_2m_min',
      length,
    );
    final precipitationProbabilityMax = _column(
      this.precipitationProbabilityMax,
      'daily.precipitation_probability_max',
      length,
    );
    final sunrise = _column(this.sunrise, 'daily.sunrise', length);
    final sunset = _column(this.sunset, 'daily.sunset', length);
    final uvIndexMax = _column(this.uvIndexMax, 'daily.uv_index_max', length);
    final windSpeedMax = _column(
      this.windSpeedMax,
      'daily.wind_speed_10m_max',
      length,
    );

    return [
      for (var i = 0; i < length; i++)
        DailyForecast(
          date: _wallClock(_require(time[i], 'daily.time')),
          condition: WeatherCondition.fromWmoCode(
            _require(weatherCode[i], 'daily.weather_code'),
          ),
          temperatureMax: _require(
            temperatureMax[i],
            'daily.temperature_2m_max',
          ),
          temperatureMin: _require(
            temperatureMin[i],
            'daily.temperature_2m_min',
          ),
          precipitationProbabilityMax: precipitationProbabilityMax[i] ?? 0,
          sunrise: _wallClock(_require(sunrise[i], 'daily.sunrise')),
          sunset: _wallClock(_require(sunset[i], 'daily.sunset')),
          uvIndexMax: uvIndexMax[i] ?? 0,
          windSpeedMax: _require(windSpeedMax[i], 'daily.wind_speed_10m_max'),
        ),
    ];
  }
}

/// Open-Meteo returns the location's wall-clock time without an offset. It is
/// kept as a UTC-flagged value so the device's own time zone (and its DST
/// gaps) can never shift it; do not call `toLocal()` on these values.
DateTime _wallClock(String value) =>
    DateTime.parse(value.contains('T') ? '${value}Z' : '${value}T00:00Z');

T _require<T extends Object>(T? value, String field) {
  if (value == null) throw FormatException('Missing required field: $field');
  return value;
}

/// A parallel array that must be present and as long as the `time` array.
List<T> _column<T>(List<T>? values, String field, int length) {
  final column = _require(values, field);
  if (column.length != length) {
    throw FormatException(
      'Expected $length values for $field, got ${column.length}',
    );
  }
  return column;
}
