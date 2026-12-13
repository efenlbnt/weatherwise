import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weatherwise/features/settings/data/settings_providers.dart';
import 'package:weatherwise/features/settings/domain/app_settings.dart';
import 'package:weatherwise/features/settings/domain/settings_repository.dart';
import 'package:weatherwise/features/settings/presentation/settings_controller.dart';

import '../../../helpers/fakes.dart';

/// A repository whose [load] stays pending until the test answers it.
class _SlowSettingsRepository extends FakeSettingsRepository {
  final loading = Completer<AppSettings>();

  @override
  Future<AppSettings> load() => loading.future;
}

void main() {
  const stored = AppSettings(
    temperatureUnit: TemperatureUnit.fahrenheit,
    windSpeedUnit: WindSpeedUnit.mph,
    themeMode: AppThemeMode.dark,
    languageCode: 'tr',
  );

  /// A container over [repository] in which the stored settings are already
  /// being loaded.
  ProviderContainer containerOver(SettingsRepository repository) =>
      ProviderContainer.test(
        overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
      )..listen(settingsProvider, (_, _) {});

  group('settingsProvider', () {
    test('is the defaults at first, then the stored settings', () async {
      final container = containerOver(FakeSettingsRepository(stored));

      expect(container.read(settingsProvider), const AppSettings());

      await pumpEventQueue();

      expect(container.read(settingsProvider), stored);
    });

    test('tells its listeners when the stored settings arrive', () async {
      final container = containerOver(FakeSettingsRepository(stored));
      final states = <AppSettings>[];
      container.listen(
        settingsProvider,
        (_, next) => states.add(next),
        fireImmediately: true,
      );

      await pumpEventQueue();

      expect(states, [const AppSettings(), stored]);
    });

    test('stays the defaults when nothing is stored', () async {
      final container = containerOver(FakeSettingsRepository());

      await pumpEventQueue();

      expect(container.read(settingsProvider), const AppSettings());
    });

    test('stays the defaults when the stored ones cannot be read', () async {
      final repository = FakeSettingsRepository(stored)
        ..loadError = Exception('storage unavailable');
      final container = containerOver(repository);

      await pumpEventQueue();

      expect(container.read(settingsProvider), const AppSettings());
    });

    test('a load that ends after the container is gone is ignored', () async {
      final repository = _SlowSettingsRepository();
      containerOver(repository).dispose();

      repository.loading.complete(stored);

      await expectLater(pumpEventQueue(), completes);
    });
  });

  group('setters', () {
    late FakeSettingsRepository repository;
    late ProviderContainer container;
    late Settings notifier;

    setUp(() async {
      repository = FakeSettingsRepository();
      container = containerOver(repository);
      notifier = container.read(settingsProvider.notifier);
      await pumpEventQueue();
    });

    test(
      'setTemperatureUnit changes the state at once and stores it',
      () async {
        final saving = notifier.setTemperatureUnit(TemperatureUnit.fahrenheit);

        expect(
          container.read(settingsProvider),
          const AppSettings(temperatureUnit: TemperatureUnit.fahrenheit),
        );

        await saving;

        expect(repository.saves, [
          const AppSettings(temperatureUnit: TemperatureUnit.fahrenheit),
        ]);
      },
    );

    test('setWindSpeedUnit changes the state at once and stores it', () async {
      final saving = notifier.setWindSpeedUnit(WindSpeedUnit.mph);

      expect(
        container.read(settingsProvider),
        const AppSettings(windSpeedUnit: WindSpeedUnit.mph),
      );

      await saving;

      expect(repository.saves, [
        const AppSettings(windSpeedUnit: WindSpeedUnit.mph),
      ]);
    });

    test('setThemeMode changes the state at once and stores it', () async {
      final saving = notifier.setThemeMode(AppThemeMode.light);

      expect(
        container.read(settingsProvider),
        const AppSettings(themeMode: AppThemeMode.light),
      );

      await saving;

      expect(repository.saves, [
        const AppSettings(themeMode: AppThemeMode.light),
      ]);
    });

    test('setLanguageCode changes the state at once and stores it', () async {
      final saving = notifier.setLanguageCode('en');

      expect(container.read(settingsProvider).languageCode, 'en');

      await saving;

      expect(repository.saves, [const AppSettings(languageCode: 'en')]);
    });

    test('setLanguageCode(null) goes back to the device language', () async {
      await notifier.setLanguageCode('tr');
      await notifier.setLanguageCode(null);

      expect(container.read(settingsProvider).languageCode, isNull);
      expect(repository.stored.languageCode, isNull);
    });

    test(
      'every save carries the whole settings, not just the change',
      () async {
        await notifier.setTemperatureUnit(TemperatureUnit.fahrenheit);
        await notifier.setWindSpeedUnit(WindSpeedUnit.mph);
        await notifier.setThemeMode(AppThemeMode.dark);
        await notifier.setLanguageCode('tr');

        expect(repository.saves, [
          const AppSettings(temperatureUnit: TemperatureUnit.fahrenheit),
          const AppSettings(
            temperatureUnit: TemperatureUnit.fahrenheit,
            windSpeedUnit: WindSpeedUnit.mph,
          ),
          const AppSettings(
            temperatureUnit: TemperatureUnit.fahrenheit,
            windSpeedUnit: WindSpeedUnit.mph,
            themeMode: AppThemeMode.dark,
          ),
          stored,
        ]);
        expect(container.read(settingsProvider), stored);
      },
    );

    test('the stored choices are there after a restart', () async {
      await notifier.setThemeMode(AppThemeMode.dark);
      await notifier.setLanguageCode('tr');

      final second = containerOver(repository);
      await pumpEventQueue();

      expect(
        second.read(settingsProvider),
        const AppSettings(themeMode: AppThemeMode.dark, languageCode: 'tr'),
      );
    });
  });

  group('a failing repository', () {
    test('keeps the choice when it cannot be stored', () async {
      final repository = FakeSettingsRepository()
        ..saveError = Exception('disk full');
      final container = containerOver(repository);
      await pumpEventQueue();

      await expectLater(
        container
            .read(settingsProvider.notifier)
            .setTemperatureUnit(TemperatureUnit.fahrenheit),
        completes,
      );

      expect(
        container.read(settingsProvider).temperatureUnit,
        TemperatureUnit.fahrenheit,
      );
      expect(repository.saves, hasLength(1));
      expect(repository.stored, const AppSettings());
    });

    test('later choices build on a choice that could not be stored', () async {
      final repository = FakeSettingsRepository()
        ..saveError = Exception('disk full');
      final container = containerOver(repository);
      final notifier = container.read(settingsProvider.notifier);
      await pumpEventQueue();

      await notifier.setTemperatureUnit(TemperatureUnit.fahrenheit);
      await notifier.setThemeMode(AppThemeMode.dark);

      expect(
        container.read(settingsProvider),
        const AppSettings(
          temperatureUnit: TemperatureUnit.fahrenheit,
          themeMode: AppThemeMode.dark,
        ),
      );
    });
  });

  group('a choice made while the settings are loading', () {
    const storedBeforeMph = AppSettings(
      temperatureUnit: TemperatureUnit.fahrenheit,
      themeMode: AppThemeMode.dark,
      languageCode: 'tr',
    );

    test('is not overwritten by the stored settings', () async {
      final repository = _SlowSettingsRepository();
      final container = containerOver(repository);

      final saving = container
          .read(settingsProvider.notifier)
          .setThemeMode(AppThemeMode.light);
      repository.loading.complete(stored);
      await saving;
      await pumpEventQueue();

      expect(container.read(settingsProvider).themeMode, AppThemeMode.light);
    });

    test('is applied on top of the stored settings and saved so', () async {
      final repository = _SlowSettingsRepository();
      final container = containerOver(repository);

      final saving = container
          .read(settingsProvider.notifier)
          .setWindSpeedUnit(WindSpeedUnit.mph);
      repository.loading.complete(storedBeforeMph);
      await saving;
      await pumpEventQueue();

      expect(container.read(settingsProvider), stored);
      expect(repository.saves, [stored]);
    });

    test(
      'is applied on the defaults when the stored ones cannot be read',
      () async {
        final repository = _SlowSettingsRepository();
        final container = containerOver(repository);

        final saving = container
            .read(settingsProvider.notifier)
            .setThemeMode(AppThemeMode.light);
        repository.loading.completeError(Exception('storage unavailable'));
        await saving;

        expect(
          container.read(settingsProvider),
          const AppSettings(themeMode: AppThemeMode.light),
        );
        expect(repository.saves, [
          const AppSettings(themeMode: AppThemeMode.light),
        ]);
      },
    );
  });
}
