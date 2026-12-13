import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/settings/presentation/units_scope.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';
import 'package:weatherwise/features/weather/presentation/widgets/weather_formatters.dart';
import 'package:weatherwise/features/weather/presentation/widgets/weather_icon.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

/// Headline of the weather screen: where, how warm and what it is like now.
class CurrentConditions extends StatelessWidget {
  const new({required this.bundle, required this.locationName, super.key});

  final WeatherBundle bundle;

  /// Already localized; the device's own position has no name of its own.
  final String locationName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final current = bundle.current;
    final unit = UnitsScope.of(context).temperature;
    final today = bundle.daily.firstOrNull;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            locationName,
            style: textTheme.titleLarge,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            formatTemperature(current.temperature, unit: unit),
            style: textTheme.displayLarge,
            maxLines: 1,
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // The label next to it already says what the icon shows.
            IconTheme(
              data: IconThemeData(color: colorScheme.primary),
              child: WeatherIcon(
                condition: current.condition,
                isDay: current.isDay,
                size: 32,
                animate: true,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                conditionLabel(l10n, current.condition),
                style: textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          l10n.weatherFeelsLike(
            formatTemperature(current.apparentTemperature, unit: unit),
          ),
          style: textTheme.bodyLarge?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        if (today != null)
          Text(
            l10n.weatherHighLow(
              formatTemperature(today.temperatureMax, unit: unit),
              formatTemperature(today.temperatureMin, unit: unit),
            ),
            semanticsLabel: l10n.weatherHighLowSemantics(
              formatTemperature(today.temperatureMax, unit: unit),
              formatTemperature(today.temperatureMin, unit: unit),
            ),
            style: textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
      ],
    );
  }
}
