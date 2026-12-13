// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'outfit_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// How the user perceives temperature: neutral until the stored choice has
/// been read, and when it cannot be read.

@ProviderFor(ThermalSensitivityNotifier)
final thermalSensitivityProvider = ThermalSensitivityNotifierProvider._();

/// How the user perceives temperature: neutral until the stored choice has
/// been read, and when it cannot be read.
final class ThermalSensitivityNotifierProvider
    extends $NotifierProvider<ThermalSensitivityNotifier, ThermalSensitivity> {
  /// How the user perceives temperature: neutral until the stored choice has
  /// been read, and when it cannot be read.
  ThermalSensitivityNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'thermalSensitivityProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$thermalSensitivityNotifierHash();

  @$internal
  @override
  ThermalSensitivityNotifier create() => ThermalSensitivityNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThermalSensitivity value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThermalSensitivity>(value),
    );
  }
}

String _$thermalSensitivityNotifierHash() =>
    r'528241d2c6233cf621e491ddc876fcbc16d2f868';

/// How the user perceives temperature: neutral until the stored choice has
/// been read, and when it cannot be read.

abstract class _$ThermalSensitivityNotifier
    extends $Notifier<ThermalSensitivity> {
  ThermalSensitivity build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ThermalSensitivity, ThermalSensitivity>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ThermalSensitivity, ThermalSensitivity>,
              ThermalSensitivity,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
