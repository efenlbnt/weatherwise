import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weatherwise/features/settings/data/shared_prefs_settings_repository.dart';
import 'package:weatherwise/features/settings/domain/settings_repository.dart';

part 'settings_providers.g.dart';

@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) =>
    SharedPrefsSettingsRepository(SharedPreferencesAsync());
