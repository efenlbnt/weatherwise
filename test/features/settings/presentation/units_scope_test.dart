import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/settings/domain/app_settings.dart';
import 'package:weatherwise/features/settings/domain/unit_conversion.dart';
import 'package:weatherwise/features/settings/presentation/units_scope.dart';
import 'package:weatherwise/features/weather/presentation/widgets/current_conditions.dart';
import 'package:weatherwise/features/weather/presentation/widgets/weather_details_grid.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/weather.dart';

/// Shows the units it reads from the nearest [UnitsScope] and counts builds.
class _UnitsProbe extends StatelessWidget {
  const new(this.onBuild);

  final void Function() onBuild;

  @override
  Widget build(BuildContext context) {
    onBuild();
    final units = UnitsScope.of(context);
    return Text('${units.temperature.name}/${units.windSpeed.name}');
  }
}

void main() {
  testWidgets('is metric when there is no scope above', (tester) async {
    await tester.pumpApp(_UnitsProbe(() {}));

    expect(find.text('celsius/kmh'), findsOneWidget);
  });

  testWidgets('hands out the units it was given', (tester) async {
    await tester.pumpApp(
      UnitsScope(
        temperatureUnit: TemperatureUnit.fahrenheit,
        windSpeedUnit: WindSpeedUnit.mph,
        child: _UnitsProbe(() {}),
      ),
    );

    expect(find.text('fahrenheit/mph'), findsOneWidget);
  });

  testWidgets('each unit is independent of the other', (tester) async {
    await tester.pumpApp(
      UnitsScope(
        temperatureUnit: TemperatureUnit.fahrenheit,
        windSpeedUnit: WindSpeedUnit.kmh,
        child: _UnitsProbe(() {}),
      ),
    );

    expect(find.text('fahrenheit/kmh'), findsOneWidget);
  });

  group('updateShouldNotify', () {
    UnitsScope scope(TemperatureUnit temperature, WindSpeedUnit windSpeed) =>
        UnitsScope(
          temperatureUnit: temperature,
          windSpeedUnit: windSpeed,
          child: const SizedBox(),
        );

    final metric = scope(TemperatureUnit.celsius, WindSpeedUnit.kmh);

    test('is false for the same units', () {
      expect(
        metric.updateShouldNotify(
          scope(TemperatureUnit.celsius, WindSpeedUnit.kmh),
        ),
        isFalse,
      );
    });

    test('is true when the temperature unit changes', () {
      expect(
        scope(
          TemperatureUnit.fahrenheit,
          WindSpeedUnit.kmh,
        ).updateShouldNotify(metric),
        isTrue,
      );
    });

    test('is true when the wind speed unit changes', () {
      expect(
        scope(
          TemperatureUnit.celsius,
          WindSpeedUnit.mph,
        ).updateShouldNotify(metric),
        isTrue,
      );
    });
  });

  testWidgets('a dependent widget is rebuilt when the units change', (
    tester,
  ) async {
    var builds = 0;
    final probe = _UnitsProbe(() => builds++);

    Widget app(TemperatureUnit unit) => UnitsScope(
      temperatureUnit: unit,
      windSpeedUnit: WindSpeedUnit.kmh,
      child: probe,
    );

    await tester.pumpApp(app(TemperatureUnit.celsius));
    expect(builds, 1);

    // Same units: the very same probe widget is not rebuilt.
    await tester.pumpApp(app(TemperatureUnit.celsius));
    expect(builds, 1);

    await tester.pumpApp(app(TemperatureUnit.fahrenheit));
    expect(builds, 2);
    expect(find.text('fahrenheit/kmh'), findsOneWidget);
  });

  group('with a weather bundle', () {
    final bundle = weatherBundle();
    final current = bundle.current;

    testWidgets('CurrentConditions shows Fahrenheit under the scope', (
      tester,
    ) async {
      await tester.pumpApp(
        UnitsScope(
          temperatureUnit: TemperatureUnit.fahrenheit,
          windSpeedUnit: WindSpeedUnit.kmh,
          child: CurrentConditions(bundle: bundle, locationName: 'Istanbul'),
        ),
      );

      final temperature = celsiusToFahrenheit(current.temperature).round();
      final feelsLike = celsiusToFahrenheit(current.apparentTemperature)
          .round();

      expect(find.text('$temperature°'), findsOneWidget);
      expect(find.text('Feels like $feelsLike°'), findsOneWidget);
      // Not the Celsius text.
      expect(find.text('4°'), findsNothing);
    });

    testWidgets('CurrentConditions stays in Celsius without a scope', (
      tester,
    ) async {
      await tester.pumpApp(
        CurrentConditions(bundle: bundle, locationName: 'Istanbul'),
      );

      expect(find.text('${current.temperature.round()}°'), findsOneWidget);
    });

    testWidgets('WeatherDetailsGrid shows the wind in mph under the scope', (
      tester,
    ) async {
      await tester.pumpApp(
        SingleChildScrollView(
          child: UnitsScope(
            temperatureUnit: TemperatureUnit.celsius,
            windSpeedUnit: WindSpeedUnit.mph,
            child: WeatherDetailsGrid(bundle: bundle),
          ),
        ),
      );

      final mph = kmhToMph(current.windSpeed).round();

      expect(find.text('$mph mph'), findsOneWidget);
      expect(find.textContaining('km/h'), findsNothing);
    });

    testWidgets('WeatherDetailsGrid shows the wind in km/h without a scope', (
      tester,
    ) async {
      await tester.pumpApp(
        SingleChildScrollView(child: WeatherDetailsGrid(bundle: bundle)),
      );

      expect(find.text('${current.windSpeed.round()} km/h'), findsOneWidget);
    });

    testWidgets('switching the scope re-renders the temperature', (
      tester,
    ) async {
      Widget app(TemperatureUnit unit) => UnitsScope(
        temperatureUnit: unit,
        windSpeedUnit: WindSpeedUnit.kmh,
        child: CurrentConditions(bundle: bundle, locationName: 'Istanbul'),
      );

      await tester.pumpApp(app(TemperatureUnit.celsius));
      expect(find.text('4°'), findsOneWidget);

      await tester.pumpApp(app(TemperatureUnit.fahrenheit));
      expect(
        find.text('${celsiusToFahrenheit(current.temperature).round()}°'),
        findsOneWidget,
      );
      expect(find.text('4°'), findsNothing);
    });
  });
}
