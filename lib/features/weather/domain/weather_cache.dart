import 'package:weatherwise/features/weather/domain/location.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';

/// The last [WeatherBundle] of each location, kept for offline use.
abstract interface class WeatherCache {
  /// Completes with `null` when there is nothing usable stored for
  /// [location]. Never throws.
  Future<WeatherBundle?> read(Location location);

  /// Replaces what is stored for `bundle.location`. Never throws.
  Future<void> write(WeatherBundle bundle);
}
