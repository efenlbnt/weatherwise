import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:weatherwise/core/error/app_failure.dart';
import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/weather/data/weather_api.dart';
import 'package:weatherwise/features/weather/data/weather_mappers.dart';
import 'package:weatherwise/features/weather/domain/location.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';
import 'package:weatherwise/features/weather/domain/weather_cache.dart';
import 'package:weatherwise/features/weather/domain/weather_repository.dart';

class OpenMeteoWeatherRepository implements WeatherRepository {
  new(this._api, this._cache, {this._now = DateTime.now});

  final WeatherApi _api;
  final WeatherCache _cache;
  final DateTime Function() _now;

  @override
  Future<Result<WeatherBundle>> getWeather(Location location) async {
    final result = await _guard(() async {
      final dto = await _api.fetchForecast(
        latitude: location.latitude,
        longitude: location.longitude,
      );
      return dto.toDomain(location: location, fetchedAt: _now().toUtc());
    });
    if (result case Success(:final value)) await _cache.write(value);
    return result;
  }

  /// The stored forecast, or `null` when there is none or it is out of date.
  ///
  /// It only counts for the day it describes. The place's current time is
  /// `current.time` plus the real time elapsed since `fetchedAt`; when that
  /// is on another calendar day (both are UTC-flagged wall-clock times), or
  /// the elapsed time is negative (the clock was set back), the stored
  /// "today" would be shown for a day it is not, so nothing is returned.
  @override
  Future<WeatherBundle?> getCachedWeather(Location location) async {
    final cached = await _cache.read(location);
    if (cached == null) return null;
    final elapsed = _now().toUtc().difference(cached.fetchedAt.toUtc());
    if (elapsed.isNegative) return null;
    final stored = cached.current.time;
    final placeNow = stored.add(elapsed);
    final isSameDay =
        placeNow.year == stored.year &&
        placeNow.month == stored.month &&
        placeNow.day == stored.day;
    return isSameDay ? cached : null;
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
