import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

// Single place where weather values become text and icons. Domain values are
// always °C and km/h; the unit setting of step 08 plugs in here.
//
// Times are wall-clock values at the location (UTC-flagged): they are
// formatted as they are, never converted with `toLocal()`.

/// `21°`.
String formatTemperature(double celsius) {
  final rounded = celsius.round();
  // On the web a value just below zero rounds to negative zero, which
  // prints as `-0.0`.
  return '${rounded == 0 ? 0 : rounded}°';
}

/// `12 km/h`.
String formatWindSpeed(AppLocalizations l10n, double kmh) =>
    l10n.unitKmh(kmh.round().toString());

/// `45%` (`%45` in Turkish).
String formatPercent(AppLocalizations l10n, int percent) =>
    NumberFormat.percentPattern(l10n.localeName).format(percent / 100);

/// `1.2 mm`.
String formatPrecipitation(AppLocalizations l10n, double millimeters) =>
    l10n.unitMm(NumberFormat('0.#', l10n.localeName).format(millimeters));

/// `14:00`.
String formatHour(AppLocalizations l10n, DateTime time) =>
    DateFormat.Hm(l10n.localeName).format(time);

/// Short weekday name (`Mon`), or "Today" when [isToday].
String formatDayName(
  AppLocalizations l10n,
  DateTime date, {
  required bool isToday,
}) => isToday ? l10n.weatherToday : DateFormat.E(l10n.localeName).format(date);

/// Eight-point compass abbreviation for a direction in degrees (0 = north).
String windDirectionLabel(AppLocalizations l10n, int degrees) =>
    switch (((degrees % 360) / 45).round() % 8) {
      0 => l10n.windDirectionN,
      1 => l10n.windDirectionNE,
      2 => l10n.windDirectionE,
      3 => l10n.windDirectionSE,
      4 => l10n.windDirectionS,
      5 => l10n.windDirectionSW,
      6 => l10n.windDirectionW,
      _ => l10n.windDirectionNW,
    };

/// `3`, or a dash when the index is not available (polar night).
String formatUvIndex(AppLocalizations l10n, double? uvIndex) =>
    uvIndex == null ? l10n.valueUnavailable : uvIndex.round().toString();

/// WHO exposure category of a UV index.
String uvLevelLabel(AppLocalizations l10n, double uvIndex) =>
    switch (uvIndex.round()) {
      < 3 => l10n.uvLow,
      < 6 => l10n.uvModerate,
      < 8 => l10n.uvHigh,
      < 11 => l10n.uvVeryHigh,
      _ => l10n.uvExtreme,
    };

String conditionLabel(AppLocalizations l10n, WeatherCondition condition) =>
    switch (condition) {
      WeatherCondition.clear => l10n.conditionClear,
      WeatherCondition.partlyCloudy => l10n.conditionPartlyCloudy,
      WeatherCondition.cloudy => l10n.conditionCloudy,
      WeatherCondition.fog => l10n.conditionFog,
      WeatherCondition.drizzle => l10n.conditionDrizzle,
      WeatherCondition.rain => l10n.conditionRain,
      WeatherCondition.freezingRain => l10n.conditionFreezingRain,
      WeatherCondition.snow => l10n.conditionSnow,
      WeatherCondition.showers => l10n.conditionShowers,
      WeatherCondition.thunderstorm => l10n.conditionThunderstorm,
      WeatherCondition.unknown => l10n.conditionUnknown,
    };

/// The only place that picks a condition icon (animated ones come in
/// step 07).
IconData conditionIcon(WeatherCondition condition, {required bool isDay}) =>
    switch (condition) {
      WeatherCondition.clear => isDay ? Icons.wb_sunny : Icons.nightlight_round,
      WeatherCondition.partlyCloudy =>
        isDay ? Icons.cloud_queue : Icons.nights_stay,
      WeatherCondition.cloudy => Icons.cloud,
      WeatherCondition.fog => Icons.foggy,
      WeatherCondition.drizzle => Icons.grain,
      WeatherCondition.rain => Icons.water_drop,
      WeatherCondition.freezingRain => Icons.severe_cold,
      WeatherCondition.snow => Icons.ac_unit,
      WeatherCondition.showers => Icons.umbrella,
      WeatherCondition.thunderstorm => Icons.thunderstorm,
      WeatherCondition.unknown => Icons.help_outline,
    };
