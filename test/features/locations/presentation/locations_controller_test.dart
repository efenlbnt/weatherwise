import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weatherwise/core/error/app_failure.dart';
import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/locations/data/locations_providers.dart';
import 'package:weatherwise/features/locations/presentation/locations_controller.dart';
import 'package:weatherwise/features/weather/domain/location.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/locations.dart';

const _denied = Failure<Location>(LocationPermissionDeniedFailure());

void main() {
  late FakeLocationService service;
  late FakeSavedLocationsRepository repository;

  /// A container over the fakes, with the current location and the saved
  /// list already loaded.
  Future<ProviderContainer> loadedContainer({
    Result<Location> current = const Success(devicePosition),
    List<Location> saved = const [],
  }) async {
    service = FakeLocationService(current);
    repository = FakeSavedLocationsRepository(saved);
    // The listeners keep the auto-dispose providers alive for the whole test.
    final container =
        ProviderContainer.test(
            overrides: [
              locationServiceProvider.overrideWithValue(service),
              savedLocationsRepositoryProvider.overrideWithValue(repository),
            ],
          )
          ..listen(allLocationsProvider, (_, _) {})
          ..listen(selectedLocationProvider, (_, _) {});
    await (
      container.read(currentLocationProvider.future),
      container.read(savedLocationsProvider.future),
    ).wait;
    return container;
  }

  List<Location>? savedIn(ProviderContainer container) =>
      container.read(savedLocationsProvider).value;

  group('currentLocationProvider', () {
    test('exposes the position reported by the location service', () async {
      final container = await loadedContainer();

      expect(
        container.read(currentLocationProvider).value,
        isA<Success<Location>>().having(
          (s) => s.value,
          'value',
          devicePosition,
        ),
      );
      expect(service.calls, 1);
    });

    test('exposes a failure as data, not as a provider error', () async {
      final container = await loadedContainer(current: _denied);

      final state = container.read(currentLocationProvider);
      expect(state.hasError, isFalse);
      expect(
        state.value,
        isA<Failure<Location>>().having(
          (f) => f.failure,
          'failure',
          isA<LocationPermissionDeniedFailure>(),
        ),
      );
    });
  });

  group('when the location permission is denied', () {
    test('only the saved locations are listed and the first one is '
        'selected', () async {
      final container = await loadedContainer(
        current: _denied,
        saved: [istanbul, ankara],
      );

      expect(container.read(allLocationsProvider), [istanbul, ankara]);
      expect(container.read(selectedLocationProvider), istanbul);
    });

    test('nothing is listed or selected without saved locations', () async {
      final container = await loadedContainer(current: _denied);

      expect(container.read(allLocationsProvider), isEmpty);
      expect(container.read(selectedLocationProvider), isNull);
    });

    test('a city added afterwards becomes the selected location', () async {
      final container = await loadedContainer(current: _denied);

      await container.read(savedLocationsProvider.notifier).add(istanbul);

      expect(container.read(allLocationsProvider), [istanbul]);
      expect(container.read(selectedLocationProvider), istanbul);
    });

    for (final failure in const <AppFailure>[
      LocationPermissionDeniedForeverFailure(),
      LocationServiceDisabledFailure(),
      UnknownFailure(),
    ]) {
      test('${failure.runtimeType} is handled the same way', () async {
        final container = await loadedContainer(
          current: Failure(failure),
          saved: [ankara],
        );

        expect(container.read(allLocationsProvider), [ankara]);
        expect(container.read(selectedLocationProvider), ankara);
      });
    }
  });

  group('with an empty saved list', () {
    test('savedLocationsProvider loads an empty list', () async {
      final container = await loadedContainer();

      expect(savedIn(container), isEmpty);
      expect(repository.saves, isEmpty);
    });

    test('the current location is the only and selected location', () async {
      final container = await loadedContainer();

      expect(container.read(allLocationsProvider), [devicePosition]);
      expect(container.read(selectedLocationProvider), devicePosition);
    });
  });

  test('allLocationsProvider puts the current location before the saved '
      'ones', () async {
    final container = await loadedContainer(saved: [istanbul, ankara]);

    expect(container.read(allLocationsProvider), [
      devicePosition,
      istanbul,
      ankara,
    ]);
  });

  test('savedLocationsProvider loads the stored list in order', () async {
    final container = await loadedContainer(saved: [izmir, istanbul, ankara]);

    expect(savedIn(container), [izmir, istanbul, ankara]);
  });

  group('add', () {
    test('appends the location and saves the new list', () async {
      final container = await loadedContainer(saved: [istanbul]);

      await container.read(savedLocationsProvider.notifier).add(ankara);

      expect(savedIn(container), [istanbul, ankara]);
      expect(repository.saves, [
        [istanbul, ankara],
      ]);
      expect(container.read(allLocationsProvider), [
        devicePosition,
        istanbul,
        ankara,
      ]);
    });

    test('updates the state synchronously, before the save '
        'finishes', () async {
      final container = await loadedContainer(saved: [istanbul]);

      final done = container.read(savedLocationsProvider.notifier).add(ankara);

      expect(savedIn(container), [istanbul, ankara]);
      await done;
    });

    test('does nothing when the location is already saved', () async {
      final container = await loadedContainer(saved: [istanbul, ankara]);
      final notifier = container.read(savedLocationsProvider.notifier);

      await notifier.add(istanbul);
      // Same id, different details: still the same city.
      await notifier.add(ankara.copyWith(name: 'Angora'));

      expect(savedIn(container), [istanbul, ankara]);
      expect(repository.saves, isEmpty);
    });

    test('adding twice in a row saves the location once', () async {
      final container = await loadedContainer();
      final notifier = container.read(savedLocationsProvider.notifier);

      await Future.wait([notifier.add(istanbul), notifier.add(istanbul)]);

      expect(savedIn(container), [istanbul]);
      expect(repository.saves, [
        [istanbul],
      ]);
    });

    test('does nothing for the current location', () async {
      final container = await loadedContainer(saved: [istanbul]);

      await container.read(savedLocationsProvider.notifier).add(devicePosition);

      expect(savedIn(container), [istanbul]);
      expect(repository.saves, isEmpty);
    });
  });

  group('remove', () {
    test('drops the location and saves the new list', () async {
      final container = await loadedContainer(saved: [istanbul, ankara, izmir]);

      await container.read(savedLocationsProvider.notifier).remove(ankara);

      expect(savedIn(container), [istanbul, izmir]);
      expect(repository.saves, [
        [istanbul, izmir],
      ]);
      expect(container.read(allLocationsProvider), [
        devicePosition,
        istanbul,
        izmir,
      ]);
    });

    test('updates the state synchronously, before the save '
        'finishes', () async {
      final container = await loadedContainer(saved: [istanbul, ankara]);

      final done = container
          .read(savedLocationsProvider.notifier)
          .remove(istanbul);

      expect(savedIn(container), [ankara]);
      await done;
    });

    test('removing the last location leaves an empty list', () async {
      final container = await loadedContainer(saved: [istanbul]);

      await container.read(savedLocationsProvider.notifier).remove(istanbul);

      expect(savedIn(container), isEmpty);
      expect(repository.stored, isEmpty);
    });

    test('leaves the list alone when the location is not saved', () async {
      final container = await loadedContainer(saved: [istanbul]);

      await container.read(savedLocationsProvider.notifier).remove(ankara);

      expect(savedIn(container), [istanbul]);
    });
  });

  group('reorder (classic onReorder indices)', () {
    const cases = <((int, int), List<Location>)>[
      // Forward: newIndex still counts the row being moved.
      ((0, 2), [ankara, istanbul, izmir]),
      ((0, 3), [ankara, izmir, istanbul]),
      ((1, 3), [istanbul, izmir, ankara]),
      // Backward.
      ((2, 0), [izmir, istanbul, ankara]),
      ((2, 1), [istanbul, izmir, ankara]),
      ((1, 0), [ankara, istanbul, izmir]),
    ];

    for (final ((oldIndex, newIndex), expected) in cases) {
      test('($oldIndex, $newIndex) gives '
          '${[for (final l in expected) l.name]}', () async {
        final container = await loadedContainer(
          saved: [istanbul, ankara, izmir],
        );

        await container
            .read(savedLocationsProvider.notifier)
            .reorder(oldIndex, newIndex);

        expect(savedIn(container), expected);
        expect(repository.saves, [expected]);
      });
    }

    test('updates the state synchronously, before the save '
        'finishes', () async {
      final container = await loadedContainer(saved: [istanbul, ankara]);

      final done = container
          .read(savedLocationsProvider.notifier)
          .reorder(0, 2);

      expect(savedIn(container), [ankara, istanbul]);
      await done;
    });

    test('allLocationsProvider follows the new order', () async {
      final container = await loadedContainer(saved: [istanbul, ankara, izmir]);

      await container.read(savedLocationsProvider.notifier).reorder(2, 0);

      expect(container.read(allLocationsProvider), [
        devicePosition,
        izmir,
        istanbul,
        ankara,
      ]);
    });
  });

  group('when loading fails', () {
    test('add reports failure and never overwrites the stored list', () async {
      final repository = FakeSavedLocationsRepository([istanbul])
        ..loadError = Exception('storage unavailable');
      final container = ProviderContainer.test(
        overrides: [
          locationServiceProvider.overrideWithValue(
            FakeLocationService(
              const Failure(LocationPermissionDeniedFailure()),
            ),
          ),
          savedLocationsRepositoryProvider.overrideWithValue(repository),
        ],
      );

      final saved = await container
          .read(savedLocationsProvider.notifier)
          .add(ankara);

      expect(saved, isFalse);
      expect(repository.saves, isEmpty);
      expect(repository.stored, [istanbul]);
    });
  });

  group('when saving fails', () {
    test('add keeps the new list and does not throw', () async {
      final container = await loadedContainer(saved: [istanbul]);
      repository.saveError = Exception('disk full');

      await expectLater(
        container.read(savedLocationsProvider.notifier).add(ankara),
        completes,
      );

      final state = container.read(savedLocationsProvider);
      expect(state.hasError, isFalse);
      expect(state.value, [istanbul, ankara]);
      expect(repository.saves, hasLength(1));
    });

    test('remove keeps the new list and does not throw', () async {
      final container = await loadedContainer(saved: [istanbul, ankara]);
      repository.saveError = Exception('disk full');

      await expectLater(
        container.read(savedLocationsProvider.notifier).remove(istanbul),
        completes,
      );

      expect(savedIn(container), [ankara]);
    });

    test('reorder keeps the new list and does not throw', () async {
      final container = await loadedContainer(saved: [istanbul, ankara]);
      repository.saveError = Exception('disk full');

      await expectLater(
        container.read(savedLocationsProvider.notifier).reorder(1, 0),
        completes,
      );

      expect(savedIn(container), [ankara, istanbul]);
    });

    test('a later change is still applied and saved', () async {
      final container = await loadedContainer(saved: [istanbul]);
      final notifier = container.read(savedLocationsProvider.notifier);
      repository.saveError = Exception('disk full');
      await notifier.add(ankara);

      repository.saveError = null;
      await notifier.add(izmir);

      expect(savedIn(container), [istanbul, ankara, izmir]);
      expect(repository.stored, [istanbul, ankara, izmir]);
    });
  });

  group('selectedLocationProvider', () {
    test('defaults to the current location when it is available', () async {
      final container = await loadedContainer(saved: [istanbul, ankara]);

      expect(container.read(selectedLocationProvider), devicePosition);
    });

    test('select picks a saved location', () async {
      final container = await loadedContainer(saved: [istanbul, ankara]);

      container.read(selectedLocationProvider.notifier).select(ankara);

      expect(container.read(selectedLocationProvider), ankara);
    });

    test('select can go back to the current location', () async {
      final container = await loadedContainer(saved: [istanbul]);
      container.read(selectedLocationProvider.notifier)
        ..select(istanbul)
        ..select(devicePosition);

      expect(container.read(selectedLocationProvider), devicePosition);
    });

    test('keeps the selection when the list is reordered or grows', () async {
      final container = await loadedContainer(
        current: _denied,
        saved: [istanbul, ankara],
      );
      container.read(selectedLocationProvider.notifier).select(ankara);
      final saved = container.read(savedLocationsProvider.notifier);

      await saved.reorder(1, 0);
      await saved.add(izmir);

      expect(container.read(allLocationsProvider), [ankara, istanbul, izmir]);
      expect(container.read(selectedLocationProvider), ankara);
    });

    test('falls back to the first location when the selected one is '
        'removed', () async {
      final container = await loadedContainer(
        current: _denied,
        saved: [istanbul, ankara, izmir],
      );
      container.read(selectedLocationProvider.notifier).select(izmir);

      await container.read(savedLocationsProvider.notifier).remove(izmir);

      expect(container.read(selectedLocationProvider), istanbul);
    });

    test('falls back to the current location when the selected city is '
        'removed and the position is known', () async {
      final container = await loadedContainer(saved: [istanbul, ankara]);
      container.read(selectedLocationProvider.notifier).select(ankara);

      await container.read(savedLocationsProvider.notifier).remove(ankara);

      expect(container.read(selectedLocationProvider), devicePosition);
    });

    test('becomes null when the only location is removed', () async {
      final container = await loadedContainer(
        current: _denied,
        saved: [istanbul],
      );

      await container.read(savedLocationsProvider.notifier).remove(istanbul);

      expect(container.read(selectedLocationProvider), isNull);
    });

    test('falls back to the first location when the selected one is not '
        'listed', () async {
      final container = await loadedContainer(
        current: _denied,
        saved: [istanbul],
      );

      container.read(selectedLocationProvider.notifier).select(ankara);

      expect(container.read(selectedLocationProvider), istanbul);
    });

    test('notifies listeners when the selection changes', () async {
      final container = await loadedContainer(
        current: _denied,
        saved: [istanbul, ankara],
      );
      final seen = <Location?>[];
      container.listen(selectedLocationProvider, (_, next) => seen.add(next));

      container.read(selectedLocationProvider.notifier).select(ankara);
      await container.pump();
      await container.read(savedLocationsProvider.notifier).remove(ankara);
      await container.pump();

      expect(seen, [ankara, istanbul]);
    });
  });

  group('before the saved list has loaded', () {
    test('allLocationsProvider is empty and nothing is selected', () {
      final container = ProviderContainer.test(
        overrides: [
          locationServiceProvider.overrideWithValue(
            FakeLocationService(const Success(devicePosition)),
          ),
          savedLocationsRepositoryProvider.overrideWithValue(
            FakeSavedLocationsRepository([istanbul]),
          ),
        ],
      );

      expect(container.read(allLocationsProvider), isEmpty);
      expect(container.read(selectedLocationProvider), isNull);
    });

    test('an add is applied on top of the loaded list', () async {
      final repository = FakeSavedLocationsRepository([istanbul]);
      final container = ProviderContainer.test(
        overrides: [
          savedLocationsRepositoryProvider.overrideWithValue(repository),
        ],
      );

      await container.read(savedLocationsProvider.notifier).add(ankara);

      expect(container.read(savedLocationsProvider).value, [istanbul, ankara]);
      expect(repository.saves, [
        [istanbul, ankara],
      ]);
    });
  });
}
