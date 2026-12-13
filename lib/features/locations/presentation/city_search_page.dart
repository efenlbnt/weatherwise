import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/locations/presentation/city_search_view.dart';
import 'package:weatherwise/features/locations/presentation/locations_controller.dart';
import 'package:weatherwise/features/weather/data/weather_providers.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

/// `/locations/search`: find a city and add it to the saved ones.
class CitySearchPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final saved = ref.watch(savedLocationsProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.citySearchTitle)),
      body: CitySearchView(
        onSearch: (query) => ref
            .read(weatherRepositoryProvider)
            .searchLocations(query, language: language),
        onAdd: (location) async {
          final messenger = ScaffoldMessenger.of(context);
          final saved = await ref
              .read(savedLocationsProvider.notifier)
              .add(location);
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  saved
                      ? l10n.citySearchAdded(location.name)
                      : l10n.errorGeneric,
                ),
              ),
            );
        },
        savedIds: {for (final location in saved) location.id},
      ),
    );
  }
}
