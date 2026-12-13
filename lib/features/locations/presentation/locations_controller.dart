import 'dart:developer';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/locations/data/locations_providers.dart';
import 'package:weatherwise/features/weather/domain/location.dart';

part 'locations_controller.g.dart';

/// The device's position; a refused permission and the like arrive as a
/// [Failure], never as a provider error.
@Riverpod(keepAlive: true)
Future<Result<Location>> currentLocation(Ref ref) =>
    ref.watch(locationServiceProvider).getCurrentLocation();

/// A failed load surfaces at once (the page offers "try again") instead of
/// being retried in the background while mutations wait on it.
Duration? _noRetry(int retryCount, Object error) => null;

/// The cities the user saved, in their own order.
@Riverpod(keepAlive: true, retry: _noRetry)
class SavedLocations extends _$SavedLocations {
  @override
  Future<List<Location>> build() =>
      ref.watch(savedLocationsRepositoryProvider).load();

  /// Appends [location]; does nothing for the current location or a city
  /// that is already saved. Completes with `false` when it could not be
  /// persisted.
  Future<bool> add(Location location) => _update(
    (locations) =>
        location.isCurrent || locations.any((saved) => saved.id == location.id)
        ? null
        : [...locations, location],
  );

  Future<bool> remove(Location location) => _update(
    (locations) => [
      for (final saved in locations)
        if (saved.id != location.id) saved,
    ],
  );

  /// Classic `ReorderableListView.onReorder` semantics: when a row moves
  /// down, [newIndex] still counts the row being moved.
  Future<bool> reorder(int oldIndex, int newIndex) => _update((locations) {
    final target = oldIndex < newIndex ? newIndex - 1 : newIndex;
    final reordered = [...locations];
    reordered.insert(target, reordered.removeAt(oldIndex));
    return reordered;
  });

  /// Applies [change] (`null` meaning "nothing to do") and persists the
  /// outcome. Once the list is loaded the state changes synchronously, which
  /// `Dismissible` relies on. A failed save keeps the new in-memory list and
  /// completes with `false`; so does a list that could not be loaded.
  Future<bool> _update(
    List<Location>? Function(List<Location> locations) change,
  ) async {
    try {
      if (!state.hasValue) await future;
      final updated = change(state.requireValue);
      if (updated == null) return true;
      state = AsyncData(updated);
      await ref.read(savedLocationsRepositoryProvider).save(updated);
      return true;
    } on Object catch (error, stackTrace) {
      log(
        'Saving locations failed',
        name: 'SavedLocations',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }
}

/// The current location (when available) followed by the saved cities.
@riverpod
List<Location> allLocations(Ref ref) {
  final current = ref.watch(currentLocationProvider).value;
  final saved = ref.watch(savedLocationsProvider).value ?? const <Location>[];
  return [if (current case Success(:final value)) value, ...saved];
}

/// The location whose weather is shown: the one picked with [select] while it
/// is still listed, otherwise the first one; `null` when there is none.
@Riverpod(keepAlive: true)
class SelectedLocation extends _$SelectedLocation {
  int? _selectedId;

  @override
  Location? build() {
    final locations = ref.watch(allLocationsProvider);
    for (final location in locations) {
      if (location.id == _selectedId) return location;
    }
    return locations.firstOrNull;
  }

  void select(Location location) {
    _selectedId = location.id;
    ref.invalidateSelf();
  }
}
