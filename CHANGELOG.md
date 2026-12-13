# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-12-13

### Added

- Forecast from Open-Meteo (no API key): current conditions, hourly temperature
  curve and precipitation bars, 7-day list and detail cards.
- Current GPS location, saved cities, city search and swiping between cities;
  refresh button and automatic refresh after 30 minutes.
- "What to wear today?" card from a pure Dart, table-based outfit engine, with
  reasons and a thermal sensitivity choice (feels cold / neutral / feels warm).
- Offline cache with stale-while-revalidate and a "last updated · offline"
  indicator.
- Weather- and time-of-day-driven backgrounds with rain, snow, cloud and
  lightning effects, and animated condition icons drawn with `CustomPainter`.
- Settings: temperature (°C / °F) and wind speed (km/h / mph) units, theme
  (system, light, dark) and language (device, English, Turkish); Open-Meteo
  attribution.
- Responsive layout for phones and wide windows; "reduce motion" support and
  WCAG AA contrast tests for all weather palettes.
- Live web demo on GitHub Pages and a signed Android APK attached to GitHub
  Releases.
- App icon and splash screen.
- CI: generated-code check, formatting, analysis, tests, coverage thresholds
  (total at least 95 %, outfit domain 100 %) and web build.

[1.0.0]: https://github.com/efenlbnt/weatherwise/releases/tag/v1.0.0
