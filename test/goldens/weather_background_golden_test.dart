import 'package:alchemist/alchemist.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/core/theme/app_theme.dart';
import 'package:weatherwise/core/theme/weather_palette.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';
import 'package:weatherwise/features/weather/presentation/background/weather_background.dart';
import 'package:weatherwise/features/weather/presentation/widgets/current_conditions.dart';
import 'package:weatherwise/features/weather/presentation/widgets/daily_forecast_list.dart';
import 'package:weatherwise/features/weather/presentation/widgets/hourly_forecast_section.dart';
import 'package:weatherwise/features/weather/presentation/widgets/weather_details_grid.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

import '../helpers/weather.dart';

const Size _phone = Size(390, 844);

const List<WeatherCondition> _conditions = [
  WeatherCondition.clear,
  WeatherCondition.cloudy,
  WeatherCondition.fog,
  WeatherCondition.rain,
  WeatherCondition.snow,
  WeatherCondition.thunderstorm,
];

/// The backdrop of the home screen with the weather sections over it, on a
/// still frame. The outfit card is left out: its emojis are drawn by a
/// system font, which differs between machines.
class _Scenario extends StatelessWidget {
  const new({
    required this.condition,
    required this.isDay,
    required this.brightness,
  });

  final WeatherCondition condition;
  final bool isDay;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    final base = brightness == Brightness.light
        ? AppTheme.light
        : AppTheme.dark;
    final source = weatherBundle();
    final bundle = source.copyWith(
      current: source.current.copyWith(condition: condition, isDay: isDay),
    );
    final palette = WeatherPalette.of(
      condition,
      isDay: isDay,
      themeBrightness: brightness,
    );

    return SizedBox.fromSize(
      size: _phone,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: Localizations(
          locale: const Locale('en'),
          delegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          child: Theme(
            data: AppTheme.onWeather(palette),
            child: WeatherBackground(
              condition: condition,
              isDay: isDay,
              themeBrightness: base.brightness,
              child: _Sections(bundle: bundle),
            ),
          ),
        ),
      ),
    );
  }
}

class _Sections extends StatelessWidget {
  const new({required this.bundle});

  final WeatherBundle bundle;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 56, 16, 16),
        child: Column(
          spacing: 16,
          children: [
            CurrentConditions(bundle: bundle, locationName: 'Istanbul'),
            HourlyForecastSection(hourly: bundle.hourly),
            DailyForecastList(daily: bundle.daily),
            WeatherDetailsGrid(bundle: bundle),
          ],
        ),
      ),
    );
  }
}

Future<void> main() async {
  for (final brightness in Brightness.values) {
    await goldenTest(
      'weather background, ${brightness.name} theme',
      fileName: 'weather_background_${brightness.name}',
      builder: () => GoldenTestGroup(
        columns: _conditions.length,
        children: [
          for (final isDay in [true, false])
            for (final condition in _conditions)
              GoldenTestScenario(
                name: '${condition.name} ${isDay ? 'day' : 'night'}',
                child: _Scenario(
                  condition: condition,
                  isDay: isDay,
                  brightness: brightness,
                ),
              ),
        ],
      ),
    );
  }
}
