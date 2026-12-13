import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:weatherwise/features/weather/domain/hourly_forecast.dart';

/// One spot per hour: x is the index in [hourly], y the temperature in °C.
List<FlSpot> temperatureSpots(List<HourlyForecast> hourly) => [
  for (final (index, hour) in hourly.indexed)
    FlSpot(index.toDouble(), hour.temperature),
];

/// Vertical axis range of the temperature chart, in °C.
///
/// The lowest and highest temperatures get some room (15% of their spread,
/// at least 1°) so the line never touches the edges and a flat forecast still
/// has a range. An empty list yields `(min: 0, max: 1)`.
({double min, double max}) temperatureAxisRange(List<HourlyForecast> hourly) {
  if (hourly.isEmpty) return (min: 0, max: 1);
  final temperatures = hourly.map((hour) => hour.temperature);
  final lowest = temperatures.reduce(math.min);
  final highest = temperatures.reduce(math.max);
  final padding = math.max(1, (highest - lowest) * 0.15);
  return (min: lowest - padding, max: highest + padding);
}

/// Where [temperature] sits inside [range]: 0 at the bottom, 1 at the top.
double temperatureFraction(
  double temperature,
  ({double min, double max}) range,
) => ((temperature - range.min) / (range.max - range.min)).clamp(0, 1);

/// Height of a precipitation bar as a fraction of the full bar: 0 to 1.
double precipitationFraction(int probabilityPercent) =>
    (probabilityPercent / 100).clamp(0, 1);
