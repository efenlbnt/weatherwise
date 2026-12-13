// Rule table of the outfit engine. These tests are the specification; the
// implementation is expected to define the same rules as a table.
//
// 0. Input normalisation (the engine never throws)
//    precipitationProbability  clamped to 0…100
//    windSpeed, uvIndex        negative values count as 0
//    temperatureMin > Max      the two are swapped (swing = |max − min|)
//    NaN is assumed not to happen.
//
// 1. Effective temperature = apparentTemperature + sensitivity shift
//    feelsCold −3° · neutral 0° · feelsWarm +3°
//
// 2. Temperature band (by effective temperature t, lower bound inclusive)
//
//    band      range         top         bottom           outerwear    footwear
//    --------  ------------  ----------  ---------------  -----------  --------
//    freezing  t < 0         sweater     thermalTrousers  winterCoat   boots
//    cold      0 ≤ t < 10    sweater     trousers         coat         boots
//    cool      10 ≤ t < 17   longSleeve  trousers         lightJacket  sneakers
//    mild      17 ≤ t < 24   tShirt      trousers         –            sneakers
//    warm      24 ≤ t < 30   tShirt      shorts           –            sneakers
//    hot       t ≥ 30        tShirt      shorts           –            sandals
//
//    Band accessories: freezing → beanie, scarf, gloves · cold → scarf.
//    Each band adds the reason of the same name.
//
// 3. Modifiers (independent of each other; they only adjust the band outfit)
//
//    condition                   reason               effect
//    --------------------------  -------------------  -----------------------
//    precipitation ≥ 50 %, rain  rainLikely           + umbrella
//                                                     cool, mild: outerwear =
//                                                       raincoat
//                                                     hot: sandals → sneakers
//    precipitation ≥ 50 %, snow  snow                 footwear = boots
//                                                     (no umbrella, no
//                                                       raincoat)
//    wind ≥ 30 km/h              windy                cold: + beanie
//                                                     mild: no outerwear →
//                                                       lightJacket
//    UV index ≥ 6                highUv               + sunglasses, sunscreen
//                                                     warm, hot: + sunHat
//    max − min ≥ 10°             bigTemperatureSwing  mild, warm: no outerwear
//                                                       → lightJacket
//                                                       (removable layer)
//    band differs from the band  feelsColdPreference  –
//    of the unshifted            / feelsWarm-
//    temperature                 Preference
//
//    `isSnow` is ignored while precipitation is below 50 %.
//    A raincoat always wins over a lightJacket.
//
// 4. Ordering
//    accessories: OutfitItem declaration order
//      (umbrella, sunglasses, sunscreen, sunHat, beanie, scarf, gloves)
//    reasons: OutfitReason declaration order, most important first
//      (snow, rainLikely, freezing, hot, windy, highUv, bigTemperatureSwing,
//       cold, cool, mild, warm, feelsColdPreference, feelsWarmPreference)
//    i.e. precipitation > extreme temperature > wind > UV > swing >
//    ordinary temperature > preference.

import 'package:flutter_test/flutter_test.dart';
import 'package:weatherwise/features/outfit/domain/outfit_engine.dart';
import 'package:weatherwise/features/outfit/domain/outfit_input.dart';
import 'package:weatherwise/features/outfit/domain/outfit_item.dart';
import 'package:weatherwise/features/outfit/domain/outfit_reason.dart';
import 'package:weatherwise/features/outfit/domain/outfit_recommendation.dart';
import 'package:weatherwise/features/outfit/domain/thermal_sensitivity.dart';

/// A calm, dry, low-UV day with a flat temperature unless stated otherwise.
OutfitInput _input({
  double feels = 20,
  double? min,
  double? max,
  int rain = 0,
  bool snow = false,
  double wind = 0,
  double uv = 0,
  ThermalSensitivity sensitivity = ThermalSensitivity.neutral,
}) => OutfitInput(
  apparentTemperature: feels,
  temperatureMin: min ?? feels,
  temperatureMax: max ?? feels,
  precipitationProbability: rain,
  isSnow: snow,
  windSpeed: wind,
  uvIndex: uv,
  sensitivity: sensitivity,
);

typedef _Layers = ({
  OutfitItem top,
  OutfitItem bottom,
  OutfitItem? outerwear,
  OutfitItem footwear,
  List<OutfitItem> accessories,
});

/// Rule table §2: the outfit of each band without any modifier.
const _bandOutfits = <OutfitReason, _Layers>{
  OutfitReason.freezing: (
    top: OutfitItem.sweater,
    bottom: OutfitItem.thermalTrousers,
    outerwear: OutfitItem.winterCoat,
    footwear: OutfitItem.boots,
    accessories: [OutfitItem.beanie, OutfitItem.scarf, OutfitItem.gloves],
  ),
  OutfitReason.cold: (
    top: OutfitItem.sweater,
    bottom: OutfitItem.trousers,
    outerwear: OutfitItem.coat,
    footwear: OutfitItem.boots,
    accessories: [OutfitItem.scarf],
  ),
  OutfitReason.cool: (
    top: OutfitItem.longSleeve,
    bottom: OutfitItem.trousers,
    outerwear: OutfitItem.lightJacket,
    footwear: OutfitItem.sneakers,
    accessories: [],
  ),
  OutfitReason.mild: (
    top: OutfitItem.tShirt,
    bottom: OutfitItem.trousers,
    outerwear: null,
    footwear: OutfitItem.sneakers,
    accessories: [],
  ),
  OutfitReason.warm: (
    top: OutfitItem.tShirt,
    bottom: OutfitItem.shorts,
    outerwear: null,
    footwear: OutfitItem.sneakers,
    accessories: [],
  ),
  OutfitReason.hot: (
    top: OutfitItem.tShirt,
    bottom: OutfitItem.shorts,
    outerwear: null,
    footwear: OutfitItem.sandals,
    accessories: [],
  ),
};

/// A temperature in the middle of each band.
const _bandSamples = <OutfitReason, double>{
  OutfitReason.freezing: -5,
  OutfitReason.cold: 5,
  OutfitReason.cool: 13,
  OutfitReason.mild: 20,
  OutfitReason.warm: 27,
  OutfitReason.hot: 33,
};

/// Asserts the outfit of [band] with the given deviations from the rule table.
///
/// `outerwear` and `footwear` replace the band's item when given; pass
/// `accessories` to replace the band's accessories.
void _expectOutfit(
  OutfitRecommendation actual, {
  required OutfitReason band,
  required List<OutfitReason> reasons,
  OutfitItem? outerwear,
  OutfitItem? footwear,
  List<OutfitItem>? accessories,
}) {
  final base = _bandOutfits[band]!;
  expect(actual.top, base.top, reason: 'top');
  expect(actual.bottom, base.bottom, reason: 'bottom');
  expect(actual.outerwear, outerwear ?? base.outerwear, reason: 'outerwear');
  expect(actual.footwear, footwear ?? base.footwear, reason: 'footwear');
  expect(
    actual.accessories,
    accessories ?? base.accessories,
    reason: 'accessories',
  );
  expect(actual.reasons, reasons, reason: 'reasons');
}

const _shifts = <ThermalSensitivity, double>{
  ThermalSensitivity.feelsCold: -3,
  ThermalSensitivity.neutral: 0,
  ThermalSensitivity.feelsWarm: 3,
};

OutfitReason _bandOf(double effectiveTemperature) =>
    switch (effectiveTemperature) {
      < 0 => OutfitReason.freezing,
      < 10 => OutfitReason.cold,
      < 17 => OutfitReason.cool,
      < 24 => OutfitReason.mild,
      < 30 => OutfitReason.warm,
      _ => OutfitReason.hot,
    };

// Warmth levels used by the monotonicity invariants.
const _topWarmth = <OutfitItem, int>{
  OutfitItem.tShirt: 0,
  OutfitItem.longSleeve: 1,
  OutfitItem.sweater: 2,
};
const _bottomWarmth = <OutfitItem, int>{
  OutfitItem.shorts: 0,
  OutfitItem.trousers: 1,
  OutfitItem.thermalTrousers: 2,
};
const _outerwearWarmth = <OutfitItem?, int>{
  null: 0,
  OutfitItem.lightJacket: 1,
  OutfitItem.raincoat: 1,
  OutfitItem.coat: 2,
  OutfitItem.winterCoat: 3,
};
const _footwearWarmth = <OutfitItem, int>{
  OutfitItem.sandals: 0,
  OutfitItem.sneakers: 1,
  OutfitItem.boots: 2,
};
const _accessories = <OutfitItem>[
  OutfitItem.umbrella,
  OutfitItem.sunglasses,
  OutfitItem.sunscreen,
  OutfitItem.sunHat,
  OutfitItem.beanie,
  OutfitItem.scarf,
  OutfitItem.gloves,
];

/// Warmth of every layer, in a fixed order, for element-wise comparison.
List<int> _warmth(OutfitRecommendation outfit) => [
  _topWarmth[outfit.top]!,
  _bottomWarmth[outfit.bottom]!,
  _outerwearWarmth[outfit.outerwear]!,
  _footwearWarmth[outfit.footwear]!,
];

/// Every weather combination of the invariant grid except the temperature and
/// the sensitivity, as a function of those two.
Iterable<OutfitInput Function(double feels, ThermalSensitivity sensitivity)>
_gridWeathers() sync* {
  for (final rain in [0, 49, 50, 100]) {
    for (final snow in [false, true]) {
      for (final wind in <double>[0, 29, 30, 100]) {
        for (final uv in <double>[0, 5, 6, 12]) {
          for (final swing in <double>[0, 12]) {
            yield (feels, sensitivity) => _input(
              feels: feels,
              min: feels - swing,
              rain: rain,
              snow: snow,
              wind: wind,
              uv: uv,
              sensitivity: sensitivity,
            );
          }
        }
      }
    }
  }
}

/// −30 … 45 °C in 1° steps.
final List<double> _gridTemperatures = [
  for (var t = -30; t <= 45; t++) t.toDouble(),
];

Iterable<OutfitInput> _grid() sync* {
  for (final weather in _gridWeathers()) {
    for (final sensitivity in ThermalSensitivity.values) {
      for (final feels in _gridTemperatures) {
        yield weather(feels, sensitivity);
      }
    }
  }
}

String _describe(OutfitInput input) =>
    'feels ${input.apparentTemperature}°, '
    'min ${input.temperatureMin}°, max ${input.temperatureMax}°, '
    'precipitation ${input.precipitationProbability}%, snow ${input.isSnow}, '
    'wind ${input.windSpeed}, uv ${input.uvIndex}, ${input.sensitivity.name}';

void main() {
  group('temperature bands', () {
    for (final MapEntry(key: band, value: feels) in _bandSamples.entries) {
      test('$feels° is ${band.name}', () {
        _expectOutfit(
          recommendOutfit(_input(feels: feels)),
          band: band,
          reasons: [band],
        );
      });
    }

    const thresholds = <(double, OutfitReason)>[
      (-30, OutfitReason.freezing),
      (-0.1, OutfitReason.freezing),
      (0, OutfitReason.cold),
      (9.9, OutfitReason.cold),
      (10, OutfitReason.cool),
      (16.9, OutfitReason.cool),
      (17, OutfitReason.mild),
      (23.9, OutfitReason.mild),
      (24, OutfitReason.warm),
      (29.9, OutfitReason.warm),
      (30, OutfitReason.hot),
      (45, OutfitReason.hot),
    ];

    for (final (feels, band) in thresholds) {
      test('threshold: $feels° is ${band.name}', () {
        _expectOutfit(
          recommendOutfit(_input(feels: feels)),
          band: band,
          reasons: [band],
        );
      });
    }

    test("the day's min and max do not move the band", () {
      _expectOutfit(
        recommendOutfit(_input(feels: 13, min: 11, max: 19)),
        band: OutfitReason.cool,
        reasons: [OutfitReason.cool],
      );
    });
  });

  group('rain', () {
    test('49% is not enough for rain gear', () {
      _expectOutfit(
        recommendOutfit(_input(rain: 49)),
        band: OutfitReason.mild,
        reasons: [OutfitReason.mild],
      );
    });

    test('from 50% on, mild rain calls for a raincoat and an umbrella', () {
      for (final rain in [50, 70, 100]) {
        _expectOutfit(
          recommendOutfit(_input(rain: rain)),
          band: OutfitReason.mild,
          outerwear: OutfitItem.raincoat,
          accessories: [OutfitItem.umbrella],
          reasons: [OutfitReason.rainLikely, OutfitReason.mild],
        );
      }
    });

    test('cool rain swaps the light jacket for a raincoat', () {
      _expectOutfit(
        recommendOutfit(_input(feels: 13, rain: 70)),
        band: OutfitReason.cool,
        outerwear: OutfitItem.raincoat,
        accessories: [OutfitItem.umbrella],
        reasons: [OutfitReason.rainLikely, OutfitReason.cool],
      );
    });

    test('cold rain keeps the coat and adds an umbrella', () {
      _expectOutfit(
        recommendOutfit(_input(feels: 5, rain: 70)),
        band: OutfitReason.cold,
        accessories: [OutfitItem.umbrella, OutfitItem.scarf],
        reasons: [OutfitReason.rainLikely, OutfitReason.cold],
      );
    });

    test('freezing rain keeps the winter coat and adds an umbrella', () {
      _expectOutfit(
        recommendOutfit(_input(feels: -5, rain: 70)),
        band: OutfitReason.freezing,
        accessories: [
          OutfitItem.umbrella,
          OutfitItem.beanie,
          OutfitItem.scarf,
          OutfitItem.gloves,
        ],
        reasons: [OutfitReason.rainLikely, OutfitReason.freezing],
      );
    });

    test('warm rain needs only an umbrella, no raincoat', () {
      _expectOutfit(
        recommendOutfit(_input(feels: 27, rain: 70)),
        band: OutfitReason.warm,
        accessories: [OutfitItem.umbrella],
        reasons: [OutfitReason.rainLikely, OutfitReason.warm],
      );
    });

    test('hot rain swaps sandals for sneakers and adds an umbrella', () {
      _expectOutfit(
        recommendOutfit(_input(feels: 33, rain: 70)),
        band: OutfitReason.hot,
        footwear: OutfitItem.sneakers,
        accessories: [OutfitItem.umbrella],
        reasons: [OutfitReason.rainLikely, OutfitReason.hot],
      );
    });
  });

  group('snow', () {
    test('cold snow: the cold outfit, no umbrella, snow as first reason', () {
      _expectOutfit(
        recommendOutfit(_input(feels: 2, rain: 80, snow: true)),
        band: OutfitReason.cold,
        reasons: [OutfitReason.snow, OutfitReason.cold],
      );
    });

    test('freezing snow: the freezing outfit, no umbrella', () {
      _expectOutfit(
        recommendOutfit(_input(feels: -5, rain: 80, snow: true)),
        band: OutfitReason.freezing,
        reasons: [OutfitReason.snow, OutfitReason.freezing],
      );
    });

    test('cool snow swaps sneakers for boots and keeps the light jacket', () {
      _expectOutfit(
        recommendOutfit(_input(feels: 11, rain: 50, snow: true)),
        band: OutfitReason.cool,
        footwear: OutfitItem.boots,
        reasons: [OutfitReason.snow, OutfitReason.cool],
      );
    });

    test('snow never brings a raincoat, even in a mild band', () {
      _expectOutfit(
        recommendOutfit(_input(rain: 80, snow: true)),
        band: OutfitReason.mild,
        footwear: OutfitItem.boots,
        reasons: [OutfitReason.snow, OutfitReason.mild],
      );
    });

    test('snow below 50% is ignored', () {
      _expectOutfit(
        recommendOutfit(_input(feels: 11, rain: 49, snow: true)),
        band: OutfitReason.cool,
        reasons: [OutfitReason.cool],
      );
    });
  });

  group('wind', () {
    test('29.9 km/h is not windy', () {
      _expectOutfit(
        recommendOutfit(_input(feels: 5, wind: 29.9)),
        band: OutfitReason.cold,
        reasons: [OutfitReason.cold],
      );
    });

    test('from 30 km/h on, cold wind adds a beanie', () {
      for (final wind in <double>[30, 45, 100]) {
        _expectOutfit(
          recommendOutfit(_input(feels: 5, wind: wind)),
          band: OutfitReason.cold,
          accessories: [OutfitItem.beanie, OutfitItem.scarf],
          reasons: [OutfitReason.windy, OutfitReason.cold],
        );
      }
    });

    test('mild wind adds a light jacket', () {
      _expectOutfit(
        recommendOutfit(_input(wind: 40)),
        band: OutfitReason.mild,
        outerwear: OutfitItem.lightJacket,
        reasons: [OutfitReason.windy, OutfitReason.mild],
      );
    });

    test('mild wind with rain: the raincoat wins over the light jacket', () {
      _expectOutfit(
        recommendOutfit(_input(wind: 40, rain: 70)),
        band: OutfitReason.mild,
        outerwear: OutfitItem.raincoat,
        accessories: [OutfitItem.umbrella],
        reasons: [
          OutfitReason.rainLikely,
          OutfitReason.windy,
          OutfitReason.mild,
        ],
      );
    });

    test('freezing wind: after the extreme temperature, outfit unchanged', () {
      _expectOutfit(
        recommendOutfit(_input(feels: -5, wind: 40)),
        band: OutfitReason.freezing,
        reasons: [OutfitReason.freezing, OutfitReason.windy],
      );
    });

    for (final band in [OutfitReason.cool, OutfitReason.warm]) {
      test('${band.name} wind only adds the reason', () {
        _expectOutfit(
          recommendOutfit(_input(feels: _bandSamples[band]!, wind: 40)),
          band: band,
          reasons: [OutfitReason.windy, band],
        );
      });
    }

    test('hot wind only adds the reason, after the extreme temperature', () {
      _expectOutfit(
        recommendOutfit(_input(feels: 33, wind: 40)),
        band: OutfitReason.hot,
        reasons: [OutfitReason.hot, OutfitReason.windy],
      );
    });
  });

  group('UV', () {
    test('UV 5.9 is not high', () {
      _expectOutfit(
        recommendOutfit(_input(feels: 33, uv: 5.9)),
        band: OutfitReason.hot,
        reasons: [OutfitReason.hot],
      );
    });

    test(
      'from UV 6 on, a hot day adds sunglasses, sunscreen and a sun hat',
      () {
        for (final uv in <double>[6, 9, 12]) {
          _expectOutfit(
            recommendOutfit(_input(feels: 33, uv: uv)),
            band: OutfitReason.hot,
            accessories: [
              OutfitItem.sunglasses,
              OutfitItem.sunscreen,
              OutfitItem.sunHat,
            ],
            reasons: [OutfitReason.hot, OutfitReason.highUv],
          );
        }
      },
    );

    test('warm with high UV also adds the sun hat', () {
      _expectOutfit(
        recommendOutfit(_input(feels: 27, uv: 8)),
        band: OutfitReason.warm,
        accessories: [
          OutfitItem.sunglasses,
          OutfitItem.sunscreen,
          OutfitItem.sunHat,
        ],
        reasons: [OutfitReason.highUv, OutfitReason.warm],
      );
    });

    for (final band in [OutfitReason.mild, OutfitReason.cool]) {
      test('${band.name} with high UV: sunglasses and sunscreen, no hat', () {
        _expectOutfit(
          recommendOutfit(_input(feels: _bandSamples[band]!, uv: 8)),
          band: band,
          accessories: [OutfitItem.sunglasses, OutfitItem.sunscreen],
          reasons: [OutfitReason.highUv, band],
        );
      });
    }

    test('freezing with high UV keeps the beanie instead of a sun hat', () {
      _expectOutfit(
        recommendOutfit(_input(feels: -5, uv: 8)),
        band: OutfitReason.freezing,
        accessories: [
          OutfitItem.sunglasses,
          OutfitItem.sunscreen,
          OutfitItem.beanie,
          OutfitItem.scarf,
          OutfitItem.gloves,
        ],
        reasons: [OutfitReason.freezing, OutfitReason.highUv],
      );
    });
  });

  group('big temperature swing (layering)', () {
    test('a 9.9° difference is not a big swing', () {
      _expectOutfit(
        recommendOutfit(_input(min: 12, max: 21.9)),
        band: OutfitReason.mild,
        reasons: [OutfitReason.mild],
      );
    });

    test('from a 10° difference on, a mild day adds a removable jacket', () {
      for (final max in <double>[22, 25, 35]) {
        _expectOutfit(
          recommendOutfit(_input(min: 12, max: max)),
          band: OutfitReason.mild,
          outerwear: OutfitItem.lightJacket,
          reasons: [OutfitReason.bigTemperatureSwing, OutfitReason.mild],
        );
      }
    });

    test('a warm day with a big swing adds a removable jacket', () {
      _expectOutfit(
        recommendOutfit(_input(feels: 27, min: 14, max: 28)),
        band: OutfitReason.warm,
        outerwear: OutfitItem.lightJacket,
        reasons: [OutfitReason.bigTemperatureSwing, OutfitReason.warm],
      );
    });

    test('a hot day with a big swing only gets the reason', () {
      _expectOutfit(
        recommendOutfit(_input(feels: 33, min: 20, max: 35)),
        band: OutfitReason.hot,
        reasons: [OutfitReason.hot, OutfitReason.bigTemperatureSwing],
      );
    });

    for (final band in [OutfitReason.cool, OutfitReason.cold]) {
      test('a ${band.name} day with a big swing keeps its outerwear', () {
        final feels = _bandSamples[band]!;
        _expectOutfit(
          recommendOutfit(_input(feels: feels, min: feels, max: feels + 12)),
          band: band,
          reasons: [OutfitReason.bigTemperatureSwing, band],
        );
      });
    }

    test('mild rain with a big swing: the raincoat is the layer', () {
      _expectOutfit(
        recommendOutfit(_input(min: 12, max: 24, rain: 70)),
        band: OutfitReason.mild,
        outerwear: OutfitItem.raincoat,
        accessories: [OutfitItem.umbrella],
        reasons: [
          OutfitReason.rainLikely,
          OutfitReason.bigTemperatureSwing,
          OutfitReason.mild,
        ],
      );
    });

    test('warm rain with a big swing: light jacket and umbrella', () {
      _expectOutfit(
        recommendOutfit(_input(feels: 27, min: 14, max: 28, rain: 70)),
        band: OutfitReason.warm,
        outerwear: OutfitItem.lightJacket,
        accessories: [OutfitItem.umbrella],
        reasons: [
          OutfitReason.rainLikely,
          OutfitReason.bigTemperatureSwing,
          OutfitReason.warm,
        ],
      );
    });
  });

  group('thermal sensitivity', () {
    test('at 12°: feelsCold dresses for cold, neutral and feelsWarm for '
        'cool', () {
      _expectOutfit(
        recommendOutfit(
          _input(feels: 12, sensitivity: ThermalSensitivity.feelsCold),
        ),
        band: OutfitReason.cold,
        reasons: [OutfitReason.cold, OutfitReason.feelsColdPreference],
      );
      _expectOutfit(
        recommendOutfit(_input(feels: 12)),
        band: OutfitReason.cool,
        reasons: [OutfitReason.cool],
      );
      // 15° is still cool: same band as neutral, so no preference reason.
      _expectOutfit(
        recommendOutfit(
          _input(feels: 12, sensitivity: ThermalSensitivity.feelsWarm),
        ),
        band: OutfitReason.cool,
        reasons: [OutfitReason.cool],
      );
    });

    test('at 15°: feelsWarm dresses for mild, neutral and feelsCold for '
        'cool', () {
      _expectOutfit(
        recommendOutfit(
          _input(feels: 15, sensitivity: ThermalSensitivity.feelsWarm),
        ),
        band: OutfitReason.mild,
        reasons: [OutfitReason.mild, OutfitReason.feelsWarmPreference],
      );
      _expectOutfit(
        recommendOutfit(_input(feels: 15)),
        band: OutfitReason.cool,
        reasons: [OutfitReason.cool],
      );
      _expectOutfit(
        recommendOutfit(
          _input(feels: 15, sensitivity: ThermalSensitivity.feelsCold),
        ),
        band: OutfitReason.cool,
        reasons: [OutfitReason.cool],
      );
    });

    test('at 25°: all three differ only when a threshold is crossed', () {
      _expectOutfit(
        recommendOutfit(
          _input(feels: 25, sensitivity: ThermalSensitivity.feelsCold),
        ),
        band: OutfitReason.mild,
        reasons: [OutfitReason.mild, OutfitReason.feelsColdPreference],
      );
      _expectOutfit(
        recommendOutfit(_input(feels: 25)),
        band: OutfitReason.warm,
        reasons: [OutfitReason.warm],
      );
      _expectOutfit(
        recommendOutfit(
          _input(feels: 25, sensitivity: ThermalSensitivity.feelsWarm),
        ),
        band: OutfitReason.warm,
        reasons: [OutfitReason.warm],
      );
    });

    test('feelsCold shifts by exactly 3°: 2.9° is freezing, 3° is cold', () {
      _expectOutfit(
        recommendOutfit(
          _input(feels: 2.9, sensitivity: ThermalSensitivity.feelsCold),
        ),
        band: OutfitReason.freezing,
        reasons: [OutfitReason.freezing, OutfitReason.feelsColdPreference],
      );
      _expectOutfit(
        recommendOutfit(
          _input(feels: 3, sensitivity: ThermalSensitivity.feelsCold),
        ),
        band: OutfitReason.cold,
        reasons: [OutfitReason.cold],
      );
    });

    test('feelsWarm shifts by exactly 3°: 26.9° is warm, 27° is hot', () {
      _expectOutfit(
        recommendOutfit(
          _input(feels: 26.9, sensitivity: ThermalSensitivity.feelsWarm),
        ),
        band: OutfitReason.warm,
        reasons: [OutfitReason.warm],
      );
      _expectOutfit(
        recommendOutfit(
          _input(feels: 27, sensitivity: ThermalSensitivity.feelsWarm),
        ),
        band: OutfitReason.hot,
        reasons: [OutfitReason.hot, OutfitReason.feelsWarmPreference],
      );
    });

    test('the shift moves only the band, not the other thresholds', () {
      _expectOutfit(
        recommendOutfit(
          _input(
            rain: 49,
            wind: 29.9,
            uv: 5.9,
            min: 12,
            max: 21.9,
            sensitivity: ThermalSensitivity.feelsCold,
          ),
        ),
        band: OutfitReason.mild,
        reasons: [OutfitReason.mild],
      );
    });
  });

  group('combined scenarios', () {
    test('cold and windy', () {
      _expectOutfit(
        recommendOutfit(_input(feels: 4, min: 2, max: 8, wind: 35, uv: 1)),
        band: OutfitReason.cold,
        accessories: [OutfitItem.beanie, OutfitItem.scarf],
        reasons: [OutfitReason.windy, OutfitReason.cold],
      );
    });

    test('hot with high UV', () {
      _expectOutfit(
        recommendOutfit(_input(feels: 34, min: 26, max: 35, wind: 10, uv: 9)),
        band: OutfitReason.hot,
        accessories: [
          OutfitItem.sunglasses,
          OutfitItem.sunscreen,
          OutfitItem.sunHat,
        ],
        reasons: [OutfitReason.hot, OutfitReason.highUv],
      );
    });

    test('an ordinary mild day', () {
      _expectOutfit(
        recommendOutfit(
          _input(feels: 21, min: 16, max: 23, rain: 20, wind: 12, uv: 4),
        ),
        band: OutfitReason.mild,
        reasons: [OutfitReason.mild],
      );
    });
  });

  group('reason priority', () {
    test('snow > extreme temperature > wind > UV > swing > preference', () {
      final outfit = recommendOutfit(
        _input(
          feels: 1,
          min: -6,
          max: 6,
          rain: 80,
          snow: true,
          wind: 40,
          uv: 8,
          sensitivity: ThermalSensitivity.feelsCold,
        ),
      );

      expect(outfit.reasons, [
        OutfitReason.snow,
        OutfitReason.freezing,
        OutfitReason.windy,
        OutfitReason.highUv,
        OutfitReason.bigTemperatureSwing,
        OutfitReason.feelsColdPreference,
      ]);
    });

    test('rain > extreme temperature > wind > UV > swing > preference', () {
      final outfit = recommendOutfit(
        _input(
          feels: 28,
          min: 18,
          max: 31,
          rain: 80,
          wind: 40,
          uv: 8,
          sensitivity: ThermalSensitivity.feelsWarm,
        ),
      );

      expect(outfit.reasons, [
        OutfitReason.rainLikely,
        OutfitReason.hot,
        OutfitReason.windy,
        OutfitReason.highUv,
        OutfitReason.bigTemperatureSwing,
        OutfitReason.feelsWarmPreference,
      ]);
    });

    test('an ordinary temperature comes after every modifier and before the '
        'preference', () {
      final outfit = recommendOutfit(
        _input(
          feels: 18,
          min: 10,
          max: 22,
          rain: 80,
          wind: 40,
          uv: 8,
          sensitivity: ThermalSensitivity.feelsCold,
        ),
      );

      expect(outfit.reasons, [
        OutfitReason.rainLikely,
        OutfitReason.windy,
        OutfitReason.highUv,
        OutfitReason.bigTemperatureSwing,
        OutfitReason.cool,
        OutfitReason.feelsColdPreference,
      ]);
    });
  });

  group('out-of-range input', () {
    test('a probability above 100 counts as 100', () {
      _expectOutfit(
        recommendOutfit(_input(rain: 150)),
        band: OutfitReason.mild,
        outerwear: OutfitItem.raincoat,
        accessories: [OutfitItem.umbrella],
        reasons: [OutfitReason.rainLikely, OutfitReason.mild],
      );
    });

    test('negative probability, wind and UV count as 0', () {
      _expectOutfit(
        recommendOutfit(_input(rain: -20, snow: true, wind: -5, uv: -1)),
        band: OutfitReason.mild,
        reasons: [OutfitReason.mild],
      );
    });

    test('min above max: the two are swapped', () {
      _expectOutfit(
        recommendOutfit(_input(min: 24, max: 12)),
        band: OutfitReason.mild,
        outerwear: OutfitItem.lightJacket,
        reasons: [OutfitReason.bigTemperatureSwing, OutfitReason.mild],
      );
      _expectOutfit(
        recommendOutfit(_input(min: 21.9, max: 12)),
        band: OutfitReason.mild,
        reasons: [OutfitReason.mild],
      );
    });

    test('extreme values do not throw', () {
      for (final extreme in <double>[
        -1000000000,
        1000000000,
        double.infinity,
      ]) {
        for (final sensitivity in ThermalSensitivity.values) {
          final outfit = recommendOutfit(
            OutfitInput(
              apparentTemperature: extreme,
              temperatureMin: -extreme,
              temperatureMax: extreme,
              precipitationProbability: 1 << 40,
              isSnow: false,
              windSpeed: extreme,
              uvIndex: extreme,
              sensitivity: sensitivity,
            ),
          );

          expect(outfit.reasons, isNotEmpty);
        }
      }
    });
  });

  // Every combination of: feels −30…45° (1° steps) × precipitation
  // {0, 49, 50, 100} × snow × wind {0, 29, 30, 100} × UV {0, 5, 6, 12} ×
  // swing {0°, 12°} × the three sensitivities.
  group('invariants over the whole input grid', () {
    void forEachOutfit(
      void Function(OutfitInput input, OutfitRecommendation outfit) check,
    ) {
      for (final input in _grid()) {
        check(input, recommendOutfit(input));
      }
    }

    test('never throws', () {
      for (final input in _grid()) {
        expect(
          () => recommendOutfit(input),
          returnsNormally,
          reason: _describe(input),
        );
      }
    });

    test('every slot holds an item of its own kind', () {
      forEachOutfit((input, outfit) {
        final reason = _describe(input);
        expect(_topWarmth, contains(outfit.top), reason: reason);
        expect(_bottomWarmth, contains(outfit.bottom), reason: reason);
        expect(_outerwearWarmth, contains(outfit.outerwear), reason: reason);
        expect(_footwearWarmth, contains(outfit.footwear), reason: reason);
        expect(_accessories, containsAll(outfit.accessories), reason: reason);
      });
    });

    test('accessories have no duplicates and follow declaration order', () {
      forEachOutfit((input, outfit) {
        final indexes = [for (final item in outfit.accessories) item.index];
        expect(
          indexes,
          {...indexes}.toList()..sort(),
          reason: _describe(input),
        );
      });
    });

    test('reasons are never empty, have no duplicates and follow priority '
        'order', () {
      forEachOutfit((input, outfit) {
        final indexes = [for (final reason in outfit.reasons) reason.index];
        expect(indexes, isNotEmpty, reason: _describe(input));
        expect(
          indexes,
          {...indexes}.toList()..sort(),
          reason: _describe(input),
        );
      });
    });

    test('exactly one band reason, matching the effective temperature', () {
      forEachOutfit((input, outfit) {
        final effective =
            input.apparentTemperature + _shifts[input.sensitivity]!;
        expect(outfit.reasons.where(_bandOutfits.containsKey), [
          _bandOf(effective),
        ], reason: _describe(input));
      });
    });

    test('top and bottom depend only on the band', () {
      forEachOutfit((input, outfit) {
        final base =
            _bandOutfits[outfit.reasons.firstWhere(_bandOutfits.containsKey)]!;
        expect(
          (outfit.top, outfit.bottom),
          (base.top, base.bottom),
          reason: _describe(input),
        );
      });
    });

    test('modifier reasons appear exactly when their threshold is met', () {
      forEachOutfit((input, outfit) {
        final wet = input.precipitationProbability >= 50;
        final swing = input.temperatureMax - input.temperatureMin;
        final effective =
            input.apparentTemperature + _shifts[input.sensitivity]!;
        final bandMoved =
            _bandOf(effective) != _bandOf(input.apparentTemperature);

        expect(
          {
            for (final reason in outfit.reasons)
              if (!_bandOutfits.containsKey(reason)) reason,
          },
          {
            if (wet && input.isSnow) OutfitReason.snow,
            if (wet && !input.isSnow) OutfitReason.rainLikely,
            if (input.windSpeed >= 30) OutfitReason.windy,
            if (input.uvIndex >= 6) OutfitReason.highUv,
            if (swing >= 10) OutfitReason.bigTemperatureSwing,
            if (bandMoved)
              switch (input.sensitivity) {
                ThermalSensitivity.feelsCold =>
                  OutfitReason.feelsColdPreference,
                ThermalSensitivity.feelsWarm =>
                  OutfitReason.feelsWarmPreference,
                ThermalSensitivity.neutral => fail('neutral never shifts'),
              },
          },
          reason: _describe(input),
        );
      });
    });

    test('no absurd combinations', () {
      forEachOutfit((input, outfit) {
        final reason = _describe(input);
        final accessories = outfit.accessories;
        final reasons = outfit.reasons;
        bool has(OutfitItem item) => accessories.contains(item);
        final coldBand =
            reasons.contains(OutfitReason.cold) ||
            reasons.contains(OutfitReason.freezing);

        if (outfit.bottom == OutfitItem.shorts) {
          expect(
            outfit.outerwear,
            isNot(anyOf(OutfitItem.coat, OutfitItem.winterCoat)),
            reason: 'shorts with a coat: $reason',
          );
          expect(outfit.top, OutfitItem.tShirt, reason: reason);
        }
        if (outfit.footwear == OutfitItem.sandals) {
          expect(reasons, contains(OutfitReason.hot), reason: reason);
          expect(
            reasons,
            isNot(
              anyOf(
                contains(OutfitReason.snow),
                contains(OutfitReason.rainLikely),
              ),
            ),
            reason: 'sandals in rain or snow: $reason',
          );
        }
        if (reasons.contains(OutfitReason.snow)) {
          expect(outfit.footwear, OutfitItem.boots, reason: reason);
          expect(outfit.outerwear, isNot(OutfitItem.raincoat), reason: reason);
        }
        expect(
          has(OutfitItem.umbrella),
          reasons.contains(OutfitReason.rainLikely),
          reason: 'umbrella exactly when rain is likely: $reason',
        );
        if (outfit.outerwear == OutfitItem.raincoat) {
          expect(reasons, contains(OutfitReason.rainLikely), reason: reason);
        }
        expect(
          has(OutfitItem.gloves),
          reasons.contains(OutfitReason.freezing),
          reason: 'gloves exactly when freezing: $reason',
        );
        expect(
          has(OutfitItem.scarf),
          coldBand,
          reason: 'scarf exactly when cold or freezing: $reason',
        );
        if (has(OutfitItem.beanie)) {
          expect(coldBand, isTrue, reason: 'beanie only in the cold: $reason');
        }
        expect(
          has(OutfitItem.sunglasses),
          reasons.contains(OutfitReason.highUv),
          reason: 'sunglasses exactly when UV is high: $reason',
        );
        expect(
          has(OutfitItem.sunscreen),
          reasons.contains(OutfitReason.highUv),
          reason: 'sunscreen exactly when UV is high: $reason',
        );
        if (has(OutfitItem.sunHat)) {
          expect(reasons, contains(OutfitReason.highUv), reason: reason);
          expect(has(OutfitItem.beanie), isFalse, reason: reason);
        }
      });
    });

    test('colder weather never means lighter clothes', () {
      for (final weather in _gridWeathers()) {
        for (final sensitivity in ThermalSensitivity.values) {
          // From the coldest to the warmest: warmth may only go down.
          var previous = <int>[9, 9, 9, 9];
          for (final feels in _gridTemperatures) {
            final input = weather(feels, sensitivity);
            final warmth = _warmth(recommendOutfit(input));
            for (var layer = 0; layer < warmth.length; layer++) {
              expect(
                warmth[layer],
                lessThanOrEqualTo(previous[layer]),
                reason: 'layer $layer got warmer at ${_describe(input)}',
              );
            }
            previous = warmth;
          }
        }
      }
    });

    test('feelsCold dresses at least as warm as neutral, neutral at least as '
        'warm as feelsWarm', () {
      for (final weather in _gridWeathers()) {
        for (final feels in _gridTemperatures) {
          final [cold, neutral, warm] = [
            for (final sensitivity in [
              ThermalSensitivity.feelsCold,
              ThermalSensitivity.neutral,
              ThermalSensitivity.feelsWarm,
            ])
              _warmth(recommendOutfit(weather(feels, sensitivity))),
          ];
          for (var layer = 0; layer < neutral.length; layer++) {
            final reason =
                'layer $layer at '
                '${_describe(weather(feels, ThermalSensitivity.neutral))}';
            expect(
              cold[layer],
              greaterThanOrEqualTo(neutral[layer]),
              reason: reason,
            );
            expect(
              neutral[layer],
              greaterThanOrEqualTo(warm[layer]),
              reason: reason,
            );
          }
        }
      }
    });
  });
}
