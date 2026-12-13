import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/core/config/app_info.dart';
import 'package:weatherwise/features/outfit/domain/thermal_sensitivity.dart';
import 'package:weatherwise/features/outfit/presentation/outfit_controller.dart';
import 'package:weatherwise/features/outfit/presentation/outfit_labels.dart';
import 'package:weatherwise/features/settings/domain/app_settings.dart';
import 'package:weatherwise/features/settings/presentation/settings_controller.dart';
import 'package:weatherwise/features/settings/presentation/settings_widgets.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

/// `/settings`: units, appearance, language, outfit sensitivity and the
/// credits. A choice applies at once and is stored.
class SettingsPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final sensitivity = ref.watch(thermalSensitivityProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                SettingsSection(title: l10n.settingsSectionUnits),
                ChoiceGroup<TemperatureUnit>(
                  title: l10n.settingsTemperatureUnit,
                  value: settings.temperatureUnit,
                  onChanged: notifier.setTemperatureUnit,
                  options: [
                    (.celsius, l10n.settingsUnitCelsius),
                    (.fahrenheit, l10n.settingsUnitFahrenheit),
                  ],
                ),
                ChoiceGroup<WindSpeedUnit>(
                  title: l10n.settingsWindSpeedUnit,
                  value: settings.windSpeedUnit,
                  onChanged: notifier.setWindSpeedUnit,
                  options: [
                    (.kmh, l10n.settingsUnitKmh),
                    (.mph, l10n.settingsUnitMph),
                  ],
                ),
                SettingsSection(title: l10n.settingsSectionAppearance),
                ChoiceGroup<AppThemeMode>(
                  title: l10n.settingsThemeTitle,
                  value: settings.themeMode,
                  onChanged: notifier.setThemeMode,
                  options: [
                    (.system, l10n.settingsThemeSystem),
                    (.light, l10n.settingsThemeLight),
                    (.dark, l10n.settingsThemeDark),
                  ],
                ),
                SettingsSection(title: l10n.settingsSectionLanguage),
                ChoiceGroup<String?>(
                  title: l10n.settingsSectionLanguage,
                  showTitle: false,
                  value: settings.languageCode,
                  onChanged: notifier.setLanguageCode,
                  options: [
                    (null, l10n.settingsLanguageSystem),
                    ('en', l10n.settingsLanguageEnglish),
                    ('tr', l10n.settingsLanguageTurkish),
                  ],
                ),
                SettingsSection(title: l10n.settingsSectionOutfit),
                ChoiceGroup<ThermalSensitivity>(
                  title: l10n.outfitSensitivityTitle,
                  hint: l10n.settingsOutfitHint,
                  value: sensitivity,
                  onChanged: ref.read(thermalSensitivityProvider.notifier).set,
                  options: [
                    for (final value in ThermalSensitivity.values)
                      (value, thermalSensitivityLabel(l10n, value)),
                  ],
                ),
                SettingsSection(title: l10n.settingsSectionAbout),
                AboutBlock(
                  appName: l10n.appTitle,
                  version: l10n.settingsVersion(appVersion),
                  sourceCodeLabel: l10n.settingsSourceCode,
                  repositoryUrl: repositoryUrl,
                  dataSourceTitle: l10n.settingsDataSourceTitle,
                  attribution: l10n.settingsDataSourceAttribution,
                  license: l10n.settingsDataSourceLicense,
                  dataSourceUrl: dataSourceUrl,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
