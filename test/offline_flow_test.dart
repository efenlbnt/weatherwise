import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
// The in-memory platform is the supported way to test SharedPreferencesAsync
// and ships only in the (transitive) platform interface package.
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// Same reason as above.
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:weatherwise/app/app.dart';
import 'package:weatherwise/core/error/app_failure.dart';
import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/locations/data/locations_providers.dart';
import 'package:weatherwise/features/outfit/data/outfit_providers.dart';
import 'package:weatherwise/features/settings/data/settings_providers.dart';
import 'package:weatherwise/features/weather/data/open_meteo_weather_repository.dart';
import 'package:weatherwise/features/weather/data/shared_prefs_weather_cache.dart';
import 'package:weatherwise/features/weather/data/weather_api.dart';
import 'package:weatherwise/features/weather/data/weather_providers.dart';
import 'package:weatherwise/features/weather/presentation/widgets/current_conditions.dart';

import 'fixtures/fixture.dart';
import 'helpers/fakes.dart';
import 'helpers/locations.dart';

class _MockDio extends Mock implements Dio;

void main() {
  late _MockDio dio;

  When<Future<Response<Map<String, dynamic>>>> whenGet() => when(
    () => dio.get<Map<String, dynamic>>(
      any(),
      queryParameters: any(named: 'queryParameters'),
    ),
  );

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    dio = _MockDio();
  });

  /// One app session: the real repository and cache over the mocked [dio],
  /// the stored data shared through the in-memory preferences.
  Future<void> openApp(WidgetTester tester, {required DateTime now}) async {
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
            OpenMeteoWeatherRepository(
              WeatherApi(dio),
              SharedPrefsWeatherCache(SharedPreferencesAsync()),
              now: () => now,
            ),
          ),
        ],
        child: const WeatherWiseApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Closes the app: its providers (and refresh timers) are disposed.
  Future<void> closeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  }

  // Step 06 acceptance criterion: opened in airplane mode, the last forecast
  // is on screen.
  testWidgets('a forecast loaded in one session is shown, marked offline, '
      'when the next one opens without network', (tester) async {
    // The fixture's current.time is 2026-12-13 20:30 (wall clock of Istanbul).
    final firstOpened = DateTime.utc(2026, 12, 13, 17, 30);

    // Session 1: online.
    whenGet().thenAnswer(
      (_) async => Response(
        data: fixture('forecast_istanbul.json'),
        statusCode: 200,
        requestOptions: RequestOptions(),
      ),
    );
    await openApp(tester, now: firstOpened);

    expect(find.text('Istanbul'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(CurrentConditions),
        matching: find.text('4°'),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('offline'), findsNothing);
    await closeApp(tester);

    // Session 2: same storage, a few hours later (same day), no network.
    whenGet().thenThrow(
      DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.connectionError,
      ),
    );
    await openApp(tester, now: firstOpened.add(const Duration(hours: 2)));

    expect(find.text('Istanbul'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(CurrentConditions),
        matching: find.text('4°'),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('· offline'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('No location yet'), findsNothing);
    await closeApp(tester);
  });
}
