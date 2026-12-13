import 'package:weatherwise/features/outfit/domain/outfit_input.dart';
import 'package:weatherwise/features/outfit/domain/outfit_item.dart';
import 'package:weatherwise/features/outfit/domain/outfit_reason.dart';
import 'package:weatherwise/features/outfit/domain/outfit_recommendation.dart';
import 'package:weatherwise/features/outfit/domain/thermal_sensitivity.dart';

// The rules are data: three tables and the thresholds below. To change what
// the app recommends, edit a table; `recommendOutfit` only looks things up.

/// Table 1 — how much warmer or colder the user dresses than most people, and
/// the reason given when that moves them into another temperature band.
({double shift, OutfitReason? reason}) _preferenceOf(
  ThermalSensitivity sensitivity,
) => switch (sensitivity) {
  .feelsCold => (shift: -3, reason: OutfitReason.feelsColdPreference),
  .neutral => (shift: 0, reason: null),
  .feelsWarm => (shift: 3, reason: OutfitReason.feelsWarmPreference),
};

/// Table 2 — the base outfit of each temperature band, coldest first.
///
/// A band starts at [from] °C (inclusive) and ends where the next one starts.
enum _Band {
  freezing(
    from: double.negativeInfinity,
    reason: OutfitReason.freezing,
    top: OutfitItem.sweater,
    bottom: OutfitItem.thermalTrousers,
    outerwear: OutfitItem.winterCoat,
    footwear: OutfitItem.boots,
    accessories: [OutfitItem.beanie, OutfitItem.scarf, OutfitItem.gloves],
  ),
  cold(
    from: 0,
    reason: OutfitReason.cold,
    top: OutfitItem.sweater,
    bottom: OutfitItem.trousers,
    outerwear: OutfitItem.coat,
    footwear: OutfitItem.boots,
    accessories: [OutfitItem.scarf],
  ),
  cool(
    from: 10,
    reason: OutfitReason.cool,
    top: OutfitItem.longSleeve,
    bottom: OutfitItem.trousers,
    outerwear: OutfitItem.lightJacket,
    footwear: OutfitItem.sneakers,
  ),
  mild(
    from: 17,
    reason: OutfitReason.mild,
    top: OutfitItem.tShirt,
    bottom: OutfitItem.trousers,
    footwear: OutfitItem.sneakers,
  ),
  warm(
    from: 24,
    reason: OutfitReason.warm,
    top: OutfitItem.tShirt,
    bottom: OutfitItem.shorts,
    footwear: OutfitItem.sneakers,
  ),
  hot(
    from: 30,
    reason: OutfitReason.hot,
    top: OutfitItem.tShirt,
    bottom: OutfitItem.shorts,
    footwear: OutfitItem.sandals,
  );

  new({
    required this.from,
    required this.reason,
    required this.top,
    required this.bottom,
    required this.footwear,
    this.outerwear,
    this.accessories = const [],
  });

  /// The band of [temperature]: the warmest one that has started.
  factory of(double temperature) => values.fold(
    freezing,
    (band, next) => temperature >= next.from ? next : band,
  );

  final double from;
  final OutfitReason reason;
  final OutfitItem top;
  final OutfitItem bottom;
  final OutfitItem? outerwear;
  final OutfitItem footwear;
  final List<OutfitItem> accessories;
}

// Thresholds of the weather conditions that modify the band outfit; all
// inclusive.

/// Precipitation probability, %.
const _likelyPrecipitationFrom = 50;

/// Wind speed, km/h.
const _windyFrom = 30;
const _highUvFrom = 6;

/// Difference between the day's highest and lowest temperature, °C.
const _bigTemperatureSwingFrom = 10;

/// The weather conditions of [input] that modify the band outfit.
Set<OutfitReason> _conditionsOf(OutfitInput input) {
  // Out-of-range values need no clamping: they are only compared with the
  // thresholds, which a negative value never reaches and an overshoot passes.
  final precipitationLikely =
      input.precipitationProbability >= _likelyPrecipitationFrom;
  final swing = (input.temperatureMax - input.temperatureMin).abs();
  return {
    if (precipitationLikely && input.isSnow) OutfitReason.snow,
    if (precipitationLikely && !input.isSnow) OutfitReason.rainLikely,
    if (input.windSpeed >= _windyFrom) OutfitReason.windy,
    if (input.uvIndex >= _highUvFrom) OutfitReason.highUv,
    if (swing >= _bigTemperatureSwingFrom) OutfitReason.bigTemperatureSwing,
  };
}

enum _Slot { outerwear, footwear, accessory }

/// One row of table 3: under [condition], [item] goes into [slot].
class _Modifier {
  const new(this.condition, this.slot, this.item, {this.bands});

  final OutfitReason condition;
  final _Slot slot;
  final OutfitItem item;

  /// The bands the row applies to; `null` means every band.
  final Set<_Band>? bands;
}

/// Table 3 — how each weather condition adjusts the band outfit.
///
/// An accessory row adds its item. For outerwear and footwear the first
/// matching row replaces the band's item, so the order of the rows is their
/// priority: the raincoat is listed before the light jackets and wins.
///
/// A condition without a matching row (wind on a warm day, a big swing on a
/// hot day, …) only contributes its reason.
const _modifiers = <_Modifier>[
  // Rain: always an umbrella; a raincoat only where a jacket is bearable.
  _Modifier(OutfitReason.rainLikely, _Slot.accessory, OutfitItem.umbrella),
  _Modifier(
    OutfitReason.rainLikely,
    _Slot.outerwear,
    OutfitItem.raincoat,
    bands: {_Band.cool, _Band.mild},
  ),
  _Modifier(
    OutfitReason.rainLikely,
    _Slot.footwear,
    OutfitItem.sneakers,
    bands: {_Band.hot},
  ),

  // Snow: boots whatever the band; no umbrella, no raincoat.
  _Modifier(OutfitReason.snow, _Slot.footwear, OutfitItem.boots),

  // Wind.
  _Modifier(
    OutfitReason.windy,
    _Slot.accessory,
    OutfitItem.beanie,
    bands: {_Band.cold},
  ),
  _Modifier(
    OutfitReason.windy,
    _Slot.outerwear,
    OutfitItem.lightJacket,
    bands: {_Band.mild},
  ),

  // Strong sun.
  _Modifier(OutfitReason.highUv, _Slot.accessory, OutfitItem.sunglasses),
  _Modifier(OutfitReason.highUv, _Slot.accessory, OutfitItem.sunscreen),
  _Modifier(
    OutfitReason.highUv,
    _Slot.accessory,
    OutfitItem.sunHat,
    bands: {_Band.warm, _Band.hot},
  ),

  // Big difference between day and night: a layer that can be taken off.
  _Modifier(
    OutfitReason.bigTemperatureSwing,
    _Slot.outerwear,
    OutfitItem.lightJacket,
    bands: {_Band.mild, _Band.warm},
  ),
];

/// Recommends an outfit for [input].
///
/// Pure and total: never throws, whatever the input. The rules are the tables
/// above; `test/features/outfit/domain/outfit_engine_test.dart` specifies them.
OutfitRecommendation recommendOutfit(OutfitInput input) {
  final preference = _preferenceOf(input.sensitivity);
  final band = _Band.of(input.apparentTemperature + preference.shift);
  final conditions = _conditionsOf(input);

  final modifiers = [
    for (final modifier in _modifiers)
      if (conditions.contains(modifier.condition) &&
          (modifier.bands?.contains(band) ?? true))
        modifier,
  ];
  List<OutfitItem> itemsFor(_Slot slot) => [
    for (final modifier in modifiers)
      if (modifier.slot == slot) modifier.item,
  ];

  return OutfitRecommendation(
    top: band.top,
    bottom: band.bottom,
    outerwear: itemsFor(_Slot.outerwear).firstOrNull ?? band.outerwear,
    footwear: itemsFor(_Slot.footwear).firstOrNull ?? band.footwear,
    accessories: _inDeclarationOrder({
      ...band.accessories,
      ...itemsFor(_Slot.accessory),
    }),
    reasons: _inDeclarationOrder({
      band.reason,
      ...conditions,
      if (band != _Band.of(input.apparentTemperature)) ?preference.reason,
    }),
  );
}

List<T> _inDeclarationOrder<T extends Enum>(Set<T> values) =>
    values.toList()..sort((a, b) => a.index.compareTo(b.index));
