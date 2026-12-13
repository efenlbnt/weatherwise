/// Length of the one loop every backdrop effect repeats in.
///
/// Particles move at a whole number of cycles per loop, so the animation
/// has no seam when the controller starts over.
const backgroundLoop = Duration(seconds: 120);

/// [backgroundLoop] in seconds.
const backgroundLoopSeconds = 120.0;

/// The fractional part of [value], in [0, 1).
double fract(double value) => value - value.floorToDouble();
