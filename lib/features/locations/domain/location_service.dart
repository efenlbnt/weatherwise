import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/weather/domain/location.dart';

abstract interface class LocationService {
  /// Runs the permission flow (asking when needed) and returns the device's
  /// position as a [Location] with [Location.currentLocationId]. Never throws.
  Future<Result<Location>> getCurrentLocation();
}
