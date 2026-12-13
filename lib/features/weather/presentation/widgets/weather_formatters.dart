import 'package:intl/intl.dart';
import 'package:weatherwise/features/settings/domain/app_settings.dart';
import 'package:weatherwise/features/settings/domain/unit_conversion.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

// Single place where weather values become text and icons. Domain values are
// always °C and km/h; they are converted only here, to the units the user chose.
//
// Times are wall-clock values at the location (UTC-flagged): they are
// formatted as they are, never converted with `toLocal()`.

/// `21°`; the unit is not spelled out, `70°` in Fahrenheit.
String formatTemperature(
  double celsius, {
  TemperatureUnit unit = TemperatureUnit.celsius,
}) {
  final rounded = switch (unit) {
    .celsius => celsius,
    .fahrenheit => celsiusToFahrenheit(celsius),
  }.round();
  // On the web a value just below zero rounds to negative zero, which
  // prints as `-0.0`.
  return '${rounded == 0 ? 0 : rounded}°';
}

/// `12 km/h` or `7 mph`.
String formatWindSpeed(
  AppLocalizations l10n,
  double kmh, {
  WindSpeedUnit unit = WindSpeedUnit.kmh,
}) => switch (unit) {
  .kmh => l10n.unitKmh(kmh.round().toString()),
  .mph => l10n.unitMph(kmhToMph(kmh).round().toString()),
};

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
