import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/app/app.dart';
import 'package:weatherwise/core/error/app_failure.dart';
import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/locations/data/locations_providers.dart';
import 'package:weatherwise/features/outfit/data/outfit_providers.dart';
import 'package:weatherwise/features/settings/data/settings_providers.dart';
import 'package:weatherwise/features/weather/data/weather_providers.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';
import 'package:weatherwise/features/weather/presentation/background/weather_background.dart';
import 'package:weatherwise/features/weather/presentation/widgets/current_conditions.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/locations.dart';
import '../../../../helpers/weather.dart';

void main() {
  /// Starts the app over a forecast of [condition], animations on.
  Future<void> pumpHome(
    WidgetTester tester, {
    required WeatherCondition condition,
    required bool isDay,
  }) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bundle = weatherBundle();
    final forecast = bundle.copyWith(
      current: bundle.current.copyWith(condition: condition, isDay: isDay),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          locationServiceProvider.overrideWithValue(
            FakeLocationService(
              const Failure(LocationPermissionDeniedFailure()),
            ),
          ),
          savedLocationsRepositoryProvider.overrideWithValue(
            FakeSavedLocationsRepository([istanbul]),
          ),
          sensitivityRepositoryProvider.overrideWithValue(
            FakeSensitivityRepository(),
          ),
          settingsRepositoryProvider.overrideWithValue(
            FakeSettingsRepository(),
          ),
          weatherRepositoryProvider.overrideWithValue(
            FakeWeatherRepository(onGetWeather: (_) => Success(forecast)),
          ),
        ],
        child: const WeatherWiseApp(),
      ),
    );
    // The weather arrives, then the backdrop and the theme take it over.
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  testWidgets('a clear day reads with dark text over its backdrop', (
    tester,
  ) async {
    await pumpHome(tester, condition: WeatherCondition.clear, isDay: true);

    expect(find.byType(WeatherBackground), findsOneWidget);
    final theme = Theme.of(tester.element(find.byType(CurrentConditions)));
    expect(theme.colorScheme.brightness, Brightness.light);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a stormy night reads with light text over its backdrop', (
    tester,
  ) async {
    await pumpHome(
      tester,
      condition: WeatherCondition.thunderstorm,
      isDay: false,
    );

    final theme = Theme.of(tester.element(find.byType(CurrentConditions)));
    expect(theme.colorScheme.brightness, Brightness.dark);
    expect(tester.takeException(), isNull);
  });

  testWidgets('without a location the backdrop is plain and still', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          locationServiceProvider.overrideWithValue(
            FakeLocationService(
              const Failure(LocationPermissionDeniedFailure()),
            ),
          ),
          savedLocationsRepositoryProvider.overrideWithValue(
            FakeSavedLocationsRepository(),
          ),
          sensitivityRepositoryProvider.overrideWithValue(
            FakeSensitivityRepository(),
          ),
          settingsRepositoryProvider.overrideWithValue(
            FakeSettingsRepository(),
          ),
          weatherRepositoryProvider.overrideWithValue(FakeWeatherRepository()),
        ],
        child: const WeatherWiseApp(),
      ),
    );
    await tester.pump();
    await tester.pump();

    final background = tester.widget<WeatherBackground>(
      find.byType(WeatherBackground),
    );
    expect(background.condition, isNull);
    expect(tester.binding.transientCallbackCount, 0);
  });
}
