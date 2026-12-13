import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';

/// The look of the weather backdrop: a top-to-bottom gradient, the colors of
/// its effects and which text color reads on it.
///
/// Every palette is checked against the text colors of `AppTheme.onWeather`
/// (WCAG AA, see `weather_palette_test.dart`).
@immutable
class WeatherPalette {
  const new({
    required this.gradient,
    required this.foreground,
    required this.particle,
    required this.cloud,
    required this.glow,
  });

  /// The palette of [condition] by day or night. In a dark [themeBrightness]
  /// it is the same palette, dimmer and less saturated, with light text.
  factory of(
    WeatherCondition condition, {
    required bool isDay,
    required Brightness themeBrightness,
  }) {
    final look = _looks[condition] ?? _looks[WeatherCondition.unknown]!;
    final sky = isDay ? look.day : look.night;
    if (themeBrightness == Brightness.light) return sky.palette;
    // A bright sky is darkened hard; one that is dark already only a little,
    // or rainy days would turn as black as the nights.
    final lightness = sky.foreground == Brightness.dark ? 0.33 : 0.75;
    return WeatherPalette(
      gradient: [for (final c in sky.gradient) _dim(c, lightness)],
      foreground: Brightness.light,
      particle: sky.particle,
      cloud: _dim(sky.cloud, 0.35).withValues(alpha: sky.cloud.a * 0.8),
      glow: sky.glow.withValues(alpha: sky.glow.a * 0.28),
    );
  }

  /// Three colors, top to bottom.
  final List<Color> gradient;

  /// The brightness of the text that reads on [gradient]: [Brightness.dark]
  /// is dark text (on a light sky), [Brightness.light] is light text.
  final Brightness foreground;

  /// Raindrops, snowflakes and stars.
  final Color particle;

  /// Cloud puffs; its alpha is how thick the clouds are.
  final Color cloud;

  /// The glow of the sun and the flash of lightning.
  final Color glow;

  /// The same color with its saturation lowered and darkened by [lightness].
  static Color _dim(Color color, double lightness) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withSaturation(hsl.saturation * 0.7)
        .withLightness(hsl.lightness * lightness)
        .toColor();
  }
}

class _Sky {
  const new(
    this.gradient,
    this.foreground, {
    this.particle = _white,
    this.cloud = _noCloud,
    this.glow = _noCloud,
  });

  final List<Color> gradient;
  final Brightness foreground;
  final Color particle;
  final Color cloud;
  final Color glow;

  WeatherPalette get palette => WeatherPalette(
    gradient: gradient,
    foreground: foreground,
    particle: particle,
    cloud: cloud,
    glow: glow,
  );
}

class _Look {
  const new(this.day, this.night);

  final _Sky day;
  final _Sky night;
}

const _white = Color(0xFFFFFFFF);
const _noCloud = Color(0x00FFFFFF);
const _sun = Color(0xF2FFF1B8);
const _rainDrop = Color(0xA6C9DCEE);
const _nightCloud = Color(0x405A6C82);

const _cloudy = _Look(
  _Sky(
    [Color(0xFF93A6B8), Color(0xFFB4C1CE), Color(0xFFD5DCE3)],
    Brightness.dark,
    cloud: Color(0xA6FFFFFF),
  ),
  _Sky(
    [Color(0xFF1F2A38), Color(0xFF323F50), Color(0xFF4B596B)],
    Brightness.light,
    cloud: _nightCloud,
  ),
);

const _looks = <WeatherCondition, _Look>{
  WeatherCondition.clear: _Look(
    _Sky(
      [Color(0xFF4FA6EE), Color(0xFF8CCBF8), Color(0xFFD4EEFC)],
      Brightness.dark,
      glow: _sun,
    ),
    _Sky([
      Color(0xFF0B1D3F),
      Color(0xFF1B3563),
      Color(0xFF31507F),
    ], Brightness.light),
  ),
  WeatherCondition.partlyCloudy: _Look(
    _Sky(
      [Color(0xFF6FAEE0), Color(0xFF9CC7EA), Color(0xFFD3E4F1)],
      Brightness.dark,
      cloud: Color(0x99FFFFFF),
      glow: _sun,
    ),
    _Sky(
      [Color(0xFF16243F), Color(0xFF2B3F61), Color(0xFF44587A)],
      Brightness.light,
      cloud: _nightCloud,
    ),
  ),
  WeatherCondition.cloudy: _cloudy,
  WeatherCondition.unknown: _cloudy,
  WeatherCondition.fog: _Look(
    _Sky(
      [Color(0xFFADB8C1), Color(0xFFC8D0D6), Color(0xFFE3E7EA)],
      Brightness.dark,
      cloud: Color(0x8CFFFFFF),
    ),
    _Sky(
      [Color(0xFF2A333C), Color(0xFF3C4750), Color(0xFF515C66)],
      Brightness.light,
      cloud: _nightCloud,
    ),
  ),
  WeatherCondition.drizzle: _Look(
    _Sky(
      [Color(0xFF30445A), Color(0xFF41566C), Color(0xFF4A5F73)],
      Brightness.light,
      particle: _rainDrop,
    ),
    _Sky(
      [Color(0xFF111A25), Color(0xFF1E2B3A), Color(0xFF2D3B4B)],
      Brightness.light,
      particle: _rainDrop,
    ),
  ),
  WeatherCondition.rain: _Look(
    _Sky(
      [Color(0xFF263748), Color(0xFF34495D), Color(0xFF465C70)],
      Brightness.light,
      particle: _rainDrop,
    ),
    _Sky(
      [Color(0xFF0D141D), Color(0xFF182330), Color(0xFF263341)],
      Brightness.light,
      particle: _rainDrop,
    ),
  ),
  WeatherCondition.showers: _Look(
    _Sky(
      [Color(0xFF2A3F55), Color(0xFF3A5269), Color(0xFF445A70)],
      Brightness.light,
      particle: _rainDrop,
    ),
    _Sky(
      [Color(0xFF0C1624), Color(0xFF172638), Color(0xFF243649)],
      Brightness.light,
      particle: _rainDrop,
    ),
  ),
  WeatherCondition.freezingRain: _Look(
    _Sky(
      [Color(0xFF2B4352), Color(0xFF385468), Color(0xFF446579)],
      Brightness.light,
      particle: Color(0xB3D8EEF8),
    ),
    _Sky(
      [Color(0xFF0F1B26), Color(0xFF1B2E3D), Color(0xFF2A4152)],
      Brightness.light,
      particle: Color(0xB3D8EEF8),
    ),
  ),
  WeatherCondition.snow: _Look(
    _Sky([
      Color(0xFF8FB0D0),
      Color(0xFFB7CEE3),
      Color(0xFFDCE8F2),
    ], Brightness.dark),
    _Sky([
      Color(0xFF1B2A42),
      Color(0xFF2D4062),
      Color(0xFF46597C),
    ], Brightness.light),
  ),
  WeatherCondition.thunderstorm: _Look(
    _Sky(
      [Color(0xFF1F2A3A), Color(0xFF2E3A52), Color(0xFF424C66)],
      Brightness.light,
      particle: _rainDrop,
      glow: Color(0xFFE8EEFF),
    ),
    _Sky(
      [Color(0xFF090D18), Color(0xFF141B2E), Color(0xFF222B44)],
      Brightness.light,
      particle: _rainDrop,
      glow: Color(0xFFE8EEFF),
    ),
  ),
};
