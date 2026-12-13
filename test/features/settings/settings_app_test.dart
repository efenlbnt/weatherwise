import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/app/app.dart';
import 'package:weatherwise/core/error/app_failure.dart';
import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/locations/data/locations_providers.dart';
import 'package:weatherwise/features/outfit/data/outfit_providers.dart';
import 'package:weatherwise/features/settings/data/settings_providers.dart';
import 'package:weatherwise/features/settings/domain/app_settings.dart';
import 'package:weatherwise/features/settings/domain/unit_conversion.dart';
import 'package:weatherwise/features/weather/data/weather_providers.dart';
import 'package:weatherwise/features/weather/presentation/widgets/current_conditions.dart';

import '../../helpers/fakes.dart';
import '../../helpers/locations.dart';
import '../../helpers/weather.dart';

void main() {
  final current = weatherBundle().current;

  /// Opens the real app over [stored] settings, showing Istanbul.
  Future<void> openApp(WidgetTester tester, AppSettings stored) async {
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
            FakeSettingsRepository(stored),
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
  }

  MaterialApp materialApp(WidgetTester tester) =>
      tester.widget<MaterialApp>(find.byType(MaterialApp));

  /// [text] inside the headline, where the other forecasts do not repeat it.
  Finder inHeadline(String text) => find.descendant(
    of: find.byType(CurrentConditions),
    matching: find.text(text),
  );

  Locale appLocale(WidgetTester tester) =>
      Localizations.localeOf(tester.element(find.byType(CurrentConditions)));

  group('stored settings', () {
    testWidgets('dark theme, Turkish and Fahrenheit apply when the app '
        'opens', (tester) async {
      await openApp(
        tester,
        const AppSettings(
          temperatureUnit: TemperatureUnit.fahrenheit,
          themeMode: AppThemeMode.dark,
          languageCode: 'tr',
        ),
      );

      expect(materialApp(tester).themeMode, ThemeMode.dark);
      expect(materialApp(tester).locale, const Locale('tr'));
      expect(appLocale(tester), const Locale('tr'));

      final fahrenheit = celsiusToFahrenheit(current.temperature).round();
      final feelsLike = celsiusToFahrenheit(current.apparentTemperature)
          .round();
      expect(inHeadline('$fahrenheit°'), findsOneWidget);
      expect(inHeadline('Hissedilen $feelsLike°'), findsOneWidget);
      expect(inHeadline('${current.temperature.round()}°'), findsNothing);
    });

    testWidgets('light theme and mph apply when the app opens', (tester) async {
      await openApp(
        tester,
        const AppSettings(
          windSpeedUnit: WindSpeedUnit.mph,
          themeMode: AppThemeMode.light,
          languageCode: 'en',
        ),
      );

      expect(materialApp(tester).themeMode, ThemeMode.light);
      expect(materialApp(tester).locale, const Locale('en'));
      expect(
        find.text('${kmhToMph(current.windSpeed).round()} mph'),
        findsOneWidget,
      );
    });

    testWidgets('the defaults are metric, system theme and no fixed '
        'language', (tester) async {
      await openApp(tester, const AppSettings());

      expect(materialApp(tester).themeMode, ThemeMode.system);
      expect(materialApp(tester).locale, isNull);
      expect(inHeadline('${current.temperature.round()}°'), findsOneWidget);
      expect(find.text('${current.windSpeed.round()} km/h'), findsOneWidget);
    });
  });

  group('without a chosen language the device language is used', () {
    void setDeviceLocale(WidgetTester tester, Locale locale) {
      tester.platformDispatcher.localesTestValue = [locale];
      tester.platformDispatcher.localeTestValue = locale;
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    }

    testWidgets('Turkish', (tester) async {
      setDeviceLocale(tester, const Locale('tr'));

      await openApp(tester, const AppSettings());

      expect(appLocale(tester).languageCode, 'tr');
      expect(find.textContaining('Hissedilen'), findsWidgets);
    });

    testWidgets('English', (tester) async {
      setDeviceLocale(tester, const Locale('en'));

      await openApp(tester, const AppSettings());

      expect(appLocale(tester).languageCode, 'en');
      expect(find.textContaining('Feels like'), findsWidgets);
    });

    testWidgets('an unsupported language falls back to English', (
      tester,
    ) async {
      setDeviceLocale(tester, const Locale('de'));

      await openApp(tester, const AppSettings());

      expect(appLocale(tester).languageCode, 'en');
      expect(find.textContaining('Feels like'), findsWidgets);
    });

    testWidgets('a chosen language wins over the device language', (
      tester,
    ) async {
      setDeviceLocale(tester, const Locale('tr'));

      await openApp(tester, const AppSettings(languageCode: 'en'));

      expect(appLocale(tester).languageCode, 'en');
      expect(find.textContaining('Feels like'), findsWidgets);
    });
  });
}
