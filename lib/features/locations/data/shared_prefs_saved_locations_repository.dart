import 'dart:convert';
import 'dart:developer';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:weatherwise/features/locations/domain/saved_locations_repository.dart';
import 'package:weatherwise/features/weather/domain/location.dart';

class SharedPrefsSavedLocationsRepository implements SavedLocationsRepository {
  new(this._prefs);

  final SharedPreferencesAsync _prefs;

  static const _key = 'saved_locations';

  @override
  Future<List<Location>> load() async {
    // A failed read is rethrown on purpose: answering `[]` would let the
    // next save overwrite a list that is still intact on disk.
    final raw = await _prefs.getString(_key);
    if (raw == null) return [];
    try {
      return [
        for (final item in jsonDecode(raw) as List<dynamic>)
          Location.fromJson(item as Map<String, dynamic>),
      ];
    } on Object catch (error, stackTrace) {
      log(
        'Stored saved locations are corrupt',
        name: 'SharedPrefsSavedLocationsRepository',
        error: error,
        stackTrace: stackTrace,
      );
      return [];
    }
  }

  @override
  Future<void> save(List<Location> locations) => _prefs.setString(
    _key,
    jsonEncode([for (final location in locations) location.toJson()]),
  );
}
