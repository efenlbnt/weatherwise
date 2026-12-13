import 'package:weatherwise/features/outfit/domain/outfit_input.dart';
import 'package:weatherwise/features/outfit/domain/outfit_item.dart';
import 'package:weatherwise/features/outfit/domain/outfit_reason.dart';
import 'package:weatherwise/features/outfit/domain/thermal_sensitivity.dart';
import 'package:weatherwise/features/settings/domain/app_settings.dart';
import 'package:weatherwise/features/weather/presentation/widgets/weather_formatters.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

// Single place where outfit values become text and emoji.

/// The only place that picks the picture of an item. Emoji that have been
/// around for years, so that every platform draws them.
String outfitItemEmoji(OutfitItem item) => switch (item) {
  .tShirt => '👕',
  .longSleeve => '👔',
  .sweater => '🧶',
  .shorts => '🩳',
  .trousers || .thermalTrousers => '👖',
  .lightJacket || .raincoat || .coat || .winterCoat => '🧥',
  .sandals => '👡',
  .sneakers => '👟',
  .boots => '🥾',
  .umbrella => '☂️',
  .sunglasses => '🕶️',
  .sunscreen => '🧴',
  .sunHat => '👒',
  .beanie => '🧢',
  .scarf => '🧣',
  .gloves => '🧤',
};

String outfitItemLabel(AppLocalizations l10n, OutfitItem item) =>
    switch (item) {
      .tShirt => l10n.outfitItemTShirt,
      .longSleeve => l10n.outfitItemLongSleeve,
      .sweater => l10n.outfitItemSweater,
      .shorts => l10n.outfitItemShorts,
      .trousers => l10n.outfitItemTrousers,
      .thermalTrousers => l10n.outfitItemThermalTrousers,
      .lightJacket => l10n.outfitItemLightJacket,
      .raincoat => l10n.outfitItemRaincoat,
      .coat => l10n.outfitItemCoat,
      .winterCoat => l10n.outfitItemWinterCoat,
      .sandals => l10n.outfitItemSandals,
      .sneakers => l10n.outfitItemSneakers,
      .boots => l10n.outfitItemBoots,
      .umbrella => l10n.outfitItemUmbrella,
      .sunglasses => l10n.outfitItemSunglasses,
      .sunscreen => l10n.outfitItemSunscreen,
      .sunHat => l10n.outfitItemSunHat,
      .beanie => l10n.outfitItemBeanie,
      .scarf => l10n.outfitItemScarf,
      .gloves => l10n.outfitItemGloves,
    };

/// The sentence for [reason], with the values of [input] it is based on.
///
/// [precipitationTime] is when rain or snow is most likely; without it the
/// sentence speaks of the whole day. Values of [input] are shown in the given
/// units.
String outfitReasonLabel(
  AppLocalizations l10n,
  OutfitReason reason, {
  required OutfitInput input,
  DateTime? precipitationTime,
  TemperatureUnit temperatureUnit = TemperatureUnit.celsius,
  WindSpeedUnit windSpeedUnit = WindSpeedUnit.kmh,
}) {
  final feelsLike = formatTemperature(
    input.apparentTemperature,
    unit: temperatureUnit,
  );
  final chance = formatPercent(l10n, input.precipitationProbability);
  final time = precipitationTime == null
      ? null
      : formatHour(l10n, precipitationTime);

  return switch (reason) {
    .snow =>
      time == null
          ? l10n.outfitReasonSnow(chance)
          : l10n.outfitReasonSnowAt(chance, time),
    .rainLikely =>
      time == null
          ? l10n.outfitReasonRain(chance)
          : l10n.outfitReasonRainAt(chance, time),
    .freezing => l10n.outfitReasonFreezing(feelsLike),
    .hot => l10n.outfitReasonHot(feelsLike),
    .windy => l10n.outfitReasonWindy(
      formatWindSpeed(l10n, input.windSpeed, unit: windSpeedUnit),
    ),
    .highUv => l10n.outfitReasonHighUv(formatUvIndex(l10n, input.uvIndex)),
    .bigTemperatureSwing => l10n.outfitReasonBigTemperatureSwing(
      formatTemperature(input.temperatureMin, unit: temperatureUnit),
      formatTemperature(input.temperatureMax, unit: temperatureUnit),
    ),
    .cold => l10n.outfitReasonCold(feelsLike),
    .cool => l10n.outfitReasonCool(feelsLike),
    .mild => l10n.outfitReasonMild(feelsLike),
    .warm => l10n.outfitReasonWarm(feelsLike),
    .feelsColdPreference => l10n.outfitReasonFeelsColdPreference,
    .feelsWarmPreference => l10n.outfitReasonFeelsWarmPreference,
  };
}

String thermalSensitivityLabel(
  AppLocalizations l10n,
  ThermalSensitivity sensitivity,
) => switch (sensitivity) {
  .feelsCold => l10n.outfitSensitivityFeelsCold,
  .neutral => l10n.outfitSensitivityNeutral,
  .feelsWarm => l10n.outfitSensitivityFeelsWarm,
};
