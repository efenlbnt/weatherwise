import 'package:weatherwise/features/weather/domain/location.dart';

abstract interface class SavedLocationsRepository {
  /// The saved locations in their stored order; empty when nothing is stored
  /// or the stored data is corrupt. Throws when the storage cannot be read.
  Future<List<Location>> load();

  /// Replaces the stored list with [locations], keeping their order.
  Future<void> save(List<Location> locations);
}
