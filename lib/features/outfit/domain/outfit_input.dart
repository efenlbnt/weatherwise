import 'package:weatherwise/features/outfit/domain/thermal_sensitivity.dart';

/// Weather facts the outfit engine decides on.
class OutfitInput {
  const new({
    required this.apparentTemperature,
    required this.temperatureMin,
    required this.temperatureMax,
    required this.precipitationProbability,
    required this.isSnow,
    required this.windSpeed,
    required this.uvIndex,
    required this.sensitivity,
  });

  /// What it feels like right now, °C.
  final double apparentTemperature;

  /// Lowest temperature of the day, °C.
  final double temperatureMin;

  /// Highest temperature of the day, °C.
  final double temperatureMax;

  /// Highest precipitation probability for the rest of the day, 0–100 %.
  final int precipitationProbability;

  /// Whether the expected precipitation is snow rather than rain.
  final bool isSnow;

  /// km/h.
  final double windSpeed;

  /// Highest UV index of the day.
  final double uvIndex;

  final ThermalSensitivity sensitivity;
}
