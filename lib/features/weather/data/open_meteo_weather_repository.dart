import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:weatherwise/core/error/app_failure.dart';
import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/weather/data/weather_api.dart';
import 'package:weatherwise/features/weather/data/weather_mappers.dart';
import 'package:weatherwise/features/weather/domain/location.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';
import 'package:weatherwise/features/weather/domain/weather_repository.dart';

class OpenMeteoWeatherRepository implements WeatherRepository {
  new(this._api, {this._now = DateTime.now});

  final WeatherApi _api;
  final DateTime Function() _now;

  @override
  Future<Result<WeatherBundle>> getWeather(Location location) {
    return _guard(() async {
      final dto = await _api.fetchForecast(
        latitude: location.latitude,
        longitude: location.longitude,
      );
      return dto.toDomain(location: location, fetchedAt: _now());
    });
  }

  @override
  Future<Result<List<Location>>> searchLocations(
    String query, {
    String language = 'en',
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const Success([]);
    return await _guard(() async {
      final dto = await _api.searchLocations(trimmed, language: language);
      return dto.toDomain();
    });
  }
}

/// Runs [body] and turns anything it throws into a [Failure].
Future<Result<T>> _guard<T>(Future<T> Function() body) async {
  try {
    return Success(await body());
  } on Object catch (error, stackTrace) {
    log(
      'Weather request failed',
      name: 'OpenMeteoWeatherRepository',
      error: error,
      stackTrace: stackTrace,
    );
    return Failure(_toFailure(error));
  }
}

AppFailure _toFailure(Object error) => switch (error) {
  DioException(
    type: DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.connectionError,
  ) =>
    const NetworkFailure(),
  DioException(type: DioExceptionType.badResponse) => const ServerFailure(),
  // Dio wraps a body it could not decode as the expected JSON type.
  DioException(error: FormatException() || TypeError()) =>
    const ParsingFailure(),
  FormatException() || TypeError() => const ParsingFailure(),
  _ => const UnknownFailure(),
};
