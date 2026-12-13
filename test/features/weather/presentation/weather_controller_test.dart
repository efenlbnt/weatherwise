import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weatherwise/core/error/app_failure.dart';
import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/weather/data/weather_providers.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';
import 'package:weatherwise/features/weather/presentation/weather_controller.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/locations.dart';
import '../../../helpers/weather.dart';

// `testWidgets` is used for its fake clock (no widget is pumped): the
// 30-minute refresh timer is driven with `tester.pump(duration)`.

const _network = Failure<WeatherBundle>(NetworkFailure());
const _server = Failure<WeatherBundle>(ServerFailure());

void main() {
  final first = weatherBundleAt(1);
  final second = weatherBundleAt(2);
  final provider = weatherProvider(istanbul);

  late FakeWeatherRepository repository;

  /// A container over a repository that answers with [weather], in order.
  /// The listener keeps the auto-dispose provider alive; every state it
  /// goes through is recorded in [states].
  ProviderContainer containerFor(
    List<FutureOr<Result<WeatherBundle>>> weather, {
    List<AsyncValue<WeatherBundle>>? states,
  }) {
    repository = FakeWeatherRepository(weather: weather);
    final container = ProviderContainer(
      overrides: [weatherRepositoryProvider.overrideWithValue(repository)],
    )..listen(provider, (_, next) => states?.add(next), fireImmediately: true);
    // Disposed inside the test body: cancels the refresh timer before the
    // test binding checks for pending timers.
    return container;
  }

  /// Lets the fake repository answer and the provider settle.
  Future<void> settle(WidgetTester tester) => tester.pump();

  group('first load', () {
    testWidgets('is loading, then holds the bundle of the location', (
      tester,
    ) async {
      final container = containerFor([Success(first)]);

      expect(container.read(provider).isLoading, isTrue);
      expect(container.read(provider).hasValue, isFalse);

      await settle(tester);

      expect(container.read(provider), AsyncData<WeatherBundle>(first));
      expect(repository.weatherRequests, [istanbul]);
      container.dispose();
    });

    testWidgets('each location has its own weather', (tester) async {
      final ankaraBundle = weatherBundleAt(9, location: ankara);
      repository = FakeWeatherRepository(
        onGetWeather: (location) =>
            Success(location == ankara ? ankaraBundle : first),
      );
      final container =
          ProviderContainer(
              overrides: [
                weatherRepositoryProvider.overrideWithValue(repository),
              ],
            )
            ..listen(provider, (_, _) {})
            ..listen(weatherProvider(ankara), (_, _) {});
      await settle(tester);

      expect(container.read(provider).value, first);
      expect(container.read(weatherProvider(ankara)).value, ankaraBundle);
      expect(repository.weatherRequests, unorderedEquals([istanbul, ankara]));
      container.dispose();
    });

    testWidgets('a failure becomes an AsyncError holding the AppFailure', (
      tester,
    ) async {
      final container = containerFor([_network]);
      await settle(tester);

      final state = container.read(provider);
      expect(state.hasError, isTrue);
      expect(state.error, isA<NetworkFailure>());
      expect(state.hasValue, isFalse);
      expect(state.isLoading, isFalse);
      container.dispose();
    });

    testWidgets('a failure is not retried on its own before the refresh '
        'interval', (tester) async {
      final container = containerFor([_network]);
      await settle(tester);

      await tester.pump(weatherRefreshInterval - const Duration(seconds: 1));

      expect(repository.weatherRequests, hasLength(1));
      expect(container.read(provider).error, isA<NetworkFailure>());
      container.dispose();
    });
  });

  group('automatic refresh', () {
    test('happens every 30 minutes', () {
      expect(weatherRefreshInterval, const Duration(minutes: 30));
    });

    testWidgets('does not fetch before the interval has passed', (
      tester,
    ) async {
      final container = containerFor([Success(first)]);
      await settle(tester);

      await tester.pump(weatherRefreshInterval - const Duration(seconds: 1));

      expect(repository.weatherRequests, hasLength(1));
      expect(container.read(provider).value, first);
      container.dispose();
    });

    testWidgets('fetches again after a successful load, keeping the previous '
        'weather meanwhile', (tester) async {
      final pending = Completer<Result<WeatherBundle>>();
      final container = containerFor([Success(first), pending.future]);
      await settle(tester);

      await tester.pump(weatherRefreshInterval);

      expect(repository.weatherRequests, [istanbul, istanbul]);
      final refreshing = container.read(provider);
      expect(refreshing.isLoading, isTrue);
      expect(refreshing.hasValue, isTrue);
      expect(refreshing.value, first);

      pending.complete(Success(second));
      await settle(tester);

      expect(container.read(provider), AsyncData<WeatherBundle>(second));
      container.dispose();
    });

    testWidgets('keeps refreshing, interval after interval', (tester) async {
      final container = containerFor([
        Success(first),
        Success(second),
        Success(first),
      ]);
      await settle(tester);

      await tester.pump(weatherRefreshInterval);
      await settle(tester);
      expect(container.read(provider).value, second);

      await tester.pump(weatherRefreshInterval);
      await settle(tester);
      expect(container.read(provider).value, first);
      expect(repository.weatherRequests, hasLength(3));
      container.dispose();
    });

    testWidgets('a failed refresh keeps the previous weather', (tester) async {
      final container = containerFor([Success(first), _server]);
      await settle(tester);

      await tester.pump(weatherRefreshInterval);
      await settle(tester);

      final state = container.read(provider);
      expect(repository.weatherRequests, hasLength(2));
      expect(state.hasValue, isTrue);
      expect(state.value, first);
      expect(state.isLoading, isFalse);
      container.dispose();
    });

    testWidgets('recovers on the refresh after a failed one', (tester) async {
      final container = containerFor([
        Success(first),
        _server,
        Success(second),
      ]);
      await settle(tester);
      await tester.pump(weatherRefreshInterval);
      await settle(tester);

      await tester.pump(weatherRefreshInterval);
      await settle(tester);

      expect(container.read(provider), AsyncData<WeatherBundle>(second));
      container.dispose();
    });

    testWidgets('also follows a failed first load, so an outage heals', (
      tester,
    ) async {
      final container = containerFor([_network, Success(first)]);
      await settle(tester);
      expect(container.read(provider).hasError, isTrue);

      await tester.pump(weatherRefreshInterval);
      await settle(tester);

      expect(repository.weatherRequests, hasLength(2));
      expect(container.read(provider), AsyncData<WeatherBundle>(first));
      container.dispose();
    });

    testWidgets('stops when the provider is disposed', (tester) async {
      final container = containerFor([Success(first)]);
      await settle(tester);

      container.dispose();
      await tester.pump(weatherRefreshInterval * 2);

      expect(repository.weatherRequests, hasLength(1));
    });
  });

  group('refresh', () {
    testWidgets('completes with null and shows the new weather', (
      tester,
    ) async {
      final states = <AsyncValue<WeatherBundle>>[];
      final container = containerFor([
        Success(first),
        Success(second),
      ], states: states);
      await settle(tester);
      states.clear();

      final failure = await container.read(provider.notifier).refresh();

      expect(failure, isNull);
      expect(repository.weatherRequests, [istanbul, istanbul]);
      expect(container.read(provider), AsyncData<WeatherBundle>(second));
      // The weather on screen is never replaced by a loading state.
      expect(states.every((state) => state.hasValue), isTrue);
      container.dispose();
    });

    testWidgets('completes with the failure and keeps the weather on screen', (
      tester,
    ) async {
      final states = <AsyncValue<WeatherBundle>>[];
      final container = containerFor([Success(first), _server], states: states);
      await settle(tester);
      states.clear();

      final failure = await container.read(provider.notifier).refresh();

      expect(failure, isA<ServerFailure>());
      expect(container.read(provider), AsyncData<WeatherBundle>(first));
      expect(states.every((state) => state.hasValue), isTrue);
      container.dispose();
    });

    testWidgets('with nothing to keep, goes through loading to the new '
        'weather', (tester) async {
      final pending = Completer<Result<WeatherBundle>>();
      final container = containerFor([_network, pending.future]);
      await settle(tester);
      expect(container.read(provider).hasError, isTrue);

      final refresh = container.read(provider.notifier).refresh();

      final loading = container.read(provider);
      expect(loading.isLoading, isTrue);
      expect(loading.hasValue, isFalse);

      pending.complete(Success(first));

      expect(await refresh, isNull);
      expect(container.read(provider), AsyncData<WeatherBundle>(first));
      container.dispose();
    });

    testWidgets('with nothing to keep, goes through loading to the new '
        'failure', (tester) async {
      final pending = Completer<Result<WeatherBundle>>();
      final container = containerFor([_network, pending.future]);
      await settle(tester);

      final refresh = container.read(provider.notifier).refresh();
      expect(container.read(provider).isLoading, isTrue);

      pending.complete(_server);

      expect(await refresh, isA<ServerFailure>());
      final state = container.read(provider);
      expect(state.isLoading, isFalse);
      expect(state.hasValue, isFalse);
      expect(state.error, isA<ServerFailure>());
      container.dispose();
    });
  });
}
