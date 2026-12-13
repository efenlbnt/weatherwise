import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/settings/presentation/units_scope.dart';
import 'package:weatherwise/features/weather/domain/daily_forecast.dart';
import 'package:weatherwise/features/weather/presentation/widgets/daily_range.dart';
import 'package:weatherwise/features/weather/presentation/widgets/weather_formatters.dart';
import 'package:weatherwise/features/weather/presentation/widgets/weather_icon.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

/// One row per day with a bar that places the day's temperature range inside
/// the range of the whole list.
class DailyForecastList extends StatelessWidget {
  const new({required this.daily, super.key});

  /// Starts with today.
  final List<DailyForecast> daily;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final overall = overallTemperatureRange(daily);

    return Card(
      // Its parts are announced one by one, not as a single block.
      semanticContainer: false,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.dailyForecastTitle,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 4),
            for (final (index, day) in daily.indexed) ...[
              if (index > 0)
                Divider(height: 1, color: theme.colorScheme.outlineVariant),
              _DailyRow(day: day, isToday: index == 0, overall: overall),
            ],
          ],
        ),
      ),
    );
  }
}

class _DailyRow extends StatelessWidget {
  const new({required this.day, required this.isToday, required this.overall});

  final DailyForecast day;
  final bool isToday;
  final ({double min, double max}) overall;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    // Columns grow with the text size up to a point; beyond it the text
    // shrinks to fit, so narrow screens keep room for the bar.
    final textScale = (MediaQuery.textScalerOf(context).scale(10) / 10).clamp(
      1.0,
      1.3,
    );

    final dayName = formatDayName(l10n, day.date, isToday: isToday);
    final condition = conditionLabel(l10n, day.condition);
    final unit = UnitsScope.of(context).temperature;
    final high = formatTemperature(day.temperatureMax, unit: unit);
    final low = formatTemperature(day.temperatureMin, unit: unit);
    final chance = day.precipitationProbabilityMax;
    final fractions = dailyRangeFractions(
      min: day.temperatureMin,
      max: day.temperatureMax,
      overall: overall,
    );

    return Semantics(
      container: true,
      label: [
        dayName,
        condition,
        if (chance > 0)
          l10n.weatherPrecipitationChance(formatPercent(l10n, chance)),
        l10n.weatherHighLowSemantics(high, low),
      ].join(', '),
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              _Cell(
                width: 50 * textScale,
                alignment: AlignmentDirectional.centerStart,
                child: Text(dayName, style: textTheme.bodyLarge, maxLines: 1),
              ),
              SizedBox(
                width: 34 * textScale,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconTheme(
                      data: IconThemeData(color: colorScheme.primary),
                      child: WeatherIcon(
                        condition: day.condition,
                        isDay: true,
                        size: 22,
                      ),
                    ),
                    if (chance > 0)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          formatPercent(l10n, chance),
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.primary,
                          ),
                          maxLines: 1,
                        ),
                      ),
                  ],
                ),
              ),
              _Cell(
                width: 34 * textScale,
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  low,
                  style: textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: _RangeBarPainter.thickness,
                  child: CustomPaint(
                    painter: _RangeBarPainter(
                      start: fractions.start,
                      end: fractions.end,
                      trackColor: colorScheme.surfaceContainerHighest,
                      coldColor: colorScheme.primary,
                      warmColor: colorScheme.tertiary,
                      textDirection: Directionality.of(context),
                    ),
                  ),
                ),
              ),
              _Cell(
                width: 34 * textScale,
                alignment: AlignmentDirectional.centerEnd,
                child: Text(high, style: textTheme.bodyLarge, maxLines: 1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fixed-width column of a row; its content shrinks instead of overflowing.
class _Cell extends StatelessWidget {
  const new({
    required this.width,
    required this.alignment,
    required this.child,
  });

  final double width;
  final AlignmentGeometry alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: FittedBox(fit: BoxFit.scaleDown, alignment: alignment, child: child),
  );
}

/// A rounded track with the `start`–`end` part filled. The gradient spans
/// the whole track, so a bar's color also tells where in the range it sits.
class _RangeBarPainter extends CustomPainter {
  const new({
    required this.start,
    required this.end,
    required this.trackColor,
    required this.coldColor,
    required this.warmColor,
    required this.textDirection,
  });

  static const thickness = 6.0;

  final double start;
  final double end;
  final Color trackColor;
  final Color coldColor;
  final Color warmColor;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final track = Offset.zero & size;
    final radius = Radius.circular(size.height / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(track, radius),
      Paint()..color = trackColor,
    );

    final rtl = textDirection == TextDirection.rtl;
    // Never thinner than a dot, so a day with min == max stays visible.
    final width = math.max((end - start) * size.width, size.height);
    final left = math.min(start * size.width, size.width - width);
    final bar = Rect.fromLTWH(
      rtl ? size.width - left - width : left,
      0,
      width,
      size.height,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(bar, radius),
      Paint()
        ..shader = LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: [coldColor, warmColor],
        ).createShader(track, textDirection: textDirection),
    );
  }

  @override
  bool shouldRepaint(_RangeBarPainter oldDelegate) =>
      start != oldDelegate.start ||
      end != oldDelegate.end ||
      trackColor != oldDelegate.trackColor ||
      coldColor != oldDelegate.coldColor ||
      warmColor != oldDelegate.warmColor ||
      textDirection != oldDelegate.textDirection;
}
