import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/core/error/app_failure.dart';
import 'package:weatherwise/core/theme/app_theme.dart';
import 'package:weatherwise/core/theme/weather_palette.dart';
import 'package:weatherwise/core/widgets/message_view.dart';
import 'package:weatherwise/features/locations/presentation/locations_controller.dart';
import 'package:weatherwise/features/weather/domain/location.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';
import 'package:weatherwise/features/weather/presentation/background/weather_background.dart';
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

    final base = Theme.of(context);

    return _Backdrop(
      appBar: AppBar(
        actions: [
          if (selected != null) _RefreshAction(location: selected),
          IconButton(
            onPressed: () => context.go('/locations'),
            tooltip: l10n.savedLocationsTitle,
            icon: const Icon(Icons.location_city),
          ),
          IconButton(
            onPressed: () => context.go('/settings'),
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      child: SafeArea(
        child: switch (selected) {
          // The position can take long (or forever, while a browser's
          // permission prompt goes unanswered); adding a city must not
          // wait.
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
            pageBuilder: (context, location) => _LocationWeather(
              location: location,
              themeBrightness: base.brightness,
            ),
          ),
        },
      ),
    );
  }
}

/// The scaffold of [HomePage]: the app bar and the backdrop follow the
/// location on screen; without its weather they stay the plain theme.
///
/// It watches the weather itself rather than taking it from [HomePage], so
/// the backdrop is fed by the same provider as the page on screen.
class _Backdrop extends ConsumerWidget {
  const new({required this.appBar, required this.child});

  final PreferredSizeWidget appBar;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final base = Theme.of(context);
    final bundle = ref.watch(selectedBundleProvider);
    final palette = bundle == null ? null : _paletteOf(bundle, base.brightness);

    return Theme(
      data: palette == null ? base : AppTheme.onWeather(palette),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: appBar,
        body: WeatherBackground(
          condition: bundle?.current.condition,
          isDay: bundle?.current.isDay ?? true,
          themeBrightness: base.brightness,
          child: child,
        ),
      ),
    );
  }
}

WeatherPalette _paletteOf(WeatherBundle bundle, Brightness themeBrightness) =>
    WeatherPalette.of(
      bundle.current.condition,
      isDay: bundle.current.isDay,
      themeBrightness: themeBrightness,
    );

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
  const new({required this.location, required this.themeBrightness});

  final Location location;

  /// Brightness of the app theme, which the page's own theme replaces.
  final Brightness themeBrightness;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final weather = ref.watch(weatherProvider(location));

    // Weather on screen stays there, even when a later refresh failed.
    if (weather.value case final bundle?) {
      // Each page reads over its own backdrop, also while it slides in.
      return Theme(
        data: AppTheme.onWeather(_paletteOf(bundle, themeBrightness)),
        child: RefreshIndicator(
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
