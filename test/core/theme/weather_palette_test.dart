import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/core/theme/app_theme.dart';
import 'package:weatherwise/core/theme/contrast.dart';
import 'package:weatherwise/core/theme/weather_palette.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';

void main() {
  group('contrastRatio', () {
    test('is 21 for black on white, in either order', () {
      const black = Color(0xFF000000);
      const white = Color(0xFFFFFFFF);
      expect(contrastRatio(black, white), closeTo(21, 0.01));
      expect(contrastRatio(white, black), closeTo(21, 0.01));
    });

    test('is 1 for a color against itself', () {
      expect(
        contrastRatio(const Color(0xFF2E8BD8), const Color(0xFF2E8BD8)),
        1,
      );
    });
  });

  group('WeatherPalette.of', () {
    for (final condition in WeatherCondition.values) {
      for (final isDay in [true, false]) {
        for (final themeBrightness in Brightness.values) {
          final name = '${condition.name} day=$isDay ${themeBrightness.name}';

          test('$name has a three-color gradient', () {
            final palette = WeatherPalette.of(
              condition,
              isDay: isDay,
              themeBrightness: themeBrightness,
            );
            expect(palette.gradient, hasLength(3));
          });

          // Body text and secondary text must read over the whole gradient.
          test('$name has AA contrast for its text', () {
            final palette = WeatherPalette.of(
              condition,
              isDay: isDay,
              themeBrightness: themeBrightness,
            );
            final scheme = AppTheme.onWeather(palette).colorScheme;
            for (final stop in palette.gradient) {
              expect(
                contrastRatio(scheme.onSurface, stop),
                greaterThanOrEqualTo(4.5),
                reason: 'onSurface over $stop',
              );
              expect(
                contrastRatio(scheme.onSurfaceVariant, stop),
                greaterThanOrEqualTo(4.5),
                reason: 'onSurfaceVariant over $stop',
              );
            }
          });

          // Accent colors carry small text (the offline label, rain chance)
          // and the condition icon, bare and on a card.
          test('$name has AA contrast for its accents', () {
            final palette = WeatherPalette.of(
              condition,
              isDay: isDay,
              themeBrightness: themeBrightness,
            );
            final theme = AppTheme.onWeather(palette);
            final scheme = theme.colorScheme;
            final card = theme.cardTheme.color!;
            for (final stop in palette.gradient) {
              final onCard = Color.alphaBlend(card, stop);
              final roles = {
                'primary': scheme.primary,
                'error': scheme.error,
                'onSurface': scheme.onSurface,
                'onSurfaceVariant': scheme.onSurfaceVariant,
              };
              for (final MapEntry(:key, :value) in roles.entries) {
                expect(
                  contrastRatio(value, onCard),
                  greaterThanOrEqualTo(4.5),
                  reason: '$key on a card over $stop',
                );
              }
              for (final role in ['primary', 'error']) {
                expect(
                  contrastRatio(roles[role]!, stop),
                  greaterThanOrEqualTo(4.5),
                  reason: '$role over $stop',
                );
              }
            }
          });

          // The clouds drift right behind the header text.
          test('$name keeps its text readable under clouds', () {
            final palette = WeatherPalette.of(
              condition,
              isDay: isDay,
              themeBrightness: themeBrightness,
            );
            if (palette.cloud.a == 0) return;
            final scheme = AppTheme.onWeather(palette).colorScheme;
            for (final stop in palette.gradient) {
              final once = Color.alphaBlend(palette.cloud, stop);
              final twice = Color.alphaBlend(palette.cloud, once);
              for (final behind in [once, twice]) {
                for (final MapEntry(:key, :value) in {
                  'onSurface': scheme.onSurface,
                  'onSurfaceVariant': scheme.onSurfaceVariant,
                  'primary': scheme.primary,
                }.entries) {
                  expect(
                    contrastRatio(value, behind),
                    greaterThanOrEqualTo(4.5),
                    reason: '$key under cloud over $stop',
                  );
                }
              }
            }
          });
        }
      }
    }

    test('in a dark theme a rainy day is still lighter than its night', () {
      for (final condition in [
        WeatherCondition.drizzle,
        WeatherCondition.rain,
        WeatherCondition.showers,
        WeatherCondition.freezingRain,
        WeatherCondition.thunderstorm,
      ]) {
        double top(bool isDay) => WeatherPalette.of(
          condition,
          isDay: isDay,
          themeBrightness: Brightness.dark,
        ).gradient.last.computeLuminance();
        expect(
          top(true),
          greaterThan(top(false) * 1.1),
          reason: condition.name,
        );
      }
    });

    test('a dark theme always has light text, on a dimmer gradient', () {
      for (final condition in WeatherCondition.values) {
        final light = WeatherPalette.of(
          condition,
          isDay: true,
          themeBrightness: Brightness.light,
        );
        final dark = WeatherPalette.of(
          condition,
          isDay: true,
          themeBrightness: Brightness.dark,
        );
        expect(dark.foreground, Brightness.light);
        expect(
          dark.gradient.first.computeLuminance(),
          lessThan(light.gradient.first.computeLuminance()),
          reason: condition.name,
        );
      }
    });
  });

  group('AppTheme.onWeather', () {
    test('has dark text over a light sky and light text over a dark one', () {
      final onLightSky = AppTheme.onWeather(
        WeatherPalette.of(
          WeatherCondition.clear,
          isDay: true,
          themeBrightness: Brightness.light,
        ),
      );
      final onDarkSky = AppTheme.onWeather(
        WeatherPalette.of(
          WeatherCondition.rain,
          isDay: false,
          themeBrightness: Brightness.light,
        ),
      );
      expect(onLightSky.colorScheme.brightness, Brightness.light);
      expect(onDarkSky.colorScheme.brightness, Brightness.dark);
    });

    test('has translucent cards and a transparent app bar', () {
      final theme = AppTheme.onWeather(
        WeatherPalette.of(
          WeatherCondition.snow,
          isDay: true,
          themeBrightness: Brightness.light,
        ),
      );
      expect(theme.cardTheme.color!.a, lessThan(0.5));
      expect(theme.appBarTheme.backgroundColor, const Color(0x00000000));
    });

    test('draws the status bar icons to match its text', () {
      for (final condition in WeatherCondition.values) {
        for (final isDay in [true, false]) {
          for (final themeBrightness in Brightness.values) {
            final palette = WeatherPalette.of(
              condition,
              isDay: isDay,
              themeBrightness: themeBrightness,
            );
            final style = AppTheme.onWeather(palette)
                .appBarTheme
                .systemOverlayStyle;
            final light = palette.foreground == Brightness.light;
            expect(
              style?.statusBarIconBrightness,
              light ? Brightness.light : Brightness.dark,
              reason: '${condition.name} day=$isDay ${themeBrightness.name}',
            );
            expect(style!.statusBarColor, const Color(0x00000000));
          }
        }
      }
    });
  });
}
