import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weatherwise/core/error/app_failure.dart';
import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/locations/data/locations_providers.dart';
import 'package:weatherwise/features/locations/presentation/locations_controller.dart';
import 'package:weatherwise/features/weather/data/weather_providers.dart';
import 'package:weatherwise/features/weather/presentation/weather_controller.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/locations.dart';
import '../../../helpers/weather.dart';

void main() {
  ProviderContainer newContainer() {
    final container = ProviderContainer(
      overrides: [
        locationServiceProvider.overrideWithValue(
          FakeLocationService(const Failure(LocationPermissionDeniedFailure())),
        ),
        savedLocationsRepositoryProvider.overrideWithValue(
          FakeSavedLocationsRepository([izmir, ankara]),
        ),
        weatherRepositoryProvider.overrideWithValue(
          FakeWeatherRepository(
            onGetWeather: (location) =>
                Success(weatherBundleAt(location == izmir ? 10 : 20)),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('follows the selected location, from none to its weather', () async {
    final container = newContainer();
    final temperatures = <double?>[];
    container.listen(
      selectedBundleProvider,
      (_, bundle) => temperatures.add(bundle?.current.temperature),
      fireImmediately: true,
    );

    await container.read(savedLocationsProvider.future);
    await pumpEventQueue();
    container.read(selectedLocationProvider.notifier).select(ankara);
    await pumpEventQueue();

    expect(temperatures.first, isNull);
    expect(temperatures, contains(10));
    expect(temperatures.last, 20);
  });
}
