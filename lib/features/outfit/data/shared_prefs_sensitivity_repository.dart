import 'package:shared_preferences/shared_preferences.dart';
import 'package:weatherwise/features/outfit/domain/sensitivity_repository.dart';
import 'package:weatherwise/features/outfit/domain/thermal_sensitivity.dart';

class SharedPrefsSensitivityRepository implements SensitivityRepository {
  new(this._prefs);

  final SharedPreferencesAsync _prefs;

  static const _key = 'thermal_sensitivity';

  @override
  Future<ThermalSensitivity> load() async {
    final raw = await _prefs.getString(_key);
    return ThermalSensitivity.values.asNameMap()[raw] ??
        ThermalSensitivity.neutral;
  }

  @override
  Future<void> save(ThermalSensitivity sensitivity) =>
      _prefs.setString(_key, sensitivity.name);
}
