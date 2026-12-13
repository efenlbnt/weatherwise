# WeatherWise

A Flutter weather app that shows the forecast for your location and suggests what to wear.

[![CI](https://github.com/efenlbnt/weatherwise/actions/workflows/ci.yml/badge.svg)](https://github.com/efenlbnt/weatherwise/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
![Flutter 3.50.1](https://img.shields.io/badge/Flutter-3.50.1-02569B?logo=flutter)
![Dart 3.14](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart)

<p align="center">
  <img src="docs/media/home-phone.jpg" alt="Home screen on a phone: weather-driven background, current conditions, the what-to-wear card, hourly chart and 7-day forecast" width="260">
  &nbsp;&nbsp;
  <img src="docs/media/home-wide.jpg" alt="Home screen on a wide window with the dynamic background and the what-to-wear card" width="520">
</p>

> **Status: in development.** Steps 01-08 of the [roadmap](#roadmap) are done.
> The hosted web demo, the APK release and the final README polish (step 09)
> are not done yet.

## Features

- **Weather from Open-Meteo**: no API key needed. Current conditions, an hourly
  view (temperature curve and precipitation bars), a 7-day list and detail cards.
- **Locations**: current GPS position, saved cities and city search.
- **Swipe between cities**, a refresh button, automatic refresh after
  30 minutes. A failed refresh keeps the previous data on screen and says so.
- **["What to wear today?"](#what-to-wear-outfit-engine)**: an outfit suggestion
  with reasons, adjustable to whether you usually feel cold or warm.
- **Offline cache**: the last forecast of each city is stored on the device and
  shown right away (stale-while-revalidate). When the network fails, the stored
  forecast stays on screen and is marked offline.
- **Dynamic backgrounds**: the background follows the weather and the time of
  day, with rain, snow, cloud and lightning effects and custom animated
  condition icons.
- **Settings**: temperature (°C / °F) and wind speed (km/h / mph) units, theme
  (system, light, dark) and language (device, English, Turkish). Changes apply
  at once and are saved on the device. The screen also credits Open-Meteo.
- Responsive layout (phone and wide windows), light and dark Material 3 themes.
- Every screen has loading, error (with retry) and data states.
- Texts are in ARB files (Turkish and English), with an in-app language switch.
- CI on every push and pull request: generated-code check, formatting, static
  analysis, tests and a web build.

## What to wear (outfit engine)

The engine turns today's forecast into one outfit: top, bottom, outerwear,
footwear and accessories, plus a list of reasons shown in the app.

**Inputs** (`OutfitInput`): apparent temperature, today's minimum and maximum
temperature, precipitation probability, whether the precipitation is snow, wind
speed (km/h), UV index and the user's thermal sensitivity. When building the
input from a forecast, precipitation is the peak of the remaining hours of
today.

**1. Temperature bands.** The effective temperature is the apparent temperature
plus the sensitivity shift. The lower bound of each band is inclusive.

| Band | Effective temp. | Top | Bottom | Outerwear | Footwear | Accessories |
|---|---|---|---|---|---|---|
| freezing | below 0 °C | sweater | thermal trousers | winter coat | boots | beanie, scarf, gloves |
| cold | 0 to below 10 °C | sweater | trousers | coat | boots | scarf |
| cool | 10 to below 17 °C | long sleeve | trousers | light jacket | sneakers | - |
| mild | 17 to below 24 °C | t-shirt | trousers | - | sneakers | - |
| warm | 24 to below 30 °C | t-shirt | shorts | - | sneakers | - |
| hot | 30 °C and above | t-shirt | shorts | - | sandals | - |

**2. Modifiers.** Each weather condition adjusts the band outfit. Thresholds are
inclusive.

| Condition | Effect |
|---|---|
| Precipitation >= 50 %, rain | + umbrella; cool, mild: outerwear = raincoat; hot: sandals become sneakers |
| Precipitation >= 50 %, snow | footwear = boots (no umbrella, no raincoat) |
| Wind >= 30 km/h | cold: + beanie; mild: light jacket if there is no outerwear |
| UV index >= 6 | + sunglasses, sunscreen; warm, hot: + sun hat |
| Max - min >= 10 ° | mild, warm: light jacket if there is no outerwear (a removable layer) |

A raincoat wins over a light jacket. A condition without a matching row (for
example wind on a warm day) only adds its reason. The snow flag is ignored while
precipitation is below 50 %.

**Thermal sensitivity.** In the details sheet you can choose "feels cold"
(-3 °), neutral (0 °) or "feels warm" (+3 °). The choice shifts the effective
temperature and is saved on the device. A preference reason is shown only when
it actually moves you into another band.

**Reason priority.** Reasons are listed most important first: snow, rain,
freezing, hot, wind, high UV, big temperature swing, cold, cool, mild, warm,
then the sensitivity preference.

**Engineering notes**

- `lib/features/outfit/domain/` is pure Dart with no Flutter imports.
- The rules are data (a band enum and a modifier table); `recommendOutfit` only
  looks them up, so changing a rule means editing a table row.
- Written test-first. The domain folder has 100 % line coverage.
- Invariant tests run over a grid of 58,368 inputs (temperature -30 to 45 °C in
  1° steps x 3 sensitivities x rain, snow, wind, UV and swing combinations).
- The engine is total: out-of-range input (for example precipitation over 100 %
  or a negative wind speed) never throws.

## Tech stack

| Tool | Why |
|---|---|
| Flutter 3.50 / Dart 3 | One codebase for Android, iOS and web; Dart 3 records, patterns and sealed types keep the domain code compact. |
| Riverpod 3 + riverpod_generator | Compile-safe state and dependency injection without `BuildContext`. |
| go_router | Declarative, URL-based routing that also works on web. |
| dio | HTTP client with timeouts and typed error handling for the Open-Meteo calls. |
| freezed + json_serializable | Immutable models and JSON parsing without hand-written boilerplate. |
| fl_chart | Hourly temperature curve. |
| CustomPainter | Weather backgrounds, particle effects and the condition icons, without asset files. |
| geolocator | Current position on mobile and web. |
| shared_preferences | Small key-value storage for saved cities, the forecast cache, the settings and the sensitivity choice. |
| flutter_localizations + intl (ARB) | Type-safe, generated translations. |
| mocktail + flutter_test | Unit and widget tests; no test touches the network. |
| very_good_analysis | A strict, widely used lint set that keeps the code consistent. |
| GitHub Actions | Every change is formatted, analyzed, tested and built before merge. |

Weather and city search data come from [Open-Meteo](https://open-meteo.com/),
which is free and needs no API key (data under CC BY 4.0, credited in the
settings screen).

## Architecture

Feature-first. Inside a feature, `presentation` and `data` both depend on
`domain`; `domain` depends on neither. Widgets reach repositories only through
providers.

```mermaid
flowchart LR
    P["presentation<br/>pages, widgets, controllers"] --> D["domain<br/>entities, rules, repository interfaces"]
    DA["data<br/>repositories, DTOs, providers"] --> D
    DA --> API[("Open-Meteo<br/>forecast + geocoding")]
    DA --> LS[("shared_preferences")]
    DA --> GPS[("geolocator")]
```

```text
lib/
├── main.dart
├── app/                  # app widget, router
├── core/                 # theme, error types, shared widgets
├── l10n/                 # ARB files (tr, en) and generated localizations
└── features/
    ├── weather/          # forecast: data (+ dto), domain, presentation (+ widgets)
    ├── locations/        # GPS, saved cities, city search
    ├── settings/         # units, theme, language
    └── outfit/           # outfit engine (pure Dart domain) and its UI
        ├── data/
        ├── domain/
        └── presentation/
```

## Getting started

Requires the Flutter SDK (stable, 3.50.1 or newer).

```bash
git clone https://github.com/efenlbnt/weatherwise.git
cd weatherwise
flutter pub get
flutter run -d chrome
```

Generated files (`*.g.dart`, `*.freezed.dart`) are committed. Regenerate them
after changing an annotated file:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Tests

```bash
flutter analyze
flutter test
```

Only the outfit tests:

```bash
flutter test test/features/outfit
```

## Roadmap

- [x] 01 - Project skeleton and CI
- [x] 02 - Data layer (Open-Meteo)
- [x] 03 - Location and saved cities
- [x] 04 - Home screen: current, hourly and 7-day forecast
- [x] 05 - Outfit suggestion engine
- [x] 06 - Cache and offline mode
- [x] 07 - Dynamic backgrounds and animations
- [x] 08 - Settings and localization (language and unit selection)
- [ ] 09 - Tests, web demo, APK release and final README

Known gaps today: there is no hosted web demo and no APK release yet (step 09).

## License

[MIT](LICENSE)
