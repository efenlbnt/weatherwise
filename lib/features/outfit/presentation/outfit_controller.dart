import 'dart:async';
import 'dart:developer';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:weatherwise/features/outfit/data/outfit_providers.dart';
import 'package:weatherwise/features/outfit/domain/thermal_sensitivity.dart';

part 'outfit_controller.g.dart';

/// How the user perceives temperature: neutral until the stored choice has
/// been read, and when it cannot be read.
@Riverpod(keepAlive: true)
class ThermalSensitivityNotifier extends _$ThermalSensitivityNotifier {
  /// Whether [set] was called; a choice made while loading wins.
  bool _chosen = false;

  @override
  ThermalSensitivity build() {
    unawaited(_load());
    return ThermalSensitivity.neutral;
  }

  Future<void> _load() async {
    try {
      final stored = await ref.read(sensitivityRepositoryProvider).load();
      if (ref.mounted && !_chosen) state = stored;
    } on Object catch (error, stackTrace) {
      log(
        'Loading the thermal sensitivity failed',
        name: 'ThermalSensitivity',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Applies [sensitivity] at once, then stores it. A failed save keeps the
  /// choice for this session.
  Future<void> set(ThermalSensitivity sensitivity) async {
    _chosen = true;
    state = sensitivity;
    try {
      await ref.read(sensitivityRepositoryProvider).save(sensitivity);
    } on Object catch (error, stackTrace) {
      log(
        'Saving the thermal sensitivity failed',
        name: 'ThermalSensitivity',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
