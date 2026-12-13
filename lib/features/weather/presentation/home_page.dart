import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/locations/presentation/locations_controller.dart';
import 'package:weatherwise/features/locations/presentation/locations_message.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

/// Temporary placeholder; the real home screen arrives in step 04.
class HomePage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final location = ref.watch(selectedLocationProvider);
    final loading =
        ref.watch(currentLocationProvider).isLoading ||
        ref.watch(savedLocationsProvider).isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            onPressed: () => context.go('/locations'),
            tooltip: l10n.savedLocationsTitle,
            icon: const Icon(Icons.location_city),
          ),
        ],
      ),
      body: switch (location) {
        null when loading => const Center(child: CircularProgressIndicator()),
        null => LocationsMessage(
          icon: Icons.location_city,
          title: l10n.homeNoLocationTitle,
          body: l10n.homeNoLocationBody,
          action: FilledButton.icon(
            onPressed: () => context.go('/locations/search'),
            icon: const Icon(Icons.add),
            label: Text(l10n.savedLocationsAdd),
          ),
        ),
        _ => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Icon(
                  Icons.wb_sunny_outlined,
                  size: 96,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                location.isCurrent ? l10n.currentLocation : location.name,
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      },
    );
  }
}
