import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weatherwise/features/locations/data/geolocator_location_service.dart';
import 'package:weatherwise/features/locations/data/shared_prefs_saved_locations_repository.dart';
import 'package:weatherwise/features/locations/domain/location_service.dart';
import 'package:weatherwise/features/locations/domain/saved_locations_repository.dart';

part 'locations_providers.g.dart';

@Riverpod(keepAlive: true)
LocationService locationService(Ref ref) => GeolocatorLocationService();

@Riverpod(keepAlive: true)
SavedLocationsRepository savedLocationsRepository(Ref ref) =>
    SharedPrefsSavedLocationsRepository(SharedPreferencesAsync());
