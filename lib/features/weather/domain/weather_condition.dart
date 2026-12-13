/// Weather condition derived from a WMO weather interpretation code.
enum WeatherCondition {
  clear,
  partlyCloudy,
  cloudy,
  fog,
  drizzle,
  rain,
  freezingRain,
  snow,
  showers,
  thunderstorm,

  /// A code that Open-Meteo does not document.
  unknown;

  /// Maps a WMO code as documented by Open-Meteo to a condition.
  ///
  /// Undocumented codes map to [unknown] instead of throwing, so a new or
  /// unexpected code never breaks a whole forecast.
  factory fromWmoCode(int code) => switch (code) {
    0 || 1 => clear,
    2 => partlyCloudy,
    3 => cloudy,
    45 || 48 => fog,
    51 || 53 || 55 => drizzle,
    61 || 63 || 65 => rain,
    56 || 57 || 66 || 67 => freezingRain,
    71 || 73 || 75 || 77 || 85 || 86 => snow,
    80 || 81 || 82 => showers,
    95 || 96 || 99 => thunderstorm,
    _ => unknown,
  };
}
