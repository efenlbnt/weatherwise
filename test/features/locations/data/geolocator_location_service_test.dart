import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:weatherwise/core/error/app_failure.dart';
import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/locations/data/geolocator_location_service.dart';
import 'package:weatherwise/features/weather/domain/location.dart';

/// Extends (rather than implements) the platform class so the
/// platform-interface token check passes.
class _FakeGeolocator extends GeolocatorPlatform {
  bool serviceEnabled = true;
  LocationPermission permission = LocationPermission.whileInUse;
  LocationPermission permissionAfterRequest = LocationPermission.whileInUse;
  Future<Position> Function() position = () async => _position;

  int requestPermissionCalls = 0;
  int getCurrentPositionCalls = 0;

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationPermission> requestPermission() async {
    requestPermissionCalls++;
    return permissionAfterRequest;
  }

  @override
  Future<Position> getCurrentPosition({LocationSettings? locationSettings}) {
    getCurrentPositionCalls++;
    return position();
  }
}

final _position = Position(
  latitude: 41.01384,
  longitude: 28.94966,
  timestamp: DateTime.utc(2026, 12, 13, 17, 30),
  accuracy: 100,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

Matcher _isFailure<T extends AppFailure>() =>
    isA<Failure<Location>>().having((f) => f.failure, 'failure', isA<T>());

void main() {
  late _FakeGeolocator geolocator;
  late GeolocatorLocationService service;

  setUp(() {
    geolocator = _FakeGeolocator();
    service = GeolocatorLocationService(geolocator: geolocator);
  });

  test('returns the position as the current location', () async {
    final result = await service.getCurrentLocation();

    final location = (result as Success<Location>).value;
    expect(location.isCurrent, isTrue);
    expect(location.id, Location.currentLocationId);
    expect(location.latitude, 41.01384);
    expect(location.longitude, 28.94966);
    expect(geolocator.requestPermissionCalls, 0);
  });

  test('fails without asking for permission when the location service is '
      'disabled', () async {
    geolocator.serviceEnabled = false;

    final result = await service.getCurrentLocation();

    expect(result, _isFailure<LocationServiceDisabledFailure>());
    expect(geolocator.requestPermissionCalls, 0);
    expect(geolocator.getCurrentPositionCalls, 0);
  });

  group('permission', () {
    test('is requested when denied and the position is read once it is '
        'granted', () async {
      geolocator
        ..permission = LocationPermission.denied
        ..permissionAfterRequest = LocationPermission.whileInUse;

      final result = await service.getCurrentLocation();

      expect(result, isA<Success<Location>>());
      expect(geolocator.requestPermissionCalls, 1);
      expect(geolocator.getCurrentPositionCalls, 1);
    });

    test('denied again after the request is a denied failure', () async {
      geolocator
        ..permission = LocationPermission.denied
        ..permissionAfterRequest = LocationPermission.denied;

      final result = await service.getCurrentLocation();

      expect(result, _isFailure<LocationPermissionDeniedFailure>());
      expect(geolocator.requestPermissionCalls, 1);
      expect(geolocator.getCurrentPositionCalls, 0);
    });

    test('denied forever by the request is a denied-forever failure', () async {
      geolocator
        ..permission = LocationPermission.denied
        ..permissionAfterRequest = LocationPermission.deniedForever;

      final result = await service.getCurrentLocation();

      expect(result, _isFailure<LocationPermissionDeniedForeverFailure>());
      expect(geolocator.getCurrentPositionCalls, 0);
    });

    test('already denied forever fails without asking again', () async {
      geolocator.permission = LocationPermission.deniedForever;

      final result = await service.getCurrentLocation();

      expect(result, _isFailure<LocationPermissionDeniedForeverFailure>());
      expect(geolocator.requestPermissionCalls, 0);
      expect(geolocator.getCurrentPositionCalls, 0);
    });
  });

  group('reading the position', () {
    test('maps a late permission refusal to a denied failure', () async {
      geolocator.position = () async =>
          throw const PermissionDeniedException('denied');

      expect(
        await service.getCurrentLocation(),
        _isFailure<LocationPermissionDeniedFailure>(),
      );
    });

    test(
      'maps a late service shutdown to a service-disabled failure',
      () async {
        geolocator.position = () async =>
            throw const LocationServiceDisabledException();

        expect(
          await service.getCurrentLocation(),
          _isFailure<LocationServiceDisabledFailure>(),
        );
      },
    );

    test('maps any other error to an unknown failure', () async {
      geolocator.position = () async => throw Exception('no fix');

      expect(await service.getCurrentLocation(), _isFailure<UnknownFailure>());
    });

    test('maps an error thrown by the permission check to an unknown '
        'failure', () async {
      final service = GeolocatorLocationService(
        geolocator: _ThrowingGeolocator(),
      );

      expect(await service.getCurrentLocation(), _isFailure<UnknownFailure>());
    });

    // testWidgets only for its fake clock: the 15 s timeout elapses instantly.
    testWidgets('gives up with an unknown failure when the position never '
        'arrives', (tester) async {
      geolocator.position = () => Completer<Position>().future;

      Result<Location>? result;
      unawaited(service.getCurrentLocation().then((r) => result = r));

      await tester.pump(const Duration(seconds: 14));
      expect(result, isNull);

      await tester.pump(const Duration(seconds: 2));
      expect(result, _isFailure<UnknownFailure>());
    });
  });
}

class _ThrowingGeolocator extends GeolocatorPlatform {
  @override
  Future<bool> isLocationServiceEnabled() async => true;

  @override
  Future<LocationPermission> checkPermission() async =>
      throw Exception('platform error');
}
