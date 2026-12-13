import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/outfit/domain/outfit_engine.dart';
import 'package:weatherwise/features/outfit/domain/outfit_input_mapper.dart';
import 'package:weatherwise/features/outfit/presentation/outfit_controller.dart';
import 'package:weatherwise/features/outfit/presentation/outfit_details_sheet.dart';
import 'package:weatherwise/features/outfit/presentation/outfit_item_badge.dart';
import 'package:weatherwise/features/outfit/presentation/outfit_labels.dart';
import 'package:weatherwise/features/settings/presentation/units_scope.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

/// What to wear in the weather of [bundle]: the pieces as pictures and the
/// most important reason. A tap opens the details.
class OutfitCard extends ConsumerWidget {
  const new({required this.bundle, super.key});

  final WeatherBundle bundle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    final input = outfitInputFrom(
      bundle,
      ref.watch(thermalSensitivityProvider),
    );
    final outfit = recommendOutfit(input);
    final units = UnitsScope.of(context);
    final items = [
      outfit.top,
      outfit.bottom,
      ?outfit.outerwear,
      outfit.footwear,
      ...outfit.accessories,
    ];
    final reason = outfitReasonLabel(
      l10n,
      outfit.reasons.first,
      input: input,
      precipitationTime: peakPrecipitationTime(bundle),
      temperatureUnit: units.temperature,
      windSpeedUnit: units.windSpeed,
    );
    final names = [for (final item in items) outfitItemLabel(l10n, item)];

    void showDetails() => showOutfitDetailsSheet(context, bundle);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        container: true,
        button: true,
        label: '${l10n.outfitTitle} ${names.join(', ')}. $reason',
        onTap: showDetails,
        onTapHint: l10n.outfitShowDetails,
        excludeSemantics: true,
        child: InkWell(
          onTap: showDetails,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.outfitTitle,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      size: 20,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final item in items) OutfitItemBadge(item: item),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  reason,
                  style: theme.textTheme.bodyLarge,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
