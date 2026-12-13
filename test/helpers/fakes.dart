import 'dart:async';

import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/locations/domain/location_service.dart';
import 'package:weatherwise/features/locations/domain/saved_locations_repository.dart';
import 'package:weatherwise/features/outfit/domain/sensitivity_repository.dart';
import 'package:weatherwise/features/outfit/domain/thermal_sensitivity.dart';
import 'package:weatherwise/features/settings/domain/app_settings.dart';
import 'package:weatherwise/features/settings/domain/settings_repository.dart';
import 'package:weatherwise/features/weather/domain/location.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';
import 'package:weatherwise/features/weather/domain/weather_cache.dart';
import 'package:weatherwise/features/weather/domain/weather_repository.dart';

class FakeLocationService implements LocationService {
  new(this.result);

  Result<Location> result;
  int calls = 0;

  @override
  Future<Result<Location>> getCurrentLocation() async {
    calls++;
    return result;
  }
}

/// Keeps the list in memory and records every [save].
class FakeSavedLocationsRepository implements SavedLocationsRepository {
  new([List<Location> stored = const []]) : stored = [...stored];

  List<Location> stored;
  final List<List<Location>> saves = [];

  /// When set, [save] throws it instead of storing.
  Exception? saveError;

  /// When set, [load] throws it.
  Exception? loadError;

  @override
  Future<List<Location>> load() async {
    if (loadError case final error?) throw error;
    return [...stored];
  }

  @override
  Future<void> save(List<Location> locations) async {
    saves.add([...locations]);
    if (saveError case final error?) throw error;
    stored = [...locations];
  }
}

/// Keeps the sensitivity in memory and records every [save].
class FakeSensitivityRepository implements SensitivityRepository {
  new([this.stored = ThermalSensitivity.neutral]);

  ThermalSensitivity stored;
  final List<ThermalSensitivity> saves = [];

  /// When set, [save] throws it instead of storing.
  Exception? saveError;

  /// When set, [load] throws it.
  Exception? loadError;

  @override
  Future<ThermalSensitivity> load() async {
    if (loadError case final error?) throw error;
    return stored;
  }

  @override
  Future<void> save(ThermalSensitivity sensitivity) async {
    saves.add(sensitivity);
    if (saveError case final error?) throw error;
    stored = sensitivity;
  }
}

/// Answers every search with [results] and records the queries.
///
/// [getWeather] hands out [weather] in order (a future stays pending until
/// the test completes it); once the queue is empty it asks [onGetWeather].
class FakeWeatherRepository implements WeatherRepository {
  new({
    this.results = const [],
    List<FutureOr<Result<WeatherBundle>>> weather = const [],
    this.onGetWeather,
    this.cached = const {},
  }) : weather = [...weather];

  final List<Location> results;
  final List<String> queries = [];

  final List<FutureOr<Result<WeatherBundle>>> weather;
  FutureOr<Result<WeatherBundle>> Function(Location location)? onGetWeather;

  /// What [getCachedWeather] answers, by location.
  final Map<Location, WeatherBundle> cached;

  /// The location of every [getWeather] call.
  final List<Location> weatherRequests = [];

  @override
  Future<Result<WeatherBundle>> getWeather(Location location) async {
    weatherRequests.add(location);
    if (weather.isNotEmpty) return await weather.removeAt(0);
    if (onGetWeather case final answer?) return await answer(location);
    throw StateError('No weather queued for ${location.name}');
  }

  @override
  Future<WeatherBundle?> getCachedWeather(Location location) async =>
      cached[location];

  @override
  Future<Result<List<Location>>> searchLocations(
    String query, {
    String language = 'en',
  }) async {
    queries.add(query);
    return Success(results);
  }
}

/// Keeps the bundles in memory, by location id.
class FakeWeatherCache implements WeatherCache {
  new();

  final Map<int, WeatherBundle> stored = {};

  @override
  Future<WeatherBundle?> read(Location location) async => stored[location.id];

  @override
  Future<void> write(WeatherBundle bundle) async {
    stored[bundle.location.id] = bundle;
  }
}

/// Keeps the settings in memory and records every [save].
class FakeSettingsRepository implements SettingsRepository {
  new([this.stored = const AppSettings()]);

  AppSettings stored;
  final List<AppSettings> saves = [];

  /// When set, [save] throws it instead of storing.
  Exception? saveError;

  /// When set, [load] throws it.
  Exception? loadError;

  @override
  Future<AppSettings> load() async {
    if (loadError case final error?) throw error;
    return stored;
  }

  @override
  Future<void> save(AppSettings settings) async {
    saves.add(settings);
    if (saveError case final error?) throw error;
    stored = settings;
  }
}
