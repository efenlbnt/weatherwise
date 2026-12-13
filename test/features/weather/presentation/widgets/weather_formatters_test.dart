import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/settings/domain/app_settings.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';
import 'package:weatherwise/features/weather/presentation/widgets/weather_formatters.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final tr = lookupAppLocalizations(const Locale('tr'));

  setUpAll(initializeDateFormatting);

  group('formatTemperature', () {
    test('rounds to whole degrees', () {
      expect(formatTemperature(21.4), '21°');
      expect(formatTemperature(21.5), '22°');
      expect(formatTemperature(0), '0°');
    });

    test('rounds negative temperatures away from zero at .5', () {
      expect(formatTemperature(-3.4), '-3°');
      expect(formatTemperature(-3.5), '-4°');
      expect(formatTemperature(-12), '-12°');
    });

    test('never prints a negative zero', () {
      expect(formatTemperature(-0.4), '0°');
      expect(formatTemperature(-0), '0°');
      expect(formatTemperature(0.4), '0°');
    });
  });

  test('formatTemperature converts to Fahrenheit without a unit letter', () {
    expect(formatTemperature(21, unit: TemperatureUnit.fahrenheit), '70°');
    expect(formatTemperature(-40, unit: TemperatureUnit.fahrenheit), '-40°');
  });

  test('formatWindSpeed converts to mph', () {
    expect(formatWindSpeed(en, 12, unit: WindSpeedUnit.mph), '7 mph');
    expect(formatWindSpeed(tr, 12, unit: WindSpeedUnit.mph), '7 mil/sa');
  });

  group('formatTemperature in Fahrenheit', () {
    String f(double celsius) =>
        formatTemperature(celsius, unit: TemperatureUnit.fahrenheit);

    test('rounds the converted value, not the Celsius one', () {
      // 20.3 °C = 68.54 °F.
      expect(f(20.3), '69°');
      // 20.2 °C = 68.36 °F.
      expect(f(20.2), '68°');
      // 21.5 °C = 70.7 °F while 21.5 rounds to 22 in Celsius.
      expect(f(21.5), '71°');
    });

    test('rounds at the half degree of the converted value', () {
      // -17.5 °C = 0.5 °F exactly.
      expect(f(-17.5), '1°');
      // -17.6 °C = 0.32 °F.
      expect(f(-17.6), '0°');
    });

    test('never prints a negative zero', () {
      // -17.9 °C = -0.22 °F, which rounds to negative zero.
      expect(f(-17.9), '0°');
      expect(f(0), '32°');
      expect(f(-17.7777777), '0°');
    });

    test('keeps the sign of values below zero', () {
      // -30 °C = -22 °F.
      expect(f(-30), '-22°');
      // -40.3 °C = -40.54 °F.
      expect(f(-40.3), '-41°');
      expect(f(-10), '14°');
    });

    test('Celsius is unchanged', () {
      expect(formatTemperature(20.3), '20°');
      expect(formatTemperature(-3.5), '-4°');
    });
  });

  group('formatWindSpeed in mph', () {
    String mph(AppLocalizations l10n, double kmh) =>
        formatWindSpeed(l10n, kmh, unit: WindSpeedUnit.mph);

    test('rounds the converted value', () {
      // 12.9 km/h = 8.02 mph.
      expect(mph(en, 12.9), '8 mph');
      // 16 km/h = 9.94 mph.
      expect(mph(en, 16), '10 mph');
      expect(mph(tr, 16), '10 mil/sa');
    });

    test('calm air is zero', () {
      expect(mph(en, 0), '0 mph');
      // 0.8 km/h = 0.497 mph, 0.81 km/h = 0.503 mph.
      expect(mph(en, 0.8), '0 mph');
      expect(mph(en, 0.81), '1 mph');
    });

    test('the default unit is still km/h', () {
      expect(formatWindSpeed(en, 12), '12 km/h');
      expect(formatWindSpeed(tr, 12), '12 km/sa');
    });
  });

  test('formatWindSpeed rounds and adds the localized unit', () {
    expect(formatWindSpeed(en, 12.4), '12 km/h');
    expect(formatWindSpeed(en, 2.5), '3 km/h');
    expect(formatWindSpeed(tr, 12.4), '12 km/sa');
  });

  test('formatPercent puts the sign where the locale wants it', () {
    expect(formatPercent(en, 45), '45%');
    expect(formatPercent(tr, 45), '%45');
    expect(formatPercent(en, 0), '0%');
    expect(formatPercent(tr, 100), '%100');
  });

  test('formatPrecipitation shows at most one decimal', () {
    expect(formatPrecipitation(en, 0), '0 mm');
    expect(formatPrecipitation(en, 1.2), '1.2 mm');
    expect(formatPrecipitation(en, 3), '3 mm');
    expect(formatPrecipitation(tr, 1.2), '1,2 mm');
  });

  group('formatHour', () {
    // Wall-clock values at the location, UTC-flagged: the text must not
    // depend on the time zone of the device running the test.
    test('prints the wall-clock time as it is, 24-hour', () {
      expect(formatHour(en, DateTime.utc(2026, 12, 13, 14)), '14:00');
      expect(formatHour(en, DateTime.utc(2026, 12, 13, 8, 5)), '08:05');
      expect(formatHour(en, DateTime.utc(2026, 12, 13)), '00:00');
      expect(formatHour(en, DateTime.utc(2026, 12, 13, 23, 59)), '23:59');
      expect(formatHour(tr, DateTime.utc(2026, 12, 13, 17, 36)), '17:36');
    });
  });

  group('formatDayName', () {
    // 2026-12-13 is a Sunday.
    test('is the short weekday name', () {
      expect(
        formatDayName(en, DateTime.utc(2026, 12, 13), isToday: false),
        'Sun',
      );
      expect(
        formatDayName(en, DateTime.utc(2026, 12, 14), isToday: false),
        'Mon',
      );
      expect(
        formatDayName(tr, DateTime.utc(2026, 12, 13), isToday: false),
        'Paz',
      );
      expect(
        formatDayName(tr, DateTime.utc(2026, 12, 14), isToday: false),
        'Pzt',
      );
    });

    test('does not shift the day near midnight', () {
      expect(
        formatDayName(en, DateTime.utc(2026, 12, 13, 23, 59), isToday: false),
        'Sun',
      );
      expect(
        formatDayName(en, DateTime.utc(2026, 12, 13, 0, 1), isToday: false),
        'Sun',
      );
    });

    test('is "Today" for today', () {
      expect(
        formatDayName(en, DateTime.utc(2026, 12, 13), isToday: true),
        'Today',
      );
      expect(
        formatDayName(tr, DateTime.utc(2026, 12, 13), isToday: true),
        'Bugün',
      );
    });
  });

  group('windDirectionLabel', () {
    // Each sector is 45° wide, centered on its compass point.
    const sectors = {
      0: 'N',
      22: 'N',
      23: 'NE',
      45: 'NE',
      67: 'NE',
      68: 'E',
      90: 'E',
      112: 'E',
      113: 'SE',
      135: 'SE',
      157: 'SE',
      158: 'S',
      180: 'S',
      202: 'S',
      203: 'SW',
      225: 'SW',
      247: 'SW',
      248: 'W',
      270: 'W',
      292: 'W',
      293: 'NW',
      315: 'NW',
      337: 'NW',
      338: 'N',
      359: 'N',
      360: 'N',
    };

    for (final MapEntry(key: degrees, value: label) in sectors.entries) {
      test('$degrees° is $label', () {
        expect(windDirectionLabel(en, degrees), label);
      });
    }

    test('wraps degrees outside 0–360', () {
      expect(windDirectionLabel(en, 405), 'NE');
      expect(windDirectionLabel(en, 720), 'N');
      expect(windDirectionLabel(en, -45), 'NW');
    });

    test('is localized', () {
      expect(
        [for (var d = 0; d < 360; d += 45) windDirectionLabel(tr, d)],
        ['K', 'KD', 'D', 'GD', 'G', 'GB', 'B', 'KB'],
      );
    });
  });

  group('formatUvIndex', () {
    test('rounds to a whole number', () {
      expect(formatUvIndex(en, 0), '0');
      expect(formatUvIndex(en, 2.6), '3');
      expect(formatUvIndex(en, 11.2), '11');
    });

    test('is a dash when the index is not available', () {
      expect(formatUvIndex(en, null), '–');
      expect(formatUvIndex(tr, null), '–');
    });
  });

  group('uvLevelLabel', () {
    // WHO categories on the rounded index: 0–2, 3–5, 6–7, 8–10, 11+.
    final levels = <double, String>{
      0.0: 'Low',
      2.0: 'Low',
      2.4: 'Low',
      2.5: 'Moderate',
      3.0: 'Moderate',
      5.4: 'Moderate',
      5.5: 'High',
      6.0: 'High',
      7.4: 'High',
      7.5: 'Very high',
      8.0: 'Very high',
      10.4: 'Very high',
      10.5: 'Extreme',
      11.0: 'Extreme',
      14.0: 'Extreme',
    };

    for (final MapEntry(key: uvIndex, value: label) in levels.entries) {
      test('$uvIndex is $label', () {
        expect(uvLevelLabel(en, uvIndex), label);
      });
    }

    test('is localized', () {
      expect(
        [
          for (final uv in <double>[0, 3, 6, 8, 11]) uvLevelLabel(tr, uv),
        ],
        ['Düşük', 'Orta', 'Yüksek', 'Çok yüksek', 'Aşırı'],
      );
    });
  });

  group('conditionLabel', () {
    for (final condition in WeatherCondition.values) {
      test('${condition.name} has a label in English and Turkish', () {
        expect(conditionLabel(en, condition).trim(), isNotEmpty);
        expect(conditionLabel(tr, condition).trim(), isNotEmpty);
      });
    }

    test('labels are distinct', () {
      for (final l10n in [en, tr]) {
        final labels = WeatherCondition.values
            .map((condition) => conditionLabel(l10n, condition))
            .toSet();
        expect(labels, hasLength(WeatherCondition.values.length));
      }
    });

    test('spot checks', () {
      expect(
        conditionLabel(en, WeatherCondition.partlyCloudy),
        'Partly cloudy',
      );
      expect(conditionLabel(tr, WeatherCondition.rain), 'Yağmurlu');
    });
  });
}
