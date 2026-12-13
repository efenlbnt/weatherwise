import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/app/app.dart';
import 'package:weatherwise/core/error/app_failure.dart';
import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/locations/data/locations_providers.dart';
import 'package:weatherwise/features/locations/domain/location_service.dart';
import 'package:weatherwise/features/locations/domain/saved_locations_repository.dart';
import 'package:weatherwise/features/outfit/data/outfit_providers.dart';
import 'package:weatherwise/features/settings/data/settings_providers.dart';
import 'package:weatherwise/features/weather/data/weather_providers.dart';
import 'package:weatherwise/features/weather/domain/location.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';
import 'package:weatherwise/features/weather/domain/weather_repository.dart';
import 'package:weatherwise/features/weather/presentation/background/weather_background.dart';
import 'package:weatherwise/features/weather/presentation/widgets/current_conditions.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/locations.dart';
import '../../../../helpers/weather.dart';

Future<void> _later(int milliseconds) =>
    Future<void>.delayed(Duration(milliseconds: milliseconds));

class _SlowLocationService implements LocationService {
  const new(this.delay);

  final int delay;

  @override
  Future<Result<Location>> getCurrentLocation() async {
    await _later(delay);
    return const Failure(LocationPermissionDeniedFailure());
  }
}

class _SlowSavedLocations implements SavedLocationsRepository {
  const new(this.delay);

  final int delay;

  @override
  Future<List<Location>> load() async {
    await _later(delay);
    return [izmir];
  }

  @override
  Future<void> save(List<Location> locations) async {}
}

class _SlowWeather implements WeatherRepository {
  const new({
    required this.bundle,
    required this.cacheDelay,
    required this.networkDelay,
  });

  final WeatherBundle bundle;

  /// `null`: nothing stored.
  final int? cacheDelay;
  final int networkDelay;

  @override
  Future<Result<WeatherBundle>> getWeather(Location location) async {
    await _later(networkDelay);
    return Success(bundle);
  }

  @override
  Future<WeatherBundle?> getCachedWeather(Location location) async {
    if (cacheDelay == null) return null;
    await _later(cacheDelay!);
    return bundle;
  }

  @override
  Future<Result<List<Location>>> searchLocations(
    String query, {
    String language = 'en',
  }) async => const Success([]);
}

/// Where the weather is on screen, the backdrop must have it too: the page
/// and the backdrop used to be fed by two separate subscriptions, and a web
/// load once left the page readable only over a plain surface.
void main() {
  const scenarios = <({int saved, int location, int? cache, int network})>[
    (saved: 0, location: 0, cache: null, network: 0),
    (saved: 0, location: 0, cache: 0, network: 100),
    (saved: 1, location: 30, cache: null, network: 15),
    (saved: 40, location: 1, cache: 25, network: 0),
    (saved: 40, location: 300, cache: 1, network: 15),
    (saved: 120, location: 100, cache: 80, network: 100),
    (saved: 120, location: 0, cache: null, network: 100),
  ];

  for (final scenario in scenarios) {
    for (final tickersOff in [false, true]) {
      testWidgets('$scenario, tickers off: $tickersOff', (tester) async {
        tester.view
          ..physicalSize = const Size(390, 844)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final enabled = ValueNotifier(!tickersOff);
        addTearDown(enabled.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              locationServiceProvider.overrideWithValue(
                _SlowLocationService(scenario.location),
              ),
              savedLocationsRepositoryProvider.overrideWithValue(
                _SlowSavedLocations(scenario.saved),
              ),
              sensitivityRepositoryProvider.overrideWithValue(
                FakeSensitivityRepository(),
              ),
              settingsRepositoryProvider.overrideWithValue(
                FakeSettingsRepository(),
              ),
              weatherRepositoryProvider.overrideWithValue(
                _SlowWeather(
                  bundle: weatherBundle(location: izmir),
                  cacheDelay: scenario.cache,
                  networkDelay: scenario.network,
                ),
              ),
            ],
            child: ValueListenableBuilder(
              valueListenable: enabled,
              builder: (context, on, child) =>
                  TickerMode(enabled: on, child: child!),
              child: const WeatherWiseApp(),
            ),
          ),
        );

        var sawWeather = false;
        for (var frame = 0; frame < 80; frame++) {
          await tester.pump(const Duration(milliseconds: 8));
          // The tickers come back once the answers are in.
          if (frame == 50) enabled.value = true;
          if (find.byType(CurrentConditions).evaluate().isEmpty) continue;
          sawWeather = true;
          final background = tester.widget<WeatherBackground>(
            find.byType(WeatherBackground),
          );
          expect(
            background.condition,
            isNotNull,
            reason: 'weather on screen, plain backdrop at frame $frame',
          );
        }
        expect(sawWeather, isTrue);
      });
    }
  }
}
