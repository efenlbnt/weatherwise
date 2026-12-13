import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/settings/presentation/units_scope.dart';
import 'package:weatherwise/features/weather/domain/hourly_forecast.dart';
import 'package:weatherwise/features/weather/presentation/widgets/hourly_chart_data.dart';
import 'package:weatherwise/features/weather/presentation/widgets/weather_formatters.dart';
import 'package:weatherwise/features/weather/presentation/widgets/weather_icon.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

/// Next 24 hours: temperature curve on top, chance of precipitation below.
class HourlyForecastSection extends StatelessWidget {
  const new({required this.hourly, super.key});

  static const _maxHours = 24;
  static const _padding = 16.0;
  static const _minSlotWidth = 48.0;

  /// Starts at the current hour.
  final List<HourlyForecast> hourly;

  @override
  Widget build(BuildContext context) {
    final hours = hourly.take(_maxHours).toList();
    if (hours.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final range = temperatureAxisRange(hours);
    final temperatures = hours.map((hour) => hour.temperature);
    final unit = UnitsScope.of(context).temperature;
    // Labels grow with the text size, so the columns do too (up to a point;
    // beyond it the labels shrink to fit).
    final textScale = (MediaQuery.textScalerOf(context).scale(10) / 10).clamp(
      1.0,
      1.6,
    );

    return Card(
      // Its parts are announced one by one, not as a single block.
      semanticContainer: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: _padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: _padding),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.hourlyForecastTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Semantics(
              container: true,
              label: l10n.hourlyForecastSemantics(
                hours.length,
                formatTemperature(temperatures.reduce(math.min), unit: unit),
                formatTemperature(temperatures.reduce(math.max), unit: unit),
                formatPercent(
                  l10n,
                  hours
                      .map((hour) => hour.precipitationProbability)
                      .reduce(math.max),
                ),
              ),
              child: ExcludeSemantics(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // Wide layouts show every hour without scrolling.
                    final slotWidth = math.max(
                      _minSlotWidth * textScale,
                      (constraints.maxWidth - 2 * _padding) / hours.length,
                    );
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: _padding),
                      child: SizedBox(
                        width: slotWidth * hours.length,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _HourLabels(hours: hours),
                            _TemperatureChart(
                              hours: hours,
                              range: range,
                              slotWidth: slotWidth,
                              textScale: textScale,
                            ),
                            const SizedBox(height: 12),
                            _PrecipitationBars(hours: hours),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Text of one hour column; shrinks instead of spilling into its neighbors.
class _SlotText extends StatelessWidget {
  const new(this.text, {this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(text, style: style, maxLines: 1),
  );
}

class _HourLabels extends StatelessWidget {
  const new({required this.hours});

  final List<HourlyForecast> hours;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final style = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Row(
      children: [
        for (final hour in hours)
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SlotText(formatHour(l10n, hour.time), style: style),
                const SizedBox(height: 6),
                IconTheme(
                  data: IconThemeData(color: theme.colorScheme.primary),
                  child: WeatherIcon(
                    condition: hour.condition,
                    isDay: hour.isDay,
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TemperatureChart extends StatelessWidget {
  const new({
    required this.hours,
    required this.range,
    required this.slotWidth,
    required this.textScale,
  });

  static const _chartHeight = 72.0;
  static const _labelGap = 6.0;

  final List<HourlyForecast> hours;
  final ({double min, double max}) range;
  final double slotWidth;
  final double textScale;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    final unit = UnitsScope.of(context).temperature;
    // Room above the chart for the label of the warmest hour.
    final labelHeight = 20 * textScale;

    return SizedBox(
      height: labelHeight + _labelGap + _chartHeight,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: _chartHeight,
            child: LineChart(
              LineChartData(
                // Half a column on each side centers every spot in its
                // column.
                minX: -0.5,
                maxX: hours.length - 0.5,
                minY: range.min,
                maxY: range.max,
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineTouchData: const LineTouchData(enabled: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: temperatureSpots(hours),
                    isCurved: true,
                    preventCurveOverShooting: true,
                    color: color,
                    barWidth: 2.5,
                    dotData: FlDotData(
                      getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                        radius: 3,
                        color: color,
                        strokeWidth: 0,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          color.withValues(alpha: 0.3),
                          color.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          for (final (index, hour) in hours.indexed)
            Positioned(
              left: index * slotWidth,
              width: slotWidth,
              height: labelHeight,
              bottom:
                  _chartHeight * temperatureFraction(hour.temperature, range) +
                  _labelGap,
              child: _SlotText(
                formatTemperature(hour.temperature, unit: unit),
                style: theme.textTheme.labelLarge,
              ),
            ),
        ],
      ),
    );
  }
}

class _PrecipitationBars extends StatelessWidget {
  const new({required this.hours});

  static const _barHeight = 28.0;
  static const _barWidth = 14.0;

  final List<HourlyForecast> hours;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final style = theme.textTheme.labelSmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );

    return Row(
      children: [
        for (final hour in hours)
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: _barWidth,
                  height: _barHeight,
                  alignment: Alignment.bottomCenter,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(_barWidth / 2),
                  ),
                  child: FractionallySizedBox(
                    heightFactor: precipitationFraction(
                      hour.precipitationProbability,
                    ),
                    child: ColoredBox(
                      color: colorScheme.primary,
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                _SlotText(
                  formatPercent(l10n, hour.precipitationProbability),
                  style: style,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
