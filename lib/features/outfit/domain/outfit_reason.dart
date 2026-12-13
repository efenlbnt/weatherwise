/// Why an outfit was recommended; the UI maps each value to a translated text.
///
/// Declared in priority order: the engine lists reasons in this order, most
/// important first.
enum OutfitReason {
  snow,
  rainLikely,
  freezing,
  hot,
  windy,
  highUv,
  bigTemperatureSwing,
  cold,
  cool,
  mild,
  warm,
  feelsColdPreference,
  feelsWarmPreference,
}
