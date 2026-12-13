// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weather_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The weather of [location]. A failed load is an `AsyncError` whose error is
/// the [AppFailure] itself; when a stored forecast was shown meanwhile, it
/// stays the error's value (`hasValue`), i.e. "offline, old data".

@ProviderFor(Weather)
final weatherProvider = WeatherFamily._();

/// The weather of [location]. A failed load is an `AsyncError` whose error is
/// the [AppFailure] itself; when a stored forecast was shown meanwhile, it
/// stays the error's value (`hasValue`), i.e. "offline, old data".
final class WeatherProvider
    extends $AsyncNotifierProvider<Weather, WeatherBundle> {
  /// The weather of [location]. A failed load is an `AsyncError` whose error is
  /// the [AppFailure] itself; when a stored forecast was shown meanwhile, it
  /// stays the error's value (`hasValue`), i.e. "offline, old data".
  WeatherProvider._({
    required WeatherFamily super.from,
    required Location super.argument,
  }) : super(
         retry: _noRetry,
         name: r'weatherProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$weatherHash();

  @override
  String toString() {
    return r'weatherProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  Weather create() => Weather();

  @override
  bool operator ==(Object other) {
    return other is WeatherProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$weatherHash() => r'feb2506f553724484695bfb608f48e0851dd6018';

/// The weather of [location]. A failed load is an `AsyncError` whose error is
/// the [AppFailure] itself; when a stored forecast was shown meanwhile, it
/// stays the error's value (`hasValue`), i.e. "offline, old data".

final class WeatherFamily extends $Family
    with
        $ClassFamilyOverride<
          Weather,
          AsyncValue<WeatherBundle>,
          WeatherBundle,
          FutureOr<WeatherBundle>,
          Location
        > {
  WeatherFamily._()
    : super(
        retry: _noRetry,
        name: r'weatherProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The weather of [location]. A failed load is an `AsyncError` whose error is
  /// the [AppFailure] itself; when a stored forecast was shown meanwhile, it
  /// stays the error's value (`hasValue`), i.e. "offline, old data".

  WeatherProvider call(Location location) =>
      WeatherProvider._(argument: location, from: this);

  @override
  String toString() => r'weatherProvider';
}

/// The weather of [location]. A failed load is an `AsyncError` whose error is
/// the [AppFailure] itself; when a stored forecast was shown meanwhile, it
/// stays the error's value (`hasValue`), i.e. "offline, old data".

abstract class _$Weather extends $AsyncNotifier<WeatherBundle> {
  late final _$args = ref.$arg as Location;
  Location get location => _$args;

  FutureOr<WeatherBundle> build(Location location);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<WeatherBundle>, WeatherBundle>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<WeatherBundle>, WeatherBundle>,
              AsyncValue<WeatherBundle>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
