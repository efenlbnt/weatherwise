import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/locations/domain/location_service.dart';
import 'package:weatherwise/features/locations/domain/saved_locations_repository.dart';
import 'package:weatherwise/features/weather/domain/location.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';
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

/// Answers every search with [results] and records the queries.
class FakeWeatherRepository implements WeatherRepository {
  new({this.results = const []});

  final List<Location> results;
  final List<String> queries = [];

  @override
  Future<Result<WeatherBundle>> getWeather(Location location) =>
      throw UnimplementedError();

  @override
  Future<Result<List<Location>>> searchLocations(
    String query, {
    String language = 'en',
  }) async {
    queries.add(query);
    return Success(results);
  }
}
