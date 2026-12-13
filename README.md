# WeatherWise

A Flutter weather app that will suggest what to wear based on the forecast.

[![CI](https://github.com/efenlbnt/weatherwise/actions/workflows/ci.yml/badge.svg)](https://github.com/efenlbnt/weatherwise/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
![Flutter 3.50.1](https://img.shields.io/badge/Flutter-3.50.1-02569B?logo=flutter)
![Dart 3.14](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart)

> **Status: early development.** Only the project skeleton exists today: the
> app opens to a placeholder screen and shows no weather data yet. Planned
> features are listed in the [Roadmap](#roadmap). Screenshots are coming soon.

## What exists today

- Flutter app shell for Android, iOS and web
- Material 3 light and dark themes generated from a single seed color
- Routing with go_router, exposed through a generated Riverpod provider
- Strict linting with very_good_analysis
- CI on every push and pull request: generated-code check, formatting,
  static analysis, tests and a web build

## Tech stack

| Tool | Why |
|---|---|
| Flutter / Dart 3 | One codebase for Android, iOS and web. |
| Riverpod + riverpod_generator | Compile-safe state and dependency injection without `BuildContext`. |
| go_router | Declarative, URL-based routing that also works on web. |
| dio | HTTP client with interceptors and timeouts (installed, used from step 02). |
| freezed + json_serializable | Immutable models and JSON parsing without hand-written boilerplate (installed, used from step 02). |
| very_good_analysis | A strict, widely used lint set that keeps the code consistent. |
| GitHub Actions | Every change is formatted, analyzed, tested and built before merge. |

Weather data will come from [Open-Meteo](https://open-meteo.com/), which is
free and needs no API key.

## Architecture

This is the **target architecture**. Today only `app/`, `core/theme/` and
`features/weather/presentation/` exist.

```mermaid
flowchart LR
    P["presentation<br/>widgets, providers"] --> D["domain<br/>entities, rules"]
    DA["data<br/>API clients, repositories"] --> D
    DA --> API[("Open-Meteo")]
```

`presentation` and `data` both depend on `domain`; `domain` depends on
neither. Widgets reach repositories only through providers.

```text
lib/
├── main.dart
├── app/                  # app widget, router
├── core/                 # shared code: theme, network, errors
└── features/
    └── <feature>/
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

Generated files (`*.g.dart`) are committed. Regenerate them after changing an
annotated file:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Tests

```bash
flutter analyze
flutter test
```

## Roadmap

- [x] 01 — Project skeleton and CI
- [ ] 02 — Data layer (Open-Meteo)
- [ ] 03 — Location and saved cities
- [ ] 04 — Home screen: current, hourly and 7-day forecast
- [ ] 05 — Outfit suggestion engine
- [ ] 06 — Cache and offline mode
- [ ] 07 — Dynamic backgrounds and animations
- [ ] 08 — Settings and localization (Turkish, English)
- [ ] 09 — Tests, web demo, APK release and final README

## License

[MIT](LICENSE)
