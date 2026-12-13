import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/core/error/app_failure.dart';
import 'package:weatherwise/core/widgets/message_view.dart';
import 'package:weatherwise/features/locations/presentation/locations_controller.dart';
import 'package:weatherwise/features/weather/domain/location.dart';
import 'package:weatherwise/features/weather/presentation/locations_pager.dart';
import 'package:weatherwise/features/weather/presentation/weather_controller.dart';
import 'package:weatherwise/features/weather/presentation/weather_view.dart';
import 'package:weatherwise/features/weather/presentation/widgets/weather_error_view.dart';
import 'package:weatherwise/features/weather/presentation/widgets/weather_skeleton.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

/// `/`: the weather of the selected location; a swipe moves to the next one.
class HomePage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locations = ref.watch(allLocationsProvider);
    final selected = ref.watch(selectedLocationProvider);
    final loading =
        ref.watch(currentLocationProvider).isLoading ||
        ref.watch(savedLocationsProvider).isLoading;

    final addCity = FilledButton.icon(
      onPressed: () => context.go('/locations/search'),
      icon: const Icon(Icons.add),
      label: Text(l10n.savedLocationsAdd),
    );

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (selected != null) _RefreshAction(location: selected),
          IconButton(
            onPressed: () => context.go('/locations'),
            tooltip: l10n.savedLocationsTitle,
            icon: const Icon(Icons.location_city),
          ),
        ],
      ),
      body: SafeArea(
        child: switch (selected) {
          // The position can take long (or forever, while a browser's
          // permission prompt goes unanswered); adding a city must not wait.
          null when loading => _FindingLocation(action: addCity),
          null => MessageView(
            icon: Icons.location_city,
            title: l10n.homeNoLocationTitle,
            body: l10n.homeNoLocationBody,
            action: addCity,
          ),
          _ => LocationsPager(
            locations: locations,
            selected: selected,
            onSelected: ref.read(selectedLocationProvider.notifier).select,
            pageBuilder: (context, location) =>
                _LocationWeather(location: location),
          ),
        },
      ),
    );
  }
}

/// Fetches the weather of [location] again; a failure is told in a snack bar.
Future<void> _refreshWeather(
  BuildContext context,
  WidgetRef ref,
  Location location,
) async {
  final failure = await ref.read(weatherProvider(location).notifier).refresh();
  if (failure == null || !context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        weatherFailureMessage(AppLocalizations.of(context), failure),
      ),
    ),
  );
}

/// App bar button that refreshes the weather of [location]: the way to do
/// it with a mouse, whose wheel does not pull to refresh.
class _RefreshAction extends ConsumerStatefulWidget {
  const new({required this.location});

  final Location location;

  @override
  ConsumerState<_RefreshAction> createState() => _RefreshActionState();
}

class _RefreshActionState extends ConsumerState<_RefreshAction> {
  bool _refreshing = false;

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    await _refreshWeather(context, ref, widget.location);
    if (mounted) setState(() => _refreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: _refreshing ? null : _refresh,
      tooltip: AppLocalizations.of(context).homeRefresh,
      icon: _refreshing
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.refresh),
    );
  }
}

/// Spinner with a way out, shown while there is no location to show yet.
class _FindingLocation extends StatelessWidget {
  const new({required this.action});

  final Widget action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ExcludeSemantics(child: CircularProgressIndicator()),
            const SizedBox(height: 24),
            Text(
              l10n.currentLocationLoading,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.homeLocatingBody,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            action,
          ],
        ),
      ),
    );
  }
}

/// One page: the weather of [location], or its loading or error state.
class _LocationWeather extends ConsumerWidget {
  const new({required this.location});

  final Location location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final weather = ref.watch(weatherProvider(location));

    // Weather on screen stays there, even when a later refresh failed.
    if (weather.value case final bundle?) {
      return RefreshIndicator(
        onRefresh: () => _refreshWeather(context, ref, location),
        child: _PageScroll(
          child: WeatherView(
            bundle: bundle,
            locationName: location.isCurrent
                ? l10n.currentLocation
                : location.name,
            isOffline: weather.error is NetworkFailure,
          ),
        ),
      );
    }
    if (weather.isLoading) {
      return _PageScroll(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: WeatherView.maxColumnWidth,
            ),
            child: const WeatherSkeleton(),
          ),
        ),
      );
    }
    final error = weather.error;
    return WeatherErrorView(
      failure: error is AppFailure ? error : const UnknownFailure(),
      onRetry: () => ref.invalidate(weatherProvider(location)),
    );
  }
}

/// Vertical scroll of a page; always draggable, so pull-to-refresh also works
/// when everything fits on the screen.
class _PageScroll extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: child,
    );
  }
}
