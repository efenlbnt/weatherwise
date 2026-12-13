import 'package:alchemist/alchemist.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/core/theme/app_theme.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';
import 'package:weatherwise/features/weather/presentation/widgets/weather_icon.dart';

Future<void> main() async {
  for (final brightness in Brightness.values) {
    final theme = brightness == Brightness.light
        ? AppTheme.light
        : AppTheme.dark;
    await goldenTest(
      'weather icons, ${brightness.name} theme',
      fileName: 'weather_icons_${brightness.name}',
      builder: () => GoldenTestGroup(
        columns: 6,
        children: [
          for (final condition in WeatherCondition.values)
            for (final isDay in [true, false])
              GoldenTestScenario(
                name: '${condition.name} ${isDay ? 'day' : 'night'}',
                child: Theme(
                  data: theme,
                  child: ColoredBox(
                    color: theme.colorScheme.surface,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: IconTheme(
                        data: IconThemeData(color: theme.colorScheme.onSurface),
                        child: WeatherIcon(
                          condition: condition,
                          isDay: isDay,
                          size: 48,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
