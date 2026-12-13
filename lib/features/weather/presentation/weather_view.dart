import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/outfit/presentation/outfit_card.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';
import 'package:weatherwise/features/weather/presentation/widgets/current_conditions.dart';
import 'package:weatherwise/features/weather/presentation/widgets/daily_forecast_list.dart';
import 'package:weatherwise/features/weather/presentation/widgets/hourly_forecast_section.dart';
import 'package:weatherwise/features/weather/presentation/widgets/last_updated_indicator.dart';
import 'package:weatherwise/features/weather/presentation/widgets/weather_details_grid.dart';

/// The weather of one location, laid out for the available width: a single
/// column, or two side by side from [twoColumnBreakpoint] on.
///
/// Like its sections, it does not scroll on its own.
class WeatherView extends StatelessWidget {
  const new({
    required this.bundle,
    required this.locationName,
    this.isOffline = false,
    super.key,
  });

  /// Available width from which the forecast moves next to the conditions.
  static const twoColumnBreakpoint = 840.0;

  /// Widest a single column gets; wider screens center it.
  static const maxColumnWidth = 600.0;

  static const _maxTwoColumnWidth = 1200.0;
  static const _spacing = 16.0;

  final WeatherBundle bundle;

  /// Already localized; the device's own position has no name of its own.
  final String locationName;

  /// The weather is a stored one, because the network failed.
  final bool isOffline;

  @override
  Widget build(BuildContext context) {
    final current = Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        CurrentConditions(bundle: bundle, locationName: locationName),
        LastUpdatedIndicator(fetchedAt: bundle.fetchedAt, isOffline: isOffline),
      ],
    );
    final outfit = OutfitCard(bundle: bundle);
    final hourly = HourlyForecastSection(hourly: bundle.hourly);
    final daily = DailyForecastList(daily: bundle.daily);
    final details = WeatherDetailsGrid(bundle: bundle);

    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns = constraints.maxWidth >= twoColumnBreakpoint;
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: twoColumns ? _maxTwoColumnWidth : maxColumnWidth,
            ),
            child: twoColumns
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 24,
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 24,
                          children: [current, outfit, details],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          spacing: _spacing,
                          children: [hourly, daily],
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      current,
                      const SizedBox(height: 24),
                      outfit,
                      const SizedBox(height: _spacing),
                      hourly,
                      const SizedBox(height: _spacing),
                      daily,
                      const SizedBox(height: _spacing),
                      details,
                    ],
                  ),
          ),
        );
      },
    );
  }
}
