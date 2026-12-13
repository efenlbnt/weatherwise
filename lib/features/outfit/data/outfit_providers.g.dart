// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'outfit_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(sensitivityRepository)
final sensitivityRepositoryProvider = SensitivityRepositoryProvider._();

final class SensitivityRepositoryProvider
    extends
        $FunctionalProvider<
          SensitivityRepository,
          SensitivityRepository,
          SensitivityRepository
        >
    with $Provider<SensitivityRepository> {
  SensitivityRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sensitivityRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sensitivityRepositoryHash();

  @$internal
  @override
  $ProviderElement<SensitivityRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SensitivityRepository create(Ref ref) {
    return sensitivityRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SensitivityRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SensitivityRepository>(value),
    );
  }
}

String _$sensitivityRepositoryHash() =>
    r'09e96b73c08d83c7752809fa3d1716f21854004b';
