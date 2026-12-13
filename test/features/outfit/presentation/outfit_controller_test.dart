import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weatherwise/features/outfit/data/outfit_providers.dart';
import 'package:weatherwise/features/outfit/domain/sensitivity_repository.dart';
import 'package:weatherwise/features/outfit/domain/thermal_sensitivity.dart';
import 'package:weatherwise/features/outfit/presentation/outfit_controller.dart';

import '../../../helpers/fakes.dart';

/// A repository whose [load] stays pending until the test answers it.
class _SlowSensitivityRepository extends FakeSensitivityRepository {
  final loading = Completer<ThermalSensitivity>();

  @override
  Future<ThermalSensitivity> load() => loading.future;
}

void main() {
  /// A container over [repository] in which the stored sensitivity is
  /// already being loaded.
  ProviderContainer containerOver(SensitivityRepository repository) =>
      ProviderContainer.test(
        overrides: [
          sensitivityRepositoryProvider.overrideWithValue(repository),
        ],
      )..listen(thermalSensitivityProvider, (_, _) {});

  group('thermalSensitivityProvider', () {
    test('is neutral at first, then the stored sensitivity', () async {
      final container = containerOver(
        FakeSensitivityRepository(ThermalSensitivity.feelsCold),
      );

      expect(
        container.read(thermalSensitivityProvider),
        ThermalSensitivity.neutral,
      );

      await pumpEventQueue();

      expect(
        container.read(thermalSensitivityProvider),
        ThermalSensitivity.feelsCold,
      );
    });

    test('tells its listeners when the stored sensitivity arrives', () async {
      final container = containerOver(
        FakeSensitivityRepository(ThermalSensitivity.feelsWarm),
      );
      final states = <ThermalSensitivity>[];
      container.listen(
        thermalSensitivityProvider,
        (_, next) => states.add(next),
        fireImmediately: true,
      );

      await pumpEventQueue();

      expect(states, [
        ThermalSensitivity.neutral,
        ThermalSensitivity.feelsWarm,
      ]);
    });

    test('stays neutral when nothing is stored', () async {
      final container = containerOver(FakeSensitivityRepository());

      await pumpEventQueue();

      expect(
        container.read(thermalSensitivityProvider),
        ThermalSensitivity.neutral,
      );
    });

    test('stays neutral when the stored sensitivity cannot be read', () async {
      final repository = FakeSensitivityRepository(ThermalSensitivity.feelsCold)
        ..loadError = Exception('storage unavailable');
      final container = containerOver(repository);

      await pumpEventQueue();

      expect(
        container.read(thermalSensitivityProvider),
        ThermalSensitivity.neutral,
      );
    });
  });

  group('set', () {
    test('changes the state at once and stores the choice', () async {
      final repository = FakeSensitivityRepository();
      final container = containerOver(repository);
      await pumpEventQueue();

      final saving = container
          .read(thermalSensitivityProvider.notifier)
          .set(ThermalSensitivity.feelsWarm);

      expect(
        container.read(thermalSensitivityProvider),
        ThermalSensitivity.feelsWarm,
      );

      await saving;

      expect(repository.saves, [ThermalSensitivity.feelsWarm]);
      expect(repository.stored, ThermalSensitivity.feelsWarm);
    });

    test('the stored choice is there after a restart', () async {
      final repository = FakeSensitivityRepository();
      final first = containerOver(repository);
      await first
          .read(thermalSensitivityProvider.notifier)
          .set(ThermalSensitivity.feelsCold);

      final second = containerOver(repository);
      await pumpEventQueue();

      expect(
        second.read(thermalSensitivityProvider),
        ThermalSensitivity.feelsCold,
      );
    });

    test('keeps the choice when it cannot be stored', () async {
      final repository = FakeSensitivityRepository()
        ..saveError = Exception('disk full');
      final container = containerOver(repository);
      await pumpEventQueue();

      await container
          .read(thermalSensitivityProvider.notifier)
          .set(ThermalSensitivity.feelsCold);

      expect(
        container.read(thermalSensitivityProvider),
        ThermalSensitivity.feelsCold,
      );
      expect(repository.saves, [ThermalSensitivity.feelsCold]);
      expect(repository.stored, ThermalSensitivity.neutral);
    });

    test('a choice made while loading is not overwritten by the stored '
        'one', () async {
      final repository = _SlowSensitivityRepository();
      final container = containerOver(repository);

      await container
          .read(thermalSensitivityProvider.notifier)
          .set(ThermalSensitivity.feelsWarm);
      repository.loading.complete(ThermalSensitivity.feelsCold);
      await pumpEventQueue();

      expect(
        container.read(thermalSensitivityProvider),
        ThermalSensitivity.feelsWarm,
      );
    });

    test('a load that ends after the container is gone is ignored', () async {
      final repository = _SlowSensitivityRepository();
      containerOver(repository).dispose();

      repository.loading.complete(ThermalSensitivity.feelsCold);

      await expectLater(pumpEventQueue(), completes);
    });
  });
}
