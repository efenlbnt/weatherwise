import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weatherwise/app/app.dart';
import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/locations/data/locations_providers.dart';
import 'package:weatherwise/features/outfit/data/outfit_providers.dart';
import 'package:weatherwise/features/settings/data/settings_providers.dart';
import 'package:weatherwise/features/weather/data/weather_providers.dart';
import 'package:weatherwise/features/weather/presentation/home_page.dart';
import 'package:weatherwise/features/weather/presentation/widgets/current_conditions.dart';

import 'helpers/fakes.dart';
import 'helpers/locations.dart';
import 'helpers/weather.dart';

void main() {
  testWidgets('app starts on the home screen with the weather of the current '
      'location', (tester) async {
    // Looping weather icons would keep `pumpAndSettle` from settling.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(
      ProviderScope(
        // Fakes instead of the geolocator, shared_preferences and dio
        // backed implementations: no platform channel, no network.
        overrides: [
          locationServiceProvider.overrideWithValue(
            FakeLocationService(const Success(devicePosition)),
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
          weatherRepositoryProvider.overrideWithValue(
            FakeWeatherRepository(
              onGetWeather: (location) =>
                  Success(weatherBundle(location: location)),
            ),
          ),
        ],
        child: const WeatherWiseApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('Current location'), findsOneWidget);
    // 3.5° in the fixture.
    expect(
      find.descendant(
        of: find.byType(CurrentConditions),
        matching: find.text('4°'),
      ),
      findsOneWidget,
    );
    expect(find.byTooltip('Cities'), findsOneWidget);
  });
}
