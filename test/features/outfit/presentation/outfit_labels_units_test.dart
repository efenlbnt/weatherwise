import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/outfit/domain/outfit_input.dart';
import 'package:weatherwise/features/outfit/domain/outfit_reason.dart';
import 'package:weatherwise/features/outfit/domain/thermal_sensitivity.dart';
import 'package:weatherwise/features/outfit/presentation/outfit_labels.dart';
import 'package:weatherwise/features/settings/domain/app_settings.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final tr = lookupAppLocalizations(const Locale('tr'));

  setUpAll(initializeDateFormatting);

  const input = OutfitInput(
    apparentTemperature: 1,
    temperatureMin: -5,
    temperatureMax: 5,
    precipitationProbability: 60,
    isSnow: false,
    windSpeed: 40,
    uvIndex: 3,
    sensitivity: ThermalSensitivity.neutral,
  );

  String label(
    AppLocalizations l10n,
    OutfitReason reason, {
    TemperatureUnit temperature = TemperatureUnit.celsius,
    WindSpeedUnit windSpeed = WindSpeedUnit.kmh,
  }) => outfitReasonLabel(
    l10n,
    reason,
    input: input,
    temperatureUnit: temperature,
    windSpeedUnit: windSpeed,
  );

  group('feels-like reasons', () {
    test('are in Celsius by default', () {
      expect(label(en, OutfitReason.cold), 'Feels like 1° — dress warmly');
      expect(label(tr, OutfitReason.cold), 'Hissedilen 1° — kalın giyin');
    });

    test('are converted to Fahrenheit (1 °C feels like 34 °F)', () {
      const f = TemperatureUnit.fahrenheit;

      expect(
        label(en, OutfitReason.cold, temperature: f),
        'Feels like 34° — dress warmly',
      );
      expect(
        label(en, OutfitReason.freezing, temperature: f),
        'Feels like 34° — bundle up',
      );
      expect(
        label(tr, OutfitReason.freezing, temperature: f),
        'Hissedilen 34° — sıkı giyin',
      );
    });

    test('do not depend on the wind unit', () {
      expect(
        label(en, OutfitReason.cool, windSpeed: WindSpeedUnit.mph),
        'Feels like 1° — bring a light layer',
      );
    });
  });

  group('wind reason', () {
    test('is in km/h by default', () {
      expect(
        label(en, OutfitReason.windy),
        'Wind 40 km/h — it will feel cooler',
      );
      expect(
        label(tr, OutfitReason.windy),
        'Rüzgar 40 km/sa — daha serin hissedilir',
      );
    });

    test('is converted to mph (40 km/h is 25 mph)', () {
      const mph = WindSpeedUnit.mph;

      expect(
        label(en, OutfitReason.windy, windSpeed: mph),
        'Wind 25 mph — it will feel cooler',
      );
      expect(
        label(tr, OutfitReason.windy, windSpeed: mph),
        'Rüzgar 25 mil/sa — daha serin hissedilir',
      );
    });

    test('does not depend on the temperature unit', () {
      expect(
        label(en, OutfitReason.windy, temperature: TemperatureUnit.fahrenheit),
        'Wind 40 km/h — it will feel cooler',
      );
    });
  });

  group('temperature swing reason', () {
    test('shows both ends in the chosen unit', () {
      expect(
        label(en, OutfitReason.bigTemperatureSwing),
        '-5° to 5° today — dress in layers',
      );
      expect(
        label(
          en,
          OutfitReason.bigTemperatureSwing,
          temperature: TemperatureUnit.fahrenheit,
        ),
        '23° to 41° today — dress in layers',
      );
      expect(
        label(
          tr,
          OutfitReason.bigTemperatureSwing,
          temperature: TemperatureUnit.fahrenheit,
        ),
        'Gün içinde 23° – 41° — kat kat giyin',
      );
    });
  });

  test('reasons without a measured value are the same in every unit', () {
    expect(
      label(
        en,
        OutfitReason.rainLikely,
        temperature: TemperatureUnit.fahrenheit,
        windSpeed: WindSpeedUnit.mph,
      ),
      label(en, OutfitReason.rainLikely),
    );
    expect(
      label(
        tr,
        OutfitReason.feelsColdPreference,
        temperature: TemperatureUnit.fahrenheit,
      ),
      label(tr, OutfitReason.feelsColdPreference),
    );
  });
}
