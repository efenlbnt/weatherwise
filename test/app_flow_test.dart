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
import 'package:weatherwise/features/weather/presentation/widgets/current_conditions.dart';

import 'helpers/fakes.dart';
import 'helpers/locations.dart';
import 'helpers/weather.dart';

void main() {
  // Step 03 acceptance criterion: the app stays usable through city search
  // when the location permission is refused.
  testWidgets('with the location permission denied, a city can be searched, '
      'added and shown', (tester) async {
    final saved = FakeSavedLocationsRepository();
    final weather = FakeWeatherRepository(
      results: [istanbul, ankara],
      onGetWeather: (location) => Success(weatherBundle(location: location)),
    );

    // Looping weather icons would keep `pumpAndSettle` from settling.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          locationServiceProvider.overrideWithValue(
            FakeLocationService(
              const Failure(LocationPermissionDeniedFailure()),
            ),
          ),
          savedLocationsRepositoryProvider.overrideWithValue(saved),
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
    await tester.pumpAndSettle();

    // Home: no location to show, but no dead end either.
    expect(find.text('No location yet'), findsOneWidget);

    // Cities page: explains the missing position, list is empty.
    await tester.tap(find.byTooltip('Cities'));
    await tester.pumpAndSettle();
    expect(find.text("Location access isn't allowed"), findsOneWidget);
    expect(find.text('No cities yet'), findsOneWidget);

    // Search page: find and add Istanbul.
    await tester.tap(find.text('Add city'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ist');
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(weather.queries, ['ist']);

    await tester.tap(find.byTooltip('Add Istanbul'));
    await tester.pumpAndSettle();
    expect(find.text('Istanbul added'), findsOneWidget);
    expect(find.byTooltip('Istanbul is already saved'), findsOneWidget);
    expect(saved.stored, [istanbul]);

    // Back on the cities page the new city is listed.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('No cities yet'), findsNothing);
    expect(find.widgetWithText(ListTile, 'Istanbul'), findsOneWidget);

    // Picking it returns to the home screen, which now shows it.
    await tester.tap(find.widgetWithText(ListTile, 'Istanbul'));
    await tester.pumpAndSettle();
    expect(find.text('No location yet'), findsNothing);
    expect(find.text('Istanbul'), findsOneWidget);
    // With its weather (3.5° in the fixture).
    expect(weather.weatherRequests, contains(istanbul));
    expect(
      find.descendant(
        of: find.byType(CurrentConditions),
        matching: find.text('4°'),
      ),
      findsOneWidget,
    );
  });
}
