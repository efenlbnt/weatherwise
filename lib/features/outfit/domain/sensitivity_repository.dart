import 'package:weatherwise/features/outfit/domain/thermal_sensitivity.dart';

abstract interface class SensitivityRepository {
  /// The stored sensitivity; [ThermalSensitivity.neutral] when nothing is
  /// stored or the stored value is not a known one. Throws when the storage
  /// cannot be read.
  Future<ThermalSensitivity> load();

  Future<void> save(ThermalSensitivity sensitivity);
}
