# WeatherWise

A Flutter weather app that shows the forecast for your location and suggests what to wear.

[![CI](https://github.com/efenlbnt/weatherwise/actions/workflows/ci.yml/badge.svg)](https://github.com/efenlbnt/weatherwise/actions/workflows/ci.yml)
[![Deploy web](https://github.com/efenlbnt/weatherwise/actions/workflows/deploy-web.yml/badge.svg)](https://github.com/efenlbnt/weatherwise/actions/workflows/deploy-web.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
![Flutter 3.50.1](https://img.shields.io/badge/Flutter-3.50.1-02569B?logo=flutter)
![Dart 3.14](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart)

**[Live demo](https://efenlbnt.github.io/weatherwise/)** (Flutter web, no sign-up, no API key) ·
**[Download APK](https://github.com/efenlbnt/weatherwise/releases/latest)** (Android, from the latest release)

<p align="center">
  <img src="docs/media/home-phone.jpg" alt="Home screen on a phone: weather-driven background, current conditions, the what-to-wear card, hourly chart and 7-day forecast" width="260">
  &nbsp;&nbsp;
  <img src="docs/media/home-wide.jpg" alt="Home screen on a wide window with the dynamic background and the what-to-wear card" width="520">
</p>

## Features

- **Forecast from Open-Meteo**: current conditions, an hourly view (temperature
  curve and precipitation bars), a 7-day list and detail cards.
- **Locations**: current GPS position, saved cities and city search; swipe
  between cities.
- **["What to wear today?"](#what-to-wear-outfit-engine)**: an outfit suggestion
  with reasons, adjustable to whether you usually feel cold or warm.
- **Offline cache**: the last forecast of each city is stored on the device and
  shown right away (stale-while-revalidate). When the network fails, it stays on
  screen with a "last updated · offline" note.
- **Dynamic backgrounds**: the background follows the weather and the time of
  day, with rain, snow, cloud and lightning effects. The animated condition
  icons and effects are drawn in code (`CustomPainter`); there are no Lottie or
  image assets.
- **Settings**: °C / °F, km/h / mph, theme (system, light, dark) and language
  (device, English, Turkish). Saved on the device.
- **Responsive**: phone and wide windows, including the web build.
- **Accessibility**: "reduce motion" stops the animations; a test checks WCAG AA
  contrast (4.5:1) for every weather palette in light and dark themes.
- Every screen has loading, error (with retry) and data states.

## What to wear (outfit engine)

The engine turns today's forecast into one outfit: top, bottom, outerwear,
footwear and accessories, plus a list of reasons shown in the app.

**Inputs** (`OutfitInput`): apparent temperature, today's minimum and maximum
temperature, precipitation probability, whether the precipitation is snow, wind
speed (km/h), UV index and the user's thermal sensitivity. When building the
input from a forecast, precipitation probability and UV index are the peak of
the **remaining hours of today** only (past hours are ignored, so no sunscreen
is suggested at night); without hourly data the daily values are used.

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
- Written test-first. The domain folder has 100 % line coverage, enforced in CI.
- Invariant tests run over a grid of 58,368 inputs (temperature -30 to 45 °C in
  1° steps x 3 sensitivities x rain, snow, wind, UV and swing combinations).
- The engine is total: out-of-range input (for example precipitation over 100 %
  or a negative wind speed) never throws.

## Tech stack

| Tool | Why |
|---|---|
| Flutter 3.50 / Dart 3 | One codebase for Android, iOS and web; Dart 3 records, patterns and sealed types keep the domain code compact. |
| Riverpod 3 + riverpod_generator | Compile-safe state and dependency injection without `BuildContext`. |
| go_router | Declarative, URL-based routing that also works on web (deep links such as `/settings`). |
| dio | HTTP client with timeouts and typed error handling for the Open-Meteo calls. |
| freezed + json_serializable | Immutable models and JSON parsing without hand-written boilerplate. |
| fl_chart | Hourly temperature curve. |
| CustomPainter | Weather backgrounds, particle effects and condition icons, without asset files. |
| geolocator | Current position on mobile and web. |
| shared_preferences | Small key-value storage (localStorage on web) for saved cities, the forecast cache, settings and the sensitivity choice; no init step. |
| flutter_localizations + intl (ARB) | Type-safe, generated translations (English, Turkish). |
| mocktail + flutter_test + alchemist | Unit and widget tests with no network access; golden tests for backgrounds and icons. |
| very_good_analysis | A strict, widely used lint set that keeps the code consistent. |
| GitHub Actions | Every change is formatted, analyzed, tested and built; web and APK releases are automated. |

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
├── core/
│   ├── config/           # app version
│   ├── error/            # AppFailure (sealed) and Result
│   ├── theme/            # app theme, weather palettes (the only place with colors)
│   └── widgets/          # shared widgets (loading/error/empty message)
├── l10n/                 # ARB files (tr, en) and generated localizations
└── features/
    ├── weather/          # forecast
    │   ├── data/         #   Open-Meteo client, repository, cache, DTOs (dto/)
    │   ├── domain/
    │   └── presentation/ #   home page, widgets/, background/ (painters)
    ├── locations/        # GPS, saved cities, city search (data, domain, presentation)
    ├── settings/         # units, theme, language (data, domain, presentation)
    └── outfit/           # outfit engine (pure Dart domain) and its UI (data, domain, presentation)
```

**Engineering decisions**

- **Wall-clock times stay wall-clock.** The API returns times in the location's
  local time. They are held as UTC-flagged `DateTime`s and never passed through
  `toLocal()` or compared with the device clock, so the device's time zone or
  DST cannot shift a forecast. "Now" comes from the API's `current.time`.
- **Errors are values.** Repositories return a `Result` and a sealed
  `AppFailure` instead of throwing; the UI always handles loading, error (retry)
  and data, and a failed refresh keeps the previous data on screen.
- **Units convert only when formatting.** Temperature is °C and wind is km/h
  everywhere inside the app; conversion to °F / mph happens in one formatter
  file. The outfit thresholds never change with the unit.
- **The cache never shows another day.** A cached forecast that crosses the
  location's day boundary (or whose clock went backwards) is not shown, and a
  cached current-location forecast is ignored if you moved more than about 10 km.
- **Colors live in the theme layer.** Palettes are in `core/theme`; a contrast
  test checks every weather condition (day and night, light and dark theme)
  against 4.5:1.

## Getting started

Requires the Flutter SDK (stable, 3.50.1 or newer).

```bash
git clone https://github.com/efenlbnt/weatherwise.git
cd weatherwise
flutter pub get
flutter run -d chrome
```

Generated files (`*.g.dart`, `*.freezed.dart`, localizations) are committed. Regenerate them
after changing an annotated file:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Tests

```bash
flutter analyze
flutter test                          # everything, including golden tests
flutter test test/features/outfit     # only the outfit tests
```

The golden images were rendered on macOS and differ by a few anti-aliased pixels
on Linux, so CI skips them and they run locally. To regenerate them after a
visual change:

```bash
flutter test --update-goldens test/goldens
```

Coverage as CI checks it (total line coverage of at least 95 %, generated files
excluded, and `lib/features/outfit/domain/` at 100 %):

```bash
flutter test --coverage --exclude-tags golden && tool/coverage.sh 95
```

Current state: 950 tests (946 without goldens), 98.8 % line coverage, 100 % in
the outfit domain.

## CI/CD

| Workflow | Trigger | What it does |
|---|---|---|
| `ci.yml` | push to `main`, pull requests | Checks that generated code is up to date, formatting, `flutter analyze`, tests (without goldens), the coverage thresholds and a web build. |
| `deploy-web.yml` | push to `main` | Builds the web release with `--base-href /weatherwise/` and deploys it to GitHub Pages. |
| `release.yml` | tag `v*` | Builds a release-signed APK and attaches it to a GitHub Release; it fails if the signing secrets are missing. |

## Roadmap

- [x] 01 - Project skeleton and CI
- [x] 02 - Data layer (Open-Meteo)
- [x] 03 - Location and saved cities
- [x] 04 - Home screen: current, hourly and 7-day forecast
- [x] 05 - Outfit suggestion engine
- [x] 06 - Cache and offline mode
- [x] 07 - Dynamic backgrounds and animations
- [x] 08 - Settings and localization
- [x] 09 - Tests, web demo, APK release and final README

### Known limitations

- Golden tests run only locally, not in CI (see above).
- Animation performance (60 fps) was not measured in profile mode.
- The iOS build was not verified.
- The emoji on the outfit card can load late on the first open on web.
- A cached forecast from a previous day is not shown at all.
- The links on the settings screen are plain text, not tappable.
- The current location is shown as "Current location"; there is no reverse
  geocoding.

## Data source

Weather and city search data come from [Open-Meteo](https://open-meteo.com/)
(free, no API key), licensed under CC BY 4.0 and credited in the settings screen.

## License

[MIT](LICENSE). See also the [changelog](CHANGELOG.md).
