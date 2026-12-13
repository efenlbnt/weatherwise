import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weatherwise/app/app.dart';
import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/locations/data/locations_providers.dart';
import 'package:weatherwise/features/weather/data/weather_providers.dart';

import 'helpers/fakes.dart';
import 'helpers/locations.dart';

void main() {
  testWidgets('app starts and shows WeatherWise', (tester) async {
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
          weatherRepositoryProvider.overrideWithValue(FakeWeatherRepository()),
        ],
        child: const WeatherWiseApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('WeatherWise'), findsOneWidget);
  });
}
