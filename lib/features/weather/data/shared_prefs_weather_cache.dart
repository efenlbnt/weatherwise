import 'dart:convert';
import 'dart:developer';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:weatherwise/features/weather/domain/location.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';
import 'package:weatherwise/features/weather/domain/weather_cache.dart';

/// Stores one JSON-encoded bundle per location under `weather_cache_<id>`.
///
/// The cache is reproducible data, so every failure is logged and answered
/// as "nothing cached" instead of being thrown.
class SharedPrefsWeatherCache implements WeatherCache {
  new(this._prefs);

  final SharedPreferencesAsync _prefs;

  /// How far (in degrees, about 10 km) the current position may have moved
  /// for a stored forecast to still count as its own.
  static const _samePlaceTolerance = 0.1;

  static String _key(Location location) => 'weather_cache_${location.id}';

  static bool _isSamePlace(Location stored, Location wanted) =>
      (stored.latitude - wanted.latitude).abs() < _samePlaceTolerance &&
      (stored.longitude - wanted.longitude).abs() < _samePlaceTolerance;

  @override
  Future<WeatherBundle?> read(Location location) async {
    try {
      final raw = await _prefs.getString(_key(location));
      if (raw == null) return null;
      final bundle = WeatherBundle.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      // The key comes from the id, but the current position (id 0) moves:
      // a record of another place must not be shown for it.
      return _isSamePlace(bundle.location, location) ? bundle : null;
    } on Object catch (error, stackTrace) {
      log(
        'Weather cache could not be read',
        name: 'SharedPrefsWeatherCache',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  @override
  Future<void> write(WeatherBundle bundle) async {
    try {
      await _prefs.setString(
        _key(bundle.location),
        jsonEncode(bundle.toJson()),
      );
    } on Object catch (error, stackTrace) {
      log(
        'Weather cache could not be written',
        name: 'SharedPrefsWeatherCache',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
