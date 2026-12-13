import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/core/error/app_failure.dart';
import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/locations/presentation/locations_controller.dart';
import 'package:weatherwise/features/locations/presentation/locations_message.dart';
import 'package:weatherwise/features/locations/presentation/saved_locations_view.dart';
import 'package:weatherwise/features/weather/domain/location.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

/// `/locations`: the current location and the saved cities.
class SavedLocationsPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final savedLocations = ref.read(savedLocationsProvider.notifier);

    void select(Location location) {
      ref.read(selectedLocationProvider.notifier).select(location);
      context.go('/');
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.savedLocationsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/locations/search'),
        icon: const Icon(Icons.add),
        label: Text(l10n.savedLocationsAdd),
      ),
      body: Column(
        children: [
          _CurrentLocationTile(onSelect: select),
          const Divider(height: 1),
          Expanded(
            child: switch (ref.watch(savedLocationsProvider)) {
              AsyncValue(:final value?) => SavedLocationsView(
                locations: value,
                onReorder: savedLocations.reorder,
                onRemove: savedLocations.remove,
                onSelect: select,
              ),
              AsyncValue(hasError: true, isLoading: false) => LocationsMessage(
                icon: Icons.error_outline,
                title: l10n.savedLocationsErrorTitle,
                body: l10n.errorGeneric,
                action: FilledButton.tonalIcon(
                  onPressed: () => ref.invalidate(savedLocationsProvider),
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.retry),
                ),
              ),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
        ],
      ),
    );
  }
}

/// Row above the saved cities: the current location, or why it is missing.
class _CurrentLocationTile extends ConsumerWidget {
  const new({required this.onSelect});

  static const _maxContentWidth = 640.0;

  final ValueChanged<Location> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    Widget unavailable(String message) => ListTile(
      leading: const Icon(Icons.location_off_outlined),
      title: Text(message),
      trailing: TextButton(
        onPressed: () => ref.invalidate(currentLocationProvider),
        child: Text(l10n.retry),
      ),
    );

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxContentWidth),
        child: switch (ref.watch(currentLocationProvider)) {
          AsyncValue(isLoading: true) => ListTile(
            leading: const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            title: Text(l10n.currentLocationLoading),
          ),
          AsyncValue(value: Success(value: final location)) => ListTile(
            leading: const Icon(Icons.my_location),
            title: Text(l10n.currentLocation),
            onTap: () => onSelect(location),
          ),
          AsyncValue(value: Failure(:final failure)) => unavailable(
            switch (failure) {
              LocationPermissionDeniedFailure() ||
              LocationPermissionDeniedForeverFailure() =>
                l10n.currentLocationPermissionDenied,
              LocationServiceDisabledFailure() =>
                l10n.currentLocationServiceDisabled,
              _ => l10n.currentLocationUnavailable,
            },
          ),
          _ => unavailable(l10n.currentLocationUnavailable),
        },
      ),
    );
  }
}
