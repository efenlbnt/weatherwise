/// The version shown in the settings; keep it in step with `pubspec.yaml`.
const appVersion = String.fromEnvironment('APP_VERSION', defaultValue: '1.0.0');

/// Where the source code lives.
const repositoryUrl = 'github.com/efenlbnt/weatherwise';

/// The weather data provider, which its license asks to be credited.
const dataSourceUrl = 'open-meteo.com';
