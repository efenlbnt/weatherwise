// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weather_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(dio)
final dioProvider = DioProvider._();

final class DioProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  DioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dioHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return dio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$dioHash() => r'465d459cafb14e9abd7140593cf6f7faa6c1eb93';

@ProviderFor(weatherApi)
final weatherApiProvider = WeatherApiProvider._();

final class WeatherApiProvider
    extends $FunctionalProvider<WeatherApi, WeatherApi, WeatherApi>
    with $Provider<WeatherApi> {
  WeatherApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'weatherApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$weatherApiHash();

  @$internal
  @override
  $ProviderElement<WeatherApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WeatherApi create(Ref ref) {
    return weatherApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WeatherApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WeatherApi>(value),
    );
  }
}

String _$weatherApiHash() => r'59b3a96e82dd35c3f085721f7e30fdaf4f51d064';

@ProviderFor(weatherCache)
final weatherCacheProvider = WeatherCacheProvider._();

final class WeatherCacheProvider
    extends $FunctionalProvider<WeatherCache, WeatherCache, WeatherCache>
    with $Provider<WeatherCache> {
  WeatherCacheProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'weatherCacheProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$weatherCacheHash();

  @$internal
  @override
  $ProviderElement<WeatherCache> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WeatherCache create(Ref ref) {
    return weatherCache(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WeatherCache value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WeatherCache>(value),
    );
  }
}

String _$weatherCacheHash() => r'b2eb615ba5bfec268e61289630de96ac2230560e';

@ProviderFor(weatherRepository)
final weatherRepositoryProvider = WeatherRepositoryProvider._();

final class WeatherRepositoryProvider
    extends
        $FunctionalProvider<
          WeatherRepository,
          WeatherRepository,
          WeatherRepository
        >
    with $Provider<WeatherRepository> {
  WeatherRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'weatherRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$weatherRepositoryHash();

  @$internal
  @override
  $ProviderElement<WeatherRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  WeatherRepository create(Ref ref) {
    return weatherRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WeatherRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WeatherRepository>(value),
    );
  }
}

String _$weatherRepositoryHash() => r'2b3be8d013e8f810ccec4bc128c147017bec6f04';
