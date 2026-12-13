import 'dart:math' as math;

import 'package:weatherwise/features/weather/domain/daily_forecast.dart';

/// Lowest minimum and highest maximum of [daily], in °C.
///
/// An empty list yields `(min: 0, max: 0)`.
({double min, double max}) overallTemperatureRange(List<DailyForecast> daily) {
  if (daily.isEmpty) return (min: 0, max: 0);
  return (
    min: daily.map((day) => day.temperatureMin).reduce(math.min),
    max: daily.map((day) => day.temperatureMax).reduce(math.max),
  );
}

/// Where a day's `min`–`max` bar starts and ends on a track that spans
/// [overall], as fractions of the track width (0 = left edge, 1 = right).
///
/// When [overall] has no spread the bar fills the whole track.
({double start, double end}) dailyRangeFractions({
  required double min,
  required double max,
  required ({double min, double max}) overall,
}) {
  final spread = overall.max - overall.min;
  if (spread <= 0) return (start: 0, end: 1);
  final start = ((min - overall.min) / spread).clamp(0.0, 1.0);
  final end = ((max - overall.min) / spread).clamp(start, 1.0);
  return (start: start, end: end);
}
