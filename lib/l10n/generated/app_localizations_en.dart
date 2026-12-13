// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'WeatherWise';

  @override
  String get retry => 'Try again';

  @override
  String get errorNetwork => 'Check your internet connection and try again.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get citySearchHint => 'Search for a city';

  @override
  String get citySearchClear => 'Clear search';

  @override
  String get citySearchPrompt => 'Type a city name to find it';

  @override
  String citySearchNoResults(String query) {
    return 'No cities found for “$query”';
  }

  @override
  String get citySearchErrorTitle => 'Couldn\'t search for cities';

  @override
  String citySearchAdd(String name) {
    return 'Add $name';
  }

  @override
  String citySearchAlreadySaved(String name) {
    return '$name is already saved';
  }

  @override
  String get savedLocationsEmptyTitle => 'No cities yet';

  @override
  String get savedLocationsEmptyBody =>
      'Search for a city and add it to see it here.';

  @override
  String savedLocationsRemove(String name) {
    return 'Remove $name';
  }

  @override
  String get savedLocationsTitle => 'Cities';

  @override
  String get savedLocationsAdd => 'Add city';

  @override
  String get savedLocationsErrorTitle => 'Couldn\'t load your cities';

  @override
  String get currentLocation => 'Current location';

  @override
  String get currentLocationLoading => 'Finding your location…';

  @override
  String get currentLocationPermissionDenied =>
      'Location access isn\'t allowed';

  @override
  String get currentLocationServiceDisabled =>
      'Location services are turned off';

  @override
  String get currentLocationUnavailable => 'Couldn\'t get your location';

  @override
  String get citySearchTitle => 'Add a city';

  @override
  String citySearchAdded(String name) {
    return '$name added';
  }

  @override
  String get homeNoLocationTitle => 'No location yet';

  @override
  String get homeNoLocationBody => 'Add a city to see its weather.';

  @override
  String get homeLocatingBody => 'You can also add a city yourself.';

  @override
  String homePageIndicator(int current, int total) {
    return 'Location $current of $total';
  }

  @override
  String homePageIndicatorShow(String name) {
    return 'Show $name';
  }

  @override
  String get homeRefresh => 'Refresh';

  @override
  String get errorServer =>
      'The weather service isn\'t responding. Please try again later.';

  @override
  String get weatherErrorTitle => 'Couldn\'t load the weather';

  @override
  String get weatherLoading => 'Loading weather…';

  @override
  String get weatherToday => 'Today';

  @override
  String weatherFeelsLike(String temperature) {
    return 'Feels like $temperature';
  }

  @override
  String weatherHighLow(String high, String low) {
    return 'H: $high  L: $low';
  }

  @override
  String weatherHighLowSemantics(String high, String low) {
    return 'High $high, low $low';
  }

  @override
  String weatherPrecipitationChance(String percent) {
    return '$percent chance of precipitation';
  }

  @override
  String unitKmh(String value) {
    return '$value km/h';
  }

  @override
  String unitMm(String value) {
    return '$value mm';
  }

  @override
  String get valueUnavailable => '–';

  @override
  String get windDirectionN => 'N';

  @override
  String get windDirectionNE => 'NE';

  @override
  String get windDirectionE => 'E';

  @override
  String get windDirectionSE => 'SE';

  @override
  String get windDirectionS => 'S';

  @override
  String get windDirectionSW => 'SW';

  @override
  String get windDirectionW => 'W';

  @override
  String get windDirectionNW => 'NW';

  @override
  String get conditionClear => 'Clear';

  @override
  String get conditionPartlyCloudy => 'Partly cloudy';

  @override
  String get conditionCloudy => 'Cloudy';

  @override
  String get conditionFog => 'Fog';

  @override
  String get conditionDrizzle => 'Drizzle';

  @override
  String get conditionRain => 'Rain';

  @override
  String get conditionFreezingRain => 'Freezing rain';

  @override
  String get conditionSnow => 'Snow';

  @override
  String get conditionShowers => 'Showers';

  @override
  String get conditionThunderstorm => 'Thunderstorm';

  @override
  String get conditionUnknown => 'Unknown';

  @override
  String get detailWind => 'Wind';

  @override
  String get detailHumidity => 'Humidity';

  @override
  String get detailUv => 'UV index';

  @override
  String get detailSunrise => 'Sunrise';

  @override
  String get detailSunset => 'Sunset';

  @override
  String get detailPrecipitation => 'Precipitation';

  @override
  String get uvLow => 'Low';

  @override
  String get uvModerate => 'Moderate';

  @override
  String get uvHigh => 'High';

  @override
  String get uvVeryHigh => 'Very high';

  @override
  String get uvExtreme => 'Extreme';

  @override
  String get hourlyForecastTitle => 'Hourly forecast';

  @override
  String hourlyForecastSemantics(
    int hours,
    String low,
    String high,
    String precipitation,
  ) {
    return 'Next $hours hours: between $low and $high, up to $precipitation chance of precipitation.';
  }

  @override
  String get dailyForecastTitle => 'Daily forecast';
}
