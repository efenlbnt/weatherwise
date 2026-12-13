import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weatherwise/features/outfit/data/shared_prefs_sensitivity_repository.dart';
import 'package:weatherwise/features/outfit/domain/sensitivity_repository.dart';

part 'outfit_providers.g.dart';

@Riverpod(keepAlive: true)
SensitivityRepository sensitivityRepository(Ref ref) =>
    SharedPrefsSensitivityRepository(SharedPreferencesAsync());
