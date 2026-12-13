import 'package:weatherwise/features/weather/data/dto/forecast_dto.dart';
import 'package:weatherwise/features/weather/data/weather_mappers.dart';
import 'package:weatherwise/features/weather/domain/location.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';

import '../fixtures/fixture.dart';
import 'locations.dart';

/// The `forecast_istanbul.json` fixture as the domain sees it.
///
/// Current: 3.5° (feels like 0.9°), clear night, wind 2.5 km/h from 352°,
/// humidity 74%. Today (Sunday 2026-12-13): 2.9° to 7.1°, rain.
WeatherBundle weatherBundle({Location location = istanbul}) =>
    ForecastDto.fromJson(fixture('forecast_istanbul.json')).toDomain(
      location: location,
      fetchedAt: DateTime.utc(2026, 12, 13, 17, 30),
    );

/// [weatherBundle] with another current temperature, to tell two loads
/// apart.
WeatherBundle weatherBundleAt(
  double temperature, {
  Location location = istanbul,
}) {
  final bundle = weatherBundle(location: location);
  return bundle.copyWith(
    current: bundle.current.copyWith(temperature: temperature),
  );
}
