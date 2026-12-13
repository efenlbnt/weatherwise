import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/locations/presentation/location_subtitle.dart';
import 'package:weatherwise/features/locations/presentation/locations_message.dart';
import 'package:weatherwise/features/weather/domain/location.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

/// Body of the saved cities screen: drag to reorder, swipe to remove.
class SavedLocationsView extends StatelessWidget {
  const new({
    required this.locations,
    required this.onReorder,
    required this.onRemove,
    required this.onSelect,
    super.key,
  });

  static const _maxContentWidth = 640.0;

  final List<Location> locations;

  /// Classic `ReorderableListView.onReorder` semantics: when a row moves
  /// down, `newIndex` still counts the row being moved, so the receiver does
  /// `if (oldIndex < newIndex) newIndex -= 1;` before inserting.
  final void Function(int oldIndex, int newIndex) onReorder;

  /// Called after a row is swiped away; the location must be removed from
  /// [locations] in response.
  final ValueChanged<Location> onRemove;

  final ValueChanged<Location> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (locations.isEmpty) {
      return LocationsMessage(
        icon: Icons.location_city,
        title: l10n.savedLocationsEmptyTitle,
        body: l10n.savedLocationsEmptyBody,
      );
    }

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxContentWidth),
        child: ReorderableListView.builder(
          itemCount: locations.length,
          // `onReorderItem` reports the index after the dragged row is
          // removed; convert back to the documented `onReorder` contract.
          onReorderItem: (oldIndex, newIndex) => onReorder(
            oldIndex,
            oldIndex < newIndex ? newIndex + 1 : newIndex,
          ),
          itemBuilder: (context, index) {
            final location = locations[index];
            return _SavedLocationTile(
              key: ValueKey(location.id),
              location: location,
              onRemove: onRemove,
              onSelect: onSelect,
            );
          },
        ),
      ),
    );
  }
}

class _SavedLocationTile extends StatelessWidget {
  const new({
    required this.location,
    required this.onRemove,
    required this.onSelect,
    super.key,
  });

  final Location location;
  final ValueChanged<Location> onRemove;
  final ValueChanged<Location> onSelect;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final removeLabel = AppLocalizations.of(context)
        .savedLocationsRemove(location.name);
    final subtitle = locationSubtitle(location);

    return Semantics(
      // Swiping is not available to screen readers.
      customSemanticsActions: {
        CustomSemanticsAction(label: removeLabel): () => onRemove(location),
      },
      child: Dismissible(
        key: ValueKey(location.id),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => onRemove(location),
        background: ColoredBox(
          color: colorScheme.errorContainer,
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Icon(
                Icons.delete_outline,
                color: colorScheme.onErrorContainer,
                semanticLabel: removeLabel,
              ),
            ),
          ),
        ),
        // Opaque, so the delete background only shows where the row has
        // been swiped away.
        child: Material(
          color: colorScheme.surface,
          child: ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: Text(location.name),
            subtitle: subtitle == null ? null : Text(subtitle),
            onTap: () => onSelect(location),
          ),
        ),
      ),
    );
  }
}
