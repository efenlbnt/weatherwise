import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/settings/presentation/units_scope.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';
import 'package:weatherwise/features/weather/presentation/widgets/weather_formatters.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

/// Number of detail cards per row for the available [width]: 2 to 4.
int detailsGridColumns(double width) => (width / 180).floor().clamp(2, 4);

/// Cards for wind, humidity, UV index, sunrise, sunset and precipitation.
class WeatherDetailsGrid extends StatelessWidget {
  const new({required this.bundle, super.key});

  static const _spacing = 12.0;

  final WeatherBundle bundle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final current = bundle.current;
    final today = bundle.daily.firstOrNull;
    final uvIndex = current.uvIndex;
    final windUnit = UnitsScope.of(context).windSpeed;

    final cards = [
      _DetailCard(
        icon: Icons.air,
        label: l10n.detailWind,
        value: formatWindSpeed(l10n, current.windSpeed, unit: windUnit),
        caption: windDirectionLabel(l10n, current.windDirection),
      ),
      _DetailCard(
        icon: Icons.water_drop_outlined,
        label: l10n.detailHumidity,
        value: formatPercent(l10n, current.humidity),
      ),
      _DetailCard(
        icon: Icons.wb_sunny_outlined,
        label: l10n.detailUv,
        value: formatUvIndex(l10n, uvIndex),
        caption: uvIndex == null ? null : uvLevelLabel(l10n, uvIndex),
      ),
      if (today != null) ...[
        _DetailCard(
          icon: Icons.wb_twilight,
          label: l10n.detailSunrise,
          value: formatHour(l10n, today.sunrise),
        ),
        _DetailCard(
          icon: Icons.nights_stay_outlined,
          label: l10n.detailSunset,
          value: formatHour(l10n, today.sunset),
        ),
      ],
      _DetailCard(
        icon: Icons.umbrella_outlined,
        label: l10n.detailPrecipitation,
        value: formatPrecipitation(l10n, current.precipitation),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = detailsGridColumns(constraints.maxWidth);
        return Column(
          mainAxisSize: MainAxisSize.min,
          spacing: _spacing,
          children: [
            for (var start = 0; start < cards.length; start += columns)
              // Cards of a row share the height of the tallest one.
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _spacing,
                  children: [
                    for (var i = start; i < start + columns; i++)
                      Expanded(
                        child: i < cards.length
                            ? cards[i]
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DetailCard extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.value,
    this.caption,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ExcludeSemantics(
                  child: Icon(
                    icon,
                    size: 18,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  // Shrinks rather than breaking a word in two.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      label,
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(value, style: textTheme.titleLarge, maxLines: 1),
            ),
            if (caption case final caption?)
              Text(
                caption,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),
    );
  }
}
