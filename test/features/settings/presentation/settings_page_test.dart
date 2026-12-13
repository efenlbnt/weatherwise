import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/app/app.dart';
import 'package:weatherwise/core/error/app_failure.dart';
import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/locations/data/locations_providers.dart';
import 'package:weatherwise/features/outfit/data/outfit_providers.dart';
import 'package:weatherwise/features/outfit/domain/thermal_sensitivity.dart';
import 'package:weatherwise/features/outfit/presentation/outfit_controller.dart';
import 'package:weatherwise/features/settings/data/settings_providers.dart';
import 'package:weatherwise/features/settings/domain/app_settings.dart';
import 'package:weatherwise/features/settings/presentation/settings_controller.dart';
import 'package:weatherwise/features/settings/presentation/settings_page.dart';
import 'package:weatherwise/features/weather/data/weather_providers.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/locations.dart';
import '../../../helpers/weather.dart';

void main() {
  late FakeSettingsRepository settingsRepository;
  late FakeSensitivityRepository sensitivityRepository;

  /// Starts the whole app and opens the settings from the home screen.
  Future<ProviderContainer> pumpSettings(
    WidgetTester tester, {
    Locale device = const Locale('en'),
    Size size = const Size(390, 2400),
    double textScale = 1,
    FakeWeatherRepository? weather,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher
      ..localesTestValue = [device]
      ..textScaleFactorTestValue = textScale
      ..accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          locationServiceProvider.overrideWithValue(
            FakeLocationService(
              const Failure(LocationPermissionDeniedFailure()),
            ),
          ),
          savedLocationsRepositoryProvider.overrideWithValue(
            FakeSavedLocationsRepository([if (weather != null) istanbul]),
          ),
          sensitivityRepositoryProvider.overrideWithValue(
            sensitivityRepository,
          ),
          settingsRepositoryProvider.overrideWithValue(settingsRepository),
          weatherRepositoryProvider.overrideWithValue(
            weather ?? FakeWeatherRepository(),
          ),
        ],
        child: const WeatherWiseApp(),
      ),
    );
    await tester.pump();
    await tester.pump();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    return container;
  }

  setUp(() {
    settingsRepository = FakeSettingsRepository();
    sensitivityRepository = FakeSensitivityRepository();
  });

  group('page', () {
    testWidgets('opens in English', (tester) async {
      await pumpSettings(tester);

      expect(find.byType(SettingsPage), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Units'), findsOneWidget);
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('About'), findsOneWidget);
    });

    testWidgets('shows the language heading once', (tester) async {
      await pumpSettings(tester);

      expect(find.text('Language'), findsOneWidget);
    });

    testWidgets('opens in Turkish', (tester) async {
      await pumpSettings(tester, device: const Locale('tr'));

      expect(find.text('Ayarlar'), findsOneWidget);
      expect(find.text('Birimler'), findsOneWidget);
      expect(find.text('Görünüm'), findsOneWidget);
      expect(find.text('Hakkında'), findsOneWidget);
    });

    testWidgets('credits Open-Meteo', (tester) async {
      await pumpSettings(tester);
      await tester.scrollUntilVisible(
        find.text('Weather data by Open-Meteo.com'),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text('Weather data by Open-Meteo.com'), findsOneWidget);
      expect(find.textContaining('CC BY 4.0'), findsOneWidget);
      expect(find.text('open-meteo.com'), findsOneWidget);
      expect(find.text('github.com/efenlbnt/weatherwise'), findsOneWidget);
      expect(find.text('Version 1.0.0'), findsOneWidget);
    });

    testWidgets('fits 320 px at text scale 1.5', (tester) async {
      await pumpSettings(tester, size: const Size(320, 640), textScale: 1.5);
      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.textContaining('CC BY 4.0'),
        200,
        scrollable: scrollable,
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('choices', () {
    testWidgets('temperature unit', (tester) async {
      final container = await pumpSettings(tester);

      await tester.tap(find.text('Fahrenheit (°F)'));
      await tester.pump();

      expect(
        container.read(settingsProvider).temperatureUnit,
        TemperatureUnit.fahrenheit,
      );
      expect(
        settingsRepository.saves.last.temperatureUnit,
        TemperatureUnit.fahrenheit,
      );
    });

    testWidgets('wind speed unit', (tester) async {
      final container = await pumpSettings(tester);

      await tester.tap(find.text('Miles per hour (mph)'));
      await tester.pump();

      expect(container.read(settingsProvider).windSpeedUnit, WindSpeedUnit.mph);
      expect(settingsRepository.saves.last.windSpeedUnit, WindSpeedUnit.mph);
    });

    testWidgets('theme changes the theme mode of the app at once', (
      tester,
    ) async {
      final container = await pumpSettings(tester);
      ThemeMode themeMode() =>
          tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;
      expect(themeMode(), ThemeMode.system);

      await tester.tap(find.text('Dark'));
      await tester.pump();

      expect(themeMode(), ThemeMode.dark);
      expect(container.read(settingsProvider).themeMode, AppThemeMode.dark);
      expect(settingsRepository.saves.last.themeMode, AppThemeMode.dark);

      await tester.tap(find.text('Light'));
      await tester.pump();

      expect(themeMode(), ThemeMode.light);
    });

    testWidgets('language changes the text at once', (tester) async {
      final container = await pumpSettings(tester);

      await tester.tap(find.text('Türkçe'));
      await tester.pumpAndSettle();

      expect(find.text('Ayarlar'), findsOneWidget);
      expect(find.text('Settings'), findsNothing);
      expect(container.read(settingsProvider).languageCode, 'tr');
      expect(settingsRepository.saves.last.languageCode, 'tr');

      await tester.tap(find.text('Sistem dili'));
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(container.read(settingsProvider).languageCode, isNull);
      expect(settingsRepository.saves.last.languageCode, isNull);
    });

    testWidgets('thermal sensitivity', (tester) async {
      final container = await pumpSettings(tester);
      await tester.scrollUntilVisible(
        find.text('I get cold'),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      await tester.tap(find.text('I get cold'));
      await tester.pump();

      expect(
        container.read(thermalSensitivityProvider),
        ThermalSensitivity.feelsCold,
      );
      expect(sensitivityRepository.saves, [ThermalSensitivity.feelsCold]);
    });
  });

  testWidgets('Fahrenheit shows on the home screen', (tester) async {
    await pumpSettings(
      tester,
      weather: FakeWeatherRepository(weather: [Success(weatherBundleAt(21))]),
    );

    await tester.tap(find.text('Fahrenheit (°F)'));
    await tester.pump();
    // Back to the home screen.
    await tester.pageBack();
    await tester.pumpAndSettle();

    // 21 °C is 69.8 °F; it feels like 1 °C, 33.8 °F.
    expect(find.text('70°'), findsOneWidget);
    expect(find.text('Feels like 34°'), findsOneWidget);
  });
}
