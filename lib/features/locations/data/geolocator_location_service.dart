import 'dart:developer';

import 'package:geolocator/geolocator.dart';
import 'package:weatherwise/core/error/app_failure.dart';
import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/locations/domain/location_service.dart';
import 'package:weatherwise/features/weather/domain/location.dart';

class GeolocatorLocationService implements LocationService {
  new({GeolocatorPlatform? geolocator})
    : _geolocator = geolocator ?? GeolocatorPlatform.instance;

  final GeolocatorPlatform _geolocator;

  static const _timeout = Duration(seconds: 15);

  @override
  Future<Result<Location>> getCurrentLocation() async {
    try {
      // Always true on the web, which has no separate location service.
      if (!await _geolocator.isLocationServiceEnabled()) {
        return const Failure(LocationServiceDisabledFailure());
      }

      var permission = await _geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await _geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        return const Failure(LocationPermissionDeniedFailure());
      }
      if (permission == LocationPermission.deniedForever) {
        return const Failure(LocationPermissionDeniedForeverFailure());
      }

      // City-level accuracy is enough. The timeout is applied here rather than
      // through `LocationSettings.timeLimit`, which geolocator_web 4.2.0 hands
      // to the browser in the wrong unit.
      final position = await _geolocator
          .getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.medium,
            ),
          )
          .timeout(_timeout);
      return Success(
        Location(
          id: Location.currentLocationId,
          name: '',
          latitude: position.latitude,
          longitude: position.longitude,
        ),
      );
    } on Object catch (error, stackTrace) {
      log(
        'Getting the current location failed',
        name: 'GeolocatorLocationService',
        error: error,
        stackTrace: stackTrace,
      );
      return Failure(_toFailure(error));
    }
  }
}

// The permission or the service can still be lost after the checks above, and
// browsers without the Permissions API only reveal a refusal at this point.
AppFailure _toFailure(Object error) => switch (error) {
  PermissionDeniedException() => const LocationPermissionDeniedFailure(),
  LocationServiceDisabledException() => const LocationServiceDisabledFailure(),
  _ => const UnknownFailure(),
};
