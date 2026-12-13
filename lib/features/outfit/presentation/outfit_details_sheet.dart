import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/outfit/domain/outfit_engine.dart';
import 'package:weatherwise/features/outfit/domain/outfit_input_mapper.dart';
import 'package:weatherwise/features/outfit/domain/outfit_item.dart';
import 'package:weatherwise/features/outfit/domain/thermal_sensitivity.dart';
import 'package:weatherwise/features/outfit/presentation/outfit_controller.dart';
import 'package:weatherwise/features/outfit/presentation/outfit_item_badge.dart';
import 'package:weatherwise/features/outfit/presentation/outfit_labels.dart';
import 'package:weatherwise/features/settings/presentation/units_scope.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

/// Opens [OutfitDetailsSheet] for [bundle] as a modal bottom sheet.
void showOutfitDetailsSheet(BuildContext context, WeatherBundle bundle) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    // Wide screens get a sheet, not a full-width band.
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (context) => OutfitDetailsSheet(bundle: bundle),
  );
}

/// The outfit for the weather of [bundle] piece by piece, every reason for
/// it, and the choice of how the user perceives temperature.
class OutfitDetailsSheet extends ConsumerWidget {
  const new({required this.bundle, super.key});

  final WeatherBundle bundle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    final sensitivity = ref.watch(thermalSensitivityProvider);
    final input = outfitInputFrom(bundle, sensitivity);
    final outfit = recommendOutfit(input);
    final precipitationTime = peakPrecipitationTime(bundle);
    final units = UnitsScope.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            header: true,
            child: Text(l10n.outfitTitle, style: theme.textTheme.titleLarge),
          ),
          _Category(label: l10n.outfitCategoryTop, items: [outfit.top]),
          _Category(label: l10n.outfitCategoryBottom, items: [outfit.bottom]),
          if (outfit.outerwear case final outerwear?)
            _Category(label: l10n.outfitCategoryOuterwear, items: [outerwear]),
          _Category(
            label: l10n.outfitCategoryFootwear,
            items: [outfit.footwear],
          ),
          if (outfit.accessories.isNotEmpty)
            _Category(
              label: l10n.outfitCategoryAccessories,
              items: outfit.accessories,
            ),
          _SectionTitle(l10n.outfitReasonsTitle),
          for (final reason in outfit.reasons)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      Icons.check_circle_outline,
                      size: 20,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      outfitReasonLabel(
                        l10n,
                        reason,
                        input: input,
                        precipitationTime: precipitationTime,
                        temperatureUnit: units.temperature,
                        windSpeedUnit: units.windSpeed,
                      ),
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
            ),
          _SectionTitle(l10n.outfitSensitivityTitle),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<ThermalSensitivity>(
              showSelectedIcon: false,
              segments: [
                for (final value in ThermalSensitivity.values)
                  ButtonSegment(
                    value: value,
                    label: Text(thermalSensitivityLabel(l10n, value)),
                  ),
              ],
              selected: {sensitivity},
              onSelectionChanged: (selection) => ref
                  .read(thermalSensitivityProvider.notifier)
                  .set(selection.single),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

/// A layer of the outfit: its name over the pieces that make it up.
class _Category extends StatelessWidget {
  const new({required this.label, required this.items});

  final String label;
  final List<OutfitItem> items;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _SectionTitle(label),
        const SizedBox(height: 8),
        // Accessories share a line where there is room for two.
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            for (final item in items)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutfitItemBadge(item: item),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      outfitItemLabel(l10n, item),
                      style: textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
