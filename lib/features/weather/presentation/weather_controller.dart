import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:weatherwise/core/error/app_failure.dart';
import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/locations/presentation/locations_controller.dart';
import 'package:weatherwise/features/weather/data/weather_providers.dart';
import 'package:weatherwise/features/weather/domain/location.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';

part 'weather_controller.g.dart';

/// How long after a load (successful or not) the forecast is fetched again
/// on its own.
const weatherRefreshInterval = Duration(minutes: 30);

/// A failed load surfaces at once; the page offers "try again".
Duration? _noRetry(int retryCount, Object error) => null;

/// The weather of [location]. A failed load is an `AsyncError` whose error is
/// the [AppFailure] itself; when a stored forecast was shown meanwhile, it
/// stays the error's value (`hasValue`), i.e. "offline, old data".
@Riverpod(retry: _noRetry)
class Weather extends _$Weather {
  Timer? _refreshTimer;

  /// Bumped by every load; a response only counts while it is the latest.
  int _generation = 0;

  @override
  Future<WeatherBundle> build(Location location) async {
    ref.onDispose(() => _refreshTimer?.cancel());
    _generation++;
    final repository = ref.watch(weatherRepositoryProvider);
    // Stale-while-revalidate: what was stored shows at once, the network
    // answer replaces it. Not when a forecast is already on screen (an
    // automatic retry): it is newer, and overwriting it would also hide an
    // "offline" mark until the answer arrives.
    if (!state.hasValue) {
      final cached = await repository.getCachedWeather(location);
      if (cached != null && ref.mounted) state = AsyncData(cached);
    }
    // Disposed while reading: nobody awaits the result, so skip the request.
    if (!ref.mounted) {
      Error.throwWithStackTrace(const UnknownFailure(), StackTrace.current);
    }
    final result = await repository.getWeather(location);
    // Also after a failure, so a passing outage heals without user action.
    if (ref.mounted) _scheduleRefresh();
    switch (result) {
      case Success(:final value):
        return value;
      case Failure(:final failure):
        Error.throwWithStackTrace(failure, StackTrace.current);
    }
  }

  /// Fetches again and completes with `null`, or with the failure. A failure
  /// leaves the weather already on screen untouched; it only becomes the
  /// state when there is nothing to keep.
  Future<AppFailure?> refresh() async {
    if (!state.hasValue) state = const AsyncLoading();
    final generation = ++_generation;
    final result = await ref
        .read(weatherRepositoryProvider)
        .getWeather(location);
    // A newer load (the automatic one) started meanwhile; its answer wins.
    final isLatest = ref.mounted && generation == _generation;
    switch (result) {
      case Success(:final value):
        if (isLatest) {
          state = AsyncData(value);
          _scheduleRefresh();
        }
        return null;
      case Failure(:final failure):
        if (isLatest && !state.hasValue) {
          state = AsyncError(failure, StackTrace.current);
        }
        return failure;
    }
  }

  void _scheduleRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer(weatherRefreshInterval, ref.invalidateSelf);
  }
}

/// The forecast of the selected location, `null` while there is none to show.
///
/// The app bar and the backdrop follow the location on screen through this
/// one provider, so they never depend on a watch that comes and goes with
/// the selection.
@riverpod
WeatherBundle? selectedBundle(Ref ref) {
  final selected = ref.watch(selectedLocationProvider);
  return selected == null ? null : ref.watch(weatherProvider(selected)).value;
}
