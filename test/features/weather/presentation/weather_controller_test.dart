import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weatherwise/core/error/app_failure.dart';
import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/weather/data/weather_providers.dart';
import 'package:weatherwise/features/weather/domain/location.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';
import 'package:weatherwise/features/weather/domain/weather_repository.dart';
import 'package:weatherwise/features/weather/presentation/weather_controller.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/locations.dart';
import '../../../helpers/weather.dart';

// `testWidgets` is used for its fake clock (no widget is pumped): the
// 30-minute refresh timer is driven with `tester.pump(duration)`.

const _network = Failure<WeatherBundle>(NetworkFailure());
const _server = Failure<WeatherBundle>(ServerFailure());

/// A repository whose stored forecast arrives only when the test says so.
class _SlowCacheRepository implements WeatherRepository {
  final cacheRead = Completer<WeatherBundle?>();
  final List<Location> weatherRequests = [];

  @override
  Future<WeatherBundle?> getCachedWeather(Location location) =>
      cacheRead.future;

  @override
  Future<Result<WeatherBundle>> getWeather(Location location) async {
    weatherRequests.add(location);
    return _network;
  }

  @override
  Future<Result<List<Location>>> searchLocations(
    String query, {
    String language = 'en',
  }) async => const Success([]);
}

/// Counts how often the stored forecast is read.
class _CountingCacheRepository extends FakeWeatherRepository {
  new({super.weather, super.cached});

  int cacheReads = 0;

  @override
  Future<WeatherBundle?> getCachedWeather(Location location) {
    cacheReads++;
    return super.getCachedWeather(location);
  }
}

/// One line per state, so a whole sequence reads at a glance: `loading`,
/// `data(temperature)`, `error(failure)` and `error(failure) +
/// value(temperature)`.
String _describe(AsyncValue<WeatherBundle> state) {
  final kept = state.hasValue
      ? 'value(${state.value!.current.temperature})'
      : '';
  return switch (state) {
    AsyncError(:final error) when state.hasValue =>
      'error(${error.runtimeType}) + $kept',
    AsyncError(:final error) => 'error(${error.runtimeType})',
    AsyncData(:final value) => 'data(${value.current.temperature})',
    AsyncLoading() when state.hasValue => 'loading + $kept',
    AsyncLoading() => 'loading',
  };
}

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
    Map<Location, WeatherBundle> cached = const {},
  }) {
    repository = FakeWeatherRepository(weather: weather, cached: cached);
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

  group('stored forecast (stale-while-revalidate)', () {
    testWidgets('is shown at once, then replaced by the network answer', (
      tester,
    ) async {
      final pending = Completer<Result<WeatherBundle>>();
      final states = <AsyncValue<WeatherBundle>>[];
      final container = containerFor(
        [pending.future],
        states: states,
        cached: {istanbul: first},
      );
      await settle(tester);

      final stale = container.read(provider);
      expect(stale.value, first);
      expect(stale.hasError, isFalse);

      pending.complete(Success(second));
      await settle(tester);

      expect(container.read(provider), AsyncData<WeatherBundle>(second));
      container.dispose();
    });

    testWidgets('stays the value of the error when the network fails', (
      tester,
    ) async {
      final container = containerFor([_network], cached: {istanbul: first});
      await settle(tester);

      final state = container.read(provider);
      expect(state.hasError, isTrue);
      expect(state.error, isA<NetworkFailure>());
      expect(state.hasValue, isTrue);
      expect(state.value, first);
      expect(state.isLoading, isFalse);
      container.dispose();
    });

    testWidgets('without it a failure leaves nothing to show', (tester) async {
      final container = containerFor([_network]);
      await settle(tester);

      final state = container.read(provider);
      expect(state.hasError, isTrue);
      expect(state.hasValue, isFalse);
      container.dispose();
    });
  });

  group('stale-while-revalidate sequence', () {
    List<String> described(List<AsyncValue<WeatherBundle>> states) =>
        states.map(_describe).toList();

    testWidgets('loading, then the stored forecast, then the network answer', (
      tester,
    ) async {
      final states = <AsyncValue<WeatherBundle>>[];
      final container = containerFor(
        [Success(second)],
        states: states,
        cached: {istanbul: first},
      );
      await settle(tester);

      expect(described(states), ['loading', 'data(1.0)', 'data(2.0)']);
      container.dispose();
    });

    testWidgets('loading, then the stored forecast, then the failure with the '
        'forecast kept as value', (tester) async {
      final states = <AsyncValue<WeatherBundle>>[];
      final container = containerFor(
        [_network],
        states: states,
        cached: {istanbul: first},
      );
      await settle(tester);

      expect(described(states), [
        'loading',
        'data(1.0)',
        'error(NetworkFailure) + value(1.0)',
      ]);
      container.dispose();
    });

    testWidgets('with nothing stored it is loading, then the network answer', (
      tester,
    ) async {
      final states = <AsyncValue<WeatherBundle>>[];
      final container = containerFor([Success(first)], states: states);
      await settle(tester);

      expect(described(states), ['loading', 'data(1.0)']);
      container.dispose();
    });

    testWidgets('with nothing stored a failure is only an error', (
      tester,
    ) async {
      final states = <AsyncValue<WeatherBundle>>[];
      final container = containerFor([_network], states: states);
      await settle(tester);

      expect(described(states), ['loading', 'error(NetworkFailure)']);
      container.dispose();
    });

    testWidgets('a successful refresh() leaves the offline state', (
      tester,
    ) async {
      final states = <AsyncValue<WeatherBundle>>[];
      final container = containerFor(
        [_network, Success(second)],
        states: states,
        cached: {istanbul: first},
      );
      await settle(tester);
      expect(container.read(provider).hasError, isTrue);
      states.clear();

      final failure = await container.read(provider.notifier).refresh();

      expect(failure, isNull);
      final state = container.read(provider);
      expect(state, AsyncData<WeatherBundle>(second));
      expect(state.hasError, isFalse);
      expect(described(states), ['data(2.0)']);
      container.dispose();
    });

    testWidgets('a failed refresh() stays offline with the stored forecast', (
      tester,
    ) async {
      final container = containerFor(
        [_network, _server],
        cached: {istanbul: first},
      );
      await settle(tester);

      final failure = await container.read(provider.notifier).refresh();

      expect(failure, isA<ServerFailure>());
      final state = container.read(provider);
      expect(state.hasValue, isTrue);
      expect(state.value, first);
      expect(state.isLoading, isFalse);
      container.dispose();
    });

    testWidgets('while offline the automatic retry after 30 minutes updates '
        'the forecast', (tester) async {
      final states = <AsyncValue<WeatherBundle>>[];
      final container = containerFor(
        [_network, Success(second)],
        states: states,
        cached: {istanbul: first},
      );
      await settle(tester);
      expect(container.read(provider).hasError, isTrue);

      await tester.pump(weatherRefreshInterval - const Duration(seconds: 1));
      expect(repository.weatherRequests, hasLength(1));

      await tester.pump(const Duration(seconds: 1));
      await settle(tester);

      expect(repository.weatherRequests, hasLength(2));
      final state = container.read(provider);
      expect(state, AsyncData<WeatherBundle>(second));
      expect(state.hasError, isFalse);
      expect(described(states).last, 'data(2.0)');
      container.dispose();
    });

    testWidgets('while offline the automatic retry stays marked offline until '
        'it answers, without reading the stored forecast again', (
      tester,
    ) async {
      final pending = Completer<Result<WeatherBundle>>();
      final counting = _CountingCacheRepository(
        weather: [_network, pending.future],
        cached: {istanbul: first},
      );
      final container = ProviderContainer(
        overrides: [weatherRepositoryProvider.overrideWithValue(counting)],
      )..listen(provider, (_, _) {});
      await settle(tester);
      expect(counting.cacheReads, 1);

      await tester.pump(weatherRefreshInterval);

      final retrying = container.read(provider);
      // The forecast on screen is not overwritten by the stored one, so the
      // offline mark does not flicker away while the retry runs.
      expect(retrying.value, first);
      expect(retrying.hasError, isTrue);
      expect(counting.cacheReads, 1);

      pending.complete(_network);
      await settle(tester);

      final offline = container.read(provider);
      expect(offline.hasError, isTrue);
      expect(offline.value, first);
      expect(counting.cacheReads, 1);
      container.dispose();
    });

    testWidgets('disposing while the stored forecast is still being read '
        'leaves no error and no timer behind', (tester) async {
      final slow = _SlowCacheRepository();
      final container = ProviderContainer(
        overrides: [weatherRepositoryProvider.overrideWithValue(slow)],
      )..listen(provider, (_, _) {});
      await settle(tester);

      container.dispose();
      slow.cacheRead.complete(first);
      await settle(tester);
      // A leaked refresh timer would fail the test when it ends; this lets
      // it fire first if there is one.
      await tester.pump(weatherRefreshInterval * 2);

      expect(tester.takeException(), isNull);
      // Nobody is listening any more, so no request is sent either.
      expect(slow.weatherRequests, isEmpty);
    });
  });
}
