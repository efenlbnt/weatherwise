import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/app/app.dart';
import 'package:weatherwise/core/error/app_failure.dart';
import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/locations/data/locations_providers.dart';
import 'package:weatherwise/features/locations/domain/location_service.dart';
import 'package:weatherwise/features/locations/presentation/locations_controller.dart';
import 'package:weatherwise/features/outfit/data/outfit_providers.dart';
import 'package:weatherwise/features/settings/data/settings_providers.dart';
import 'package:weatherwise/features/settings/presentation/settings_page.dart';
import 'package:weatherwise/features/weather/data/weather_providers.dart';
import 'package:weatherwise/features/weather/domain/location.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';
import 'package:weatherwise/features/weather/presentation/home_page.dart';
import 'package:weatherwise/features/weather/presentation/widgets/current_conditions.dart';
import 'package:weatherwise/features/weather/presentation/widgets/hourly_forecast_section.dart';
import 'package:weatherwise/features/weather/presentation/widgets/last_updated_indicator.dart';
import 'package:weatherwise/features/weather/presentation/widgets/weather_error_view.dart';
import 'package:weatherwise/features/weather/presentation/widgets/weather_skeleton.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/locations.dart';
import '../../../helpers/weather.dart';

const _phone = Size(390, 844);
const _wide = Size(1280, 800);

const _network = Failure<WeatherBundle>(NetworkFailure());

/// A position request that is never answered (an ignored permission prompt).
class _PendingLocationService implements LocationService {
  @override
  Future<Result<Location>> getCurrentLocation() =>
      Completer<Result<Location>>().future;
}

/// A weather request that is never answered.
Future<Result<WeatherBundle>> _never() =>
    Completer<Result<WeatherBundle>>().future;

void main() {
  /// Starts the app on its home screen, over fakes. Without a [position]
  /// the location permission is denied, so only [saved] cities show.
  Future<ProviderContainer> pumpHome(
    WidgetTester tester, {
    required FakeWeatherRepository weather,
    List<Location> saved = const [],
    LocationService? position,
    Size size = _phone,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // Looping weather icons would keep `pumpAndSettle` from settling.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          locationServiceProvider.overrideWithValue(
            position ??
                FakeLocationService(
                  const Failure(LocationPermissionDeniedFailure()),
                ),
          ),
          savedLocationsRepositoryProvider.overrideWithValue(
            FakeSavedLocationsRepository(saved),
          ),
          sensitivityRepositoryProvider.overrideWithValue(
            FakeSensitivityRepository(),
          ),
          settingsRepositoryProvider.overrideWithValue(
            FakeSettingsRepository(),
          ),
          weatherRepositoryProvider.overrideWithValue(weather),
        ],
        child: const WeatherWiseApp(),
      ),
    );
    // Locations load, then the weather request goes out.
    await tester.pump();
    await tester.pump();
    return ProviderScope.containerOf(tester.element(find.byType(HomePage)));
  }

  /// What is on the page in view, not on a neighbor kept alive off screen.
  Finder onScreen(String text) => find.text(text).hitTestable();

  group('loading', () {
    testWidgets('shows the skeleton until the weather arrives', (tester) async {
      final pending = Completer<Result<WeatherBundle>>();
      final weather = FakeWeatherRepository(weather: [pending.future]);
      await pumpHome(tester, weather: weather, saved: [istanbul]);

      expect(find.byType(WeatherSkeleton), findsOneWidget);
      expect(find.byType(CurrentConditions), findsNothing);
      expect(weather.weatherRequests, [istanbul]);

      pending.complete(Success(weatherBundleAt(21)));
      await tester.pumpAndSettle();

      expect(find.byType(WeatherSkeleton), findsNothing);
      expect(find.text('21°'), findsOneWidget);
    });

    for (final size in [_phone, _wide]) {
      testWidgets('fits ${size.width.round()}×${size.height.round()}', (
        tester,
      ) async {
        await pumpHome(
          tester,
          weather: FakeWeatherRepository(weather: [_never()]),
          saved: [istanbul],
          size: size,
        );
        await tester.pump(const Duration(milliseconds: 500));

        expect(tester.takeException(), isNull);
        expect(find.byType(WeatherSkeleton), findsOneWidget);
      });
    }
  });

  group('data', () {
    testWidgets('shows the temperature and the name of the city', (
      tester,
    ) async {
      await pumpHome(
        tester,
        weather: FakeWeatherRepository(weather: [Success(weatherBundleAt(21))]),
        saved: [istanbul],
      );
      await tester.pumpAndSettle();

      expect(find.text('21°'), findsOneWidget);
      expect(find.text('Istanbul'), findsOneWidget);
      expect(find.text('Feels like 1°'), findsOneWidget);
      expect(find.text('Hourly forecast'), findsOneWidget);
      expect(find.text('Daily forecast'), findsOneWidget);
      expect(find.text('Wind'), findsOneWidget);
    });

    testWidgets("the device's position is called the current location", (
      tester,
    ) async {
      final weather = FakeWeatherRepository(
        weather: [Success(weatherBundleAt(21, location: devicePosition))],
      );
      await pumpHome(
        tester,
        weather: weather,
        position: FakeLocationService(const Success(devicePosition)),
      );
      await tester.pumpAndSettle();

      expect(weather.weatherRequests, [devicePosition]);
      expect(find.text('Current location'), findsOneWidget);
      expect(find.text('21°'), findsOneWidget);
    });

    testWidgets('fits a phone in a single column', (tester) async {
      await pumpHome(
        tester,
        weather: FakeWeatherRepository(weather: [Success(weatherBundle())]),
        saved: [istanbul],
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final current = tester.getRect(find.byType(CurrentConditions));
      final hourly = tester.getRect(find.byType(HourlyForecastSection));
      expect(hourly.top, greaterThanOrEqualTo(current.bottom));
    });

    testWidgets('fits a wide screen in two columns', (tester) async {
      await pumpHome(
        tester,
        weather: FakeWeatherRepository(weather: [Success(weatherBundle())]),
        saved: [istanbul],
        size: _wide,
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final current = tester.getRect(find.byType(CurrentConditions));
      final hourly = tester.getRect(find.byType(HourlyForecastSection));
      expect(hourly.left, greaterThanOrEqualTo(current.right));
      expect(hourly.top, lessThan(current.bottom));
    });
  });

  group('error', () {
    testWidgets('shows the error view; "try again" fetches again and shows '
        'the weather', (tester) async {
      final weather = FakeWeatherRepository(
        weather: [_network, Success(weatherBundleAt(21))],
      );
      await pumpHome(tester, weather: weather, saved: [istanbul]);
      await tester.pumpAndSettle();

      expect(find.byType(WeatherErrorView), findsOneWidget);
      expect(find.text("Couldn't load the weather"), findsOneWidget);
      expect(
        find.text('Check your internet connection and try again.'),
        findsOneWidget,
      );
      expect(find.byType(CurrentConditions), findsNothing);
      expect(weather.weatherRequests, hasLength(1));

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(weather.weatherRequests, [istanbul, istanbul]);
      expect(find.byType(WeatherErrorView), findsNothing);
      expect(find.text('21°'), findsOneWidget);
      expect(find.text('Istanbul'), findsOneWidget);
    });

    testWidgets('"try again" that fails too shows the error again', (
      tester,
    ) async {
      final weather = FakeWeatherRepository(
        weather: [_network, const Failure(ServerFailure())],
      );
      await pumpHome(tester, weather: weather, saved: [istanbul]);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(weather.weatherRequests, hasLength(2));
      expect(find.byType(WeatherErrorView), findsOneWidget);
      expect(
        find.text(
          "The weather service isn't responding. Please try again later.",
        ),
        findsOneWidget,
      );
    });

    for (final size in [_phone, _wide]) {
      testWidgets('fits ${size.width.round()}×${size.height.round()}', (
        tester,
      ) async {
        await pumpHome(
          tester,
          weather: FakeWeatherRepository(weather: [_network]),
          saved: [istanbul],
          size: size,
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(WeatherErrorView), findsOneWidget);
      });
    }
  });

  group('no location', () {
    testWidgets('points to adding a city', (tester) async {
      final weather = FakeWeatherRepository();
      await pumpHome(tester, weather: weather);
      await tester.pumpAndSettle();

      expect(find.text('No location yet'), findsOneWidget);
      expect(find.text('Add a city to see its weather.'), findsOneWidget);
      expect(weather.weatherRequests, isEmpty);

      await tester.tap(find.text('Add city'));
      await tester.pumpAndSettle();

      expect(find.text('Search for a city'), findsOneWidget);
    });

    testWidgets('a city can be added while the position is still awaited', (
      tester,
    ) async {
      await pumpHome(
        tester,
        weather: FakeWeatherRepository(),
        position: _PendingLocationService(),
      );
      await tester.pump(const Duration(seconds: 30));

      expect(find.text('Finding your location…'), findsOneWidget);
      expect(find.text('No location yet'), findsNothing);
      expect(find.text('Add city'), findsOneWidget);

      await tester.tap(find.text('Add city'));
      await tester.pumpAndSettle();

      expect(find.text('Search for a city'), findsOneWidget);
    });

    testWidgets('a saved city shows while the position is still awaited', (
      tester,
    ) async {
      await pumpHome(
        tester,
        weather: FakeWeatherRepository(weather: [Success(weatherBundleAt(21))]),
        saved: [istanbul],
        position: _PendingLocationService(),
      );
      await tester.pumpAndSettle();

      expect(find.text('Finding your location…'), findsNothing);
      expect(find.text('Istanbul'), findsOneWidget);
      expect(find.text('21°'), findsOneWidget);
    });
  });

  group('settings action', () {
    testWidgets('opens the settings, also without a location', (tester) async {
      await pumpHome(tester, weather: FakeWeatherRepository());
      await tester.pumpAndSettle();
      expect(find.text('No location yet'), findsOneWidget);

      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();

      expect(find.byType(SettingsPage), findsOneWidget);
    });
  });

  group('several cities', () {
    FakeWeatherRepository twoCities() => FakeWeatherRepository(
      onGetWeather: (location) => Success(
        weatherBundleAt(location == ankara ? 30 : 21, location: location),
      ),
    );

    testWidgets('a swipe shows the next city and selects it', (tester) async {
      final container = await pumpHome(
        tester,
        weather: twoCities(),
        saved: [istanbul, ankara],
      );
      await tester.pumpAndSettle();

      expect(onScreen('Istanbul'), findsOneWidget);
      expect(onScreen('21°'), findsOneWidget);
      expect(onScreen('Ankara'), findsNothing);
      expect(container.read(selectedLocationProvider), istanbul);
      expect(find.bySemanticsLabel('Location 1 of 2'), findsOneWidget);

      // From the conditions: the hourly forecast scrolls sideways itself.
      await tester.drag(find.text('Istanbul'), const Offset(-300, 0));
      await tester.pumpAndSettle();

      expect(onScreen('Ankara'), findsOneWidget);
      expect(onScreen('30°'), findsOneWidget);
      expect(onScreen('Istanbul'), findsNothing);
      expect(container.read(selectedLocationProvider), ankara);
      expect(find.bySemanticsLabel('Location 2 of 2'), findsOneWidget);

      await tester.drag(find.text('Ankara'), const Offset(300, 0));
      await tester.pumpAndSettle();

      expect(onScreen('Istanbul'), findsOneWidget);
      expect(container.read(selectedLocationProvider), istanbul);
    });

    testWidgets('selecting a city elsewhere moves the page to it', (
      tester,
    ) async {
      final container = await pumpHome(
        tester,
        weather: twoCities(),
        saved: [istanbul, ankara],
      );
      await tester.pumpAndSettle();

      container.read(selectedLocationProvider.notifier).select(ankara);
      await tester.pumpAndSettle();

      expect(onScreen('Ankara'), findsOneWidget);
      expect(onScreen('Istanbul'), findsNothing);
    });

    testWidgets('a tap on a dot shows its city and selects it', (tester) async {
      final container = await pumpHome(
        tester,
        weather: twoCities(),
        saved: [istanbul, ankara],
      );
      await tester.pumpAndSettle();

      final dot = find.bySemanticsLabel('Show Ankara');
      expect(tester.getSize(dot).shortestSide, greaterThanOrEqualTo(40));

      await tester.tap(dot);
      await tester.pumpAndSettle();

      expect(onScreen('Ankara'), findsOneWidget);
      expect(onScreen('30°'), findsOneWidget);
      expect(onScreen('Istanbul'), findsNothing);
      expect(container.read(selectedLocationProvider), ankara);
      expect(find.bySemanticsLabel('Location 2 of 2'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Show Istanbul'));
      await tester.pumpAndSettle();

      expect(onScreen('Istanbul'), findsOneWidget);
      expect(container.read(selectedLocationProvider), istanbul);
    });

    testWidgets('a tap on a dot jumps there when animations are off', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final container = await pumpHome(
        tester,
        weather: twoCities(),
        saved: [istanbul, ankara, izmir],
      );
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Show Izmir'));
      await tester.pump();
      await tester.pump();

      expect(onScreen('Izmir'), findsOneWidget);
      expect(container.read(selectedLocationProvider), izmir);
    });

    testWidgets('a city added at the end and selected is shown', (
      tester,
    ) async {
      final container = await pumpHome(
        tester,
        weather: twoCities(),
        saved: [istanbul],
      );
      await tester.pumpAndSettle();

      await container.read(savedLocationsProvider.notifier).add(ankara);
      container.read(selectedLocationProvider.notifier).select(ankara);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(onScreen('Ankara'), findsOneWidget);
      expect(onScreen('30°'), findsOneWidget);
      expect(onScreen('Istanbul'), findsNothing);
      expect(find.bySemanticsLabel('Location 2 of 2'), findsOneWidget);
    });

    testWidgets('removing the selected last city shows the one left', (
      tester,
    ) async {
      final container = await pumpHome(
        tester,
        weather: twoCities(),
        saved: [istanbul, ankara],
      );
      await tester.pumpAndSettle();
      container.read(selectedLocationProvider.notifier).select(ankara);
      await tester.pumpAndSettle();
      expect(onScreen('Ankara'), findsOneWidget);

      await container.read(savedLocationsProvider.notifier).remove(ankara);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(onScreen('Istanbul'), findsOneWidget);
      expect(onScreen('21°'), findsOneWidget);
      expect(find.text('Ankara'), findsNothing);
      expect(container.read(selectedLocationProvider), istanbul);
    });

    testWidgets('a single city has no page indicator', (tester) async {
      await pumpHome(tester, weather: twoCities(), saved: [istanbul]);
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel(RegExp('^Location 1 of')), findsNothing);
    });
  });

  group('pull to refresh', () {
    Future<void> pullDown(WidgetTester tester) async {
      await tester.fling(find.text('Istanbul'), const Offset(0, 300), 1000);
      await tester.pumpAndSettle();
    }

    testWidgets('shows the new weather', (tester) async {
      final weather = FakeWeatherRepository(
        weather: [Success(weatherBundleAt(21)), Success(weatherBundleAt(25))],
      );
      await pumpHome(tester, weather: weather, saved: [istanbul]);
      await tester.pumpAndSettle();
      expect(find.text('21°'), findsOneWidget);

      await pullDown(tester);

      expect(weather.weatherRequests, [istanbul, istanbul]);
      expect(find.text('25°'), findsOneWidget);
      expect(find.text('21°'), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('keeps the weather on screen when it fails, and says so', (
      tester,
    ) async {
      final weather = FakeWeatherRepository(
        weather: [Success(weatherBundleAt(21)), _network],
      );
      await pumpHome(tester, weather: weather, saved: [istanbul]);
      await tester.pumpAndSettle();

      await pullDown(tester);

      expect(weather.weatherRequests, [istanbul, istanbul]);
      expect(find.text('21°'), findsOneWidget);
      expect(find.text('Istanbul'), findsOneWidget);
      expect(find.byType(WeatherErrorView), findsNothing);
      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text('Check your internet connection and try again.'),
        ),
        findsOneWidget,
      );
    });
  });

  group('refresh button', () {
    testWidgets('shows the new weather', (tester) async {
      final answer = Completer<Result<WeatherBundle>>();
      final weather = FakeWeatherRepository(
        weather: [Success(weatherBundleAt(21)), answer.future],
      );
      await pumpHome(tester, weather: weather, saved: [istanbul]);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Refresh'));
      await tester.pump();

      // Busy: a spinner in a button that cannot be pressed again.
      expect(find.byIcon(Icons.refresh), findsNothing);
      expect(
        tester
            .widget<IconButton>(
              find.ancestor(
                of: find.byType(CircularProgressIndicator),
                matching: find.byType(IconButton),
              ),
            )
            .onPressed,
        isNull,
      );
      expect(find.text('21°'), findsOneWidget);

      answer.complete(Success(weatherBundleAt(25)));
      await tester.pumpAndSettle();

      expect(weather.weatherRequests, [istanbul, istanbul]);
      expect(find.text('25°'), findsOneWidget);
      expect(find.text('21°'), findsNothing);
      expect(find.byIcon(Icons.refresh), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('refreshes the city in view', (tester) async {
      final weather = FakeWeatherRepository(
        onGetWeather: (location) => Success(weatherBundleAt(21)),
      );
      final container = await pumpHome(
        tester,
        weather: weather,
        saved: [istanbul, ankara],
      );
      await tester.pumpAndSettle();
      container.read(selectedLocationProvider.notifier).select(ankara);
      await tester.pumpAndSettle();
      weather.weatherRequests.clear();

      await tester.tap(find.byTooltip('Refresh'));
      await tester.pumpAndSettle();

      expect(weather.weatherRequests, [ankara]);
    });

    testWidgets('keeps the weather on screen when it fails, and says so', (
      tester,
    ) async {
      final weather = FakeWeatherRepository(
        weather: [Success(weatherBundleAt(21)), _network],
      );
      await pumpHome(tester, weather: weather, saved: [istanbul]);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Refresh'));
      await tester.pumpAndSettle();

      expect(weather.weatherRequests, [istanbul, istanbul]);
      expect(find.text('21°'), findsOneWidget);
      expect(find.byType(WeatherErrorView), findsNothing);
      expect(find.byIcon(Icons.refresh), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text('Check your internet connection and try again.'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('is not there without a location', (tester) async {
      await pumpHome(tester, weather: FakeWeatherRepository());
      await tester.pumpAndSettle();

      expect(find.byTooltip('Refresh'), findsNothing);
    });
  });

  group('offline indicator', () {
    testWidgets('a stored forecast shows, marked offline, when the network '
        'fails', (tester) async {
      await pumpHome(
        tester,
        weather: FakeWeatherRepository(
          weather: [_network],
          cached: {istanbul: weatherBundleAt(21)},
        ),
        saved: [istanbul],
      );
      await tester.pumpAndSettle();

      expect(find.text('21°'), findsOneWidget);
      expect(find.byType(WeatherErrorView), findsNothing);
      expect(find.byType(LastUpdatedIndicator), findsOneWidget);
      expect(find.byIcon(Icons.cloud_off), findsOneWidget);
      expect(find.textContaining('· offline'), findsOneWidget);
    });

    testWidgets('a stored forecast after a server error is not called '
        'offline', (tester) async {
      await pumpHome(
        tester,
        weather: FakeWeatherRepository(
          weather: [const Failure<WeatherBundle>(ServerFailure())],
          cached: {istanbul: weatherBundleAt(21)},
        ),
        saved: [istanbul],
      );
      await tester.pumpAndSettle();

      expect(find.text('21°'), findsOneWidget);
      expect(find.byType(WeatherErrorView), findsNothing);
      expect(find.byType(LastUpdatedIndicator), findsOneWidget);
      expect(find.byIcon(Icons.cloud_off), findsNothing);
      expect(find.textContaining('offline'), findsNothing);
    });

    testWidgets('a fresh forecast is not marked offline', (tester) async {
      await pumpHome(
        tester,
        weather: FakeWeatherRepository(
          weather: [Success(weatherBundleAt(25))],
          cached: {istanbul: weatherBundleAt(21)},
        ),
        saved: [istanbul],
      );
      await tester.pumpAndSettle();

      expect(find.text('25°'), findsOneWidget);
      expect(find.byType(LastUpdatedIndicator), findsOneWidget);
      expect(find.byIcon(Icons.cloud_off), findsNothing);
      expect(find.textContaining('offline'), findsNothing);
    });
  });
}
