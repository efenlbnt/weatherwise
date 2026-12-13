import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/settings/domain/app_settings.dart';

/// The units weather values are shown in. Without one above in the tree the
/// units are metric.
class UnitsScope extends InheritedWidget {
  const new({
    required this.temperatureUnit,
    required this.windSpeedUnit,
    required super.child,
    super.key,
  });

  final TemperatureUnit temperatureUnit;
  final WindSpeedUnit windSpeedUnit;

  static ({TemperatureUnit temperature, WindSpeedUnit windSpeed}) of(
    BuildContext context,
  ) {
    final scope = context.dependOnInheritedWidgetOfExactType<UnitsScope>();
    return (
      temperature: scope?.temperatureUnit ?? TemperatureUnit.celsius,
      windSpeed: scope?.windSpeedUnit ?? WindSpeedUnit.kmh,
    );
  }

  @override
  bool updateShouldNotify(UnitsScope oldWidget) =>
      temperatureUnit != oldWidget.temperatureUnit ||
      windSpeedUnit != oldWidget.windSpeedUnit;
}
