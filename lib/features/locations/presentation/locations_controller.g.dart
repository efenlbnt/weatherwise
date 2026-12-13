// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'locations_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The device's position; a refused permission and the like arrive as a
/// [Failure], never as a provider error.

@ProviderFor(currentLocation)
final currentLocationProvider = CurrentLocationProvider._();

/// The device's position; a refused permission and the like arrive as a
/// [Failure], never as a provider error.

final class CurrentLocationProvider
    extends
        $FunctionalProvider<
          AsyncValue<Result<Location>>,
          Result<Location>,
          FutureOr<Result<Location>>
        >
    with $FutureModifier<Result<Location>>, $FutureProvider<Result<Location>> {
  /// The device's position; a refused permission and the like arrive as a
  /// [Failure], never as a provider error.
  CurrentLocationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentLocationProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentLocationHash();

  @$internal
  @override
  $FutureProviderElement<Result<Location>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Result<Location>> create(Ref ref) {
    return currentLocation(ref);
  }
}

String _$currentLocationHash() => r'f6e63508618e87a3e05be5aab7c86f87135115db';

/// The cities the user saved, in their own order.

@ProviderFor(SavedLocations)
final savedLocationsProvider = SavedLocationsProvider._();

/// The cities the user saved, in their own order.
final class SavedLocationsProvider
    extends $AsyncNotifierProvider<SavedLocations, List<Location>> {
  /// The cities the user saved, in their own order.
  SavedLocationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'savedLocationsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$savedLocationsHash();

  @$internal
  @override
  SavedLocations create() => SavedLocations();
}

String _$savedLocationsHash() => r'aa90a27cba6caa80748f46cd2cb4cd5a5deadfab';

/// The cities the user saved, in their own order.

abstract class _$SavedLocations extends $AsyncNotifier<List<Location>> {
  FutureOr<List<Location>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Location>>, List<Location>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Location>>, List<Location>>,
              AsyncValue<List<Location>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The current location (when available) followed by the saved cities.

@ProviderFor(allLocations)
final allLocationsProvider = AllLocationsProvider._();

/// The current location (when available) followed by the saved cities.

final class AllLocationsProvider
    extends $FunctionalProvider<List<Location>, List<Location>, List<Location>>
    with $Provider<List<Location>> {
  /// The current location (when available) followed by the saved cities.
  AllLocationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'allLocationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$allLocationsHash();

  @$internal
  @override
  $ProviderElement<List<Location>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Location> create(Ref ref) {
    return allLocations(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Location> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Location>>(value),
    );
  }
}

String _$allLocationsHash() => r'd6d6c51e84f23d853f0ff2daf2e5c058c1e0785d';

/// The location whose weather is shown: the one picked with [select] while it
/// is still listed, otherwise the first one; `null` when there is none.

@ProviderFor(SelectedLocation)
final selectedLocationProvider = SelectedLocationProvider._();

/// The location whose weather is shown: the one picked with [select] while it
/// is still listed, otherwise the first one; `null` when there is none.
final class SelectedLocationProvider
    extends $NotifierProvider<SelectedLocation, Location?> {
  /// The location whose weather is shown: the one picked with [select] while it
  /// is still listed, otherwise the first one; `null` when there is none.
  SelectedLocationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedLocationProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedLocationHash();

  @$internal
  @override
  SelectedLocation create() => SelectedLocation();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Location? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Location?>(value),
    );
  }
}

String _$selectedLocationHash() => r'79151ed9c356441250e2689c16bbe4cff389d401';

/// The location whose weather is shown: the one picked with [select] while it
/// is still listed, otherwise the first one; `null` when there is none.

abstract class _$SelectedLocation extends $Notifier<Location?> {
  Location? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Location?, Location?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Location?, Location?>,
              Location?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
