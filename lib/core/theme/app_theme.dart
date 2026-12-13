import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/core/theme/weather_palette.dart';

/// Base Material 3 themes, and the one for content over a weather backdrop.
abstract final class AppTheme {
  /// Sky blue; the single source for both color schemes.
  static const _seed = Color(0xFF2E8BD8);

  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  /// Seen through glass: cards let the weather backdrop show through.
  static const _scrimForDarkText = Color(0x42FFFFFF);
  static const _scrimForLightText = Color(0x38000000);

  static final ThemeData _onLightSky = _build(
    Brightness.light,
    _scrimForDarkText,
  );
  static final ThemeData _onDarkSky = _build(
    Brightness.dark,
    _scrimForLightText,
  );

  /// The theme of content laid over a backdrop of [palette]: dark text on a
  /// light sky, light text on a dark one; a transparent app bar and
  /// translucent cards.
  static ThemeData onWeather(WeatherPalette palette) =>
      palette.foreground == Brightness.dark ? _onLightSky : _onDarkSky;

  /// With a [cardColor] it is a theme for the weather backdrop.
  static ThemeData _build(Brightness brightness, [Color? cardColor]) {
    final seeded = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );
    final colorScheme = cardColor == null ? seeded : _legible(seeded);
    final base = ThemeData(useMaterial3: true, colorScheme: colorScheme);
    // The text theme colors itself from the brightness; over a gradient they
    // follow the stronger on-surface colors.
    final textTheme = cardColor == null
        ? base.textTheme
        : base.textTheme.apply(
            bodyColor: colorScheme.onSurface,
            displayColor: colorScheme.onSurface,
          );

    return base.copyWith(
      textTheme: textTheme.copyWith(
        displayLarge: textTheme.displayLarge?.copyWith(
          fontWeight: FontWeight.w300,
        ),
        headlineMedium: textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        titleLarge: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: cardColor == null
            ? colorScheme.surface
            : Colors.transparent,
        foregroundColor: colorScheme.onSurface,
        // The bar is transparent: say which status bar icons read on the sky.
        systemOverlayStyle: cardColor == null
            ? null
            : (brightness == Brightness.dark
                      ? SystemUiOverlayStyle.light
                      : SystemUiOverlayStyle.dark)
                  .copyWith(statusBarColor: Colors.transparent),
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: cardColor ?? colorScheme.surfaceContainerHigh,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  /// [scheme] with stronger text colors, to read over any gradient.
  static ColorScheme _legible(ColorScheme scheme) {
    final extreme = scheme.brightness == Brightness.light
        ? const Color(0xFF000000)
        : const Color(0xFFFFFFFF);
    return scheme.copyWith(
      onSurface: Color.lerp(scheme.onSurface, extreme, 0.6),
      onSurfaceVariant: Color.lerp(scheme.onSurfaceVariant, extreme, 0.45),
      // Accents carry small text and icons too; they keep their hue.
      primary: Color.lerp(scheme.primary, extreme, 0.55),
      error: Color.lerp(scheme.error, extreme, 0.55),
    );
  }
}
