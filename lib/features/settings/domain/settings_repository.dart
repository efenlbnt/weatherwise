import 'package:weatherwise/features/settings/domain/app_settings.dart';

abstract interface class SettingsRepository {
  /// The stored settings; each field that is missing or not a known value is
  /// the default. Throws when the storage cannot be read.
  Future<AppSettings> load();

  Future<void> save(AppSettings settings);
}
