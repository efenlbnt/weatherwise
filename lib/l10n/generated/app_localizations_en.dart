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
  String unitMph(String value) {
    return '$value mph';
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

  @override
  String get outfitTitle => 'What to wear today?';

  @override
  String get outfitShowDetails => 'Show details';

  @override
  String get outfitCategoryTop => 'Top';

  @override
  String get outfitCategoryBottom => 'Bottom';

  @override
  String get outfitCategoryOuterwear => 'Outerwear';

  @override
  String get outfitCategoryFootwear => 'Footwear';

  @override
  String get outfitCategoryAccessories => 'Accessories';

  @override
  String get outfitReasonsTitle => 'Why?';

  @override
  String get outfitSensitivityTitle => 'How do you feel the temperature?';

  @override
  String get outfitSensitivityFeelsCold => 'I get cold';

  @override
  String get outfitSensitivityNeutral => 'Normal';

  @override
  String get outfitSensitivityFeelsWarm => 'I run warm';

  @override
  String get outfitItemTShirt => 'T-shirt';

  @override
  String get outfitItemLongSleeve => 'Long-sleeve top';

  @override
  String get outfitItemSweater => 'Sweater';

  @override
  String get outfitItemShorts => 'Shorts';

  @override
  String get outfitItemTrousers => 'Trousers';

  @override
  String get outfitItemThermalTrousers => 'Thermal trousers';

  @override
  String get outfitItemLightJacket => 'Light jacket';

  @override
  String get outfitItemRaincoat => 'Raincoat';

  @override
  String get outfitItemCoat => 'Coat';

  @override
  String get outfitItemWinterCoat => 'Winter coat';

  @override
  String get outfitItemSandals => 'Sandals';

  @override
  String get outfitItemSneakers => 'Sneakers';

  @override
  String get outfitItemBoots => 'Boots';

  @override
  String get outfitItemUmbrella => 'Umbrella';

  @override
  String get outfitItemSunglasses => 'Sunglasses';

  @override
  String get outfitItemSunscreen => 'Sunscreen';

  @override
  String get outfitItemSunHat => 'Sun hat';

  @override
  String get outfitItemBeanie => 'Beanie';

  @override
  String get outfitItemScarf => 'Scarf';

  @override
  String get outfitItemGloves => 'Gloves';

  @override
  String outfitReasonSnowAt(String percent, String time) {
    return '$percent chance of snow around $time — wear boots';
  }

  @override
  String outfitReasonSnow(String percent) {
    return '$percent chance of snow today — wear boots';
  }

  @override
  String outfitReasonRainAt(String percent, String time) {
    return '$percent chance of rain around $time — take an umbrella';
  }

  @override
  String outfitReasonRain(String percent) {
    return '$percent chance of rain today — take an umbrella';
  }

  @override
  String outfitReasonFreezing(String temperature) {
    return 'Feels like $temperature — bundle up';
  }

  @override
  String outfitReasonHot(String temperature) {
    return 'Feels like $temperature — dress as lightly as you can';
  }

  @override
  String outfitReasonWindy(String speed) {
    return 'Wind $speed — it will feel cooler';
  }

  @override
  String outfitReasonHighUv(String index) {
    return 'UV $index — put on sunscreen';
  }

  @override
  String outfitReasonBigTemperatureSwing(String low, String high) {
    return '$low to $high today — dress in layers';
  }

  @override
  String outfitReasonCold(String temperature) {
    return 'Feels like $temperature — dress warmly';
  }

  @override
  String outfitReasonCool(String temperature) {
    return 'Feels like $temperature — bring a light layer';
  }

  @override
  String outfitReasonMild(String temperature) {
    return 'Feels like $temperature — comfortable weather';
  }

  @override
  String outfitReasonWarm(String temperature) {
    return 'Feels like $temperature — dress lightly';
  }

  @override
  String get outfitReasonFeelsColdPreference =>
      'A bit warmer than usual, as you prefer';

  @override
  String get outfitReasonFeelsWarmPreference =>
      'A bit lighter than usual, as you prefer';

  @override
  String get lastUpdatedJustNow => 'Last updated: just now';

  @override
  String lastUpdatedMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '$count minute ago',
    );
    return 'Last updated: $_temp0';
  }

  @override
  String lastUpdatedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '$count hour ago',
    );
    return 'Last updated: $_temp0';
  }

  @override
  String lastUpdatedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '$count day ago',
    );
    return 'Last updated: $_temp0';
  }

  @override
  String lastUpdatedOffline(String lastUpdated) {
    return '$lastUpdated · offline';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionUnits => 'Units';

  @override
  String get settingsTemperatureUnit => 'Temperature';

  @override
  String get settingsUnitCelsius => 'Celsius (°C)';

  @override
  String get settingsUnitFahrenheit => 'Fahrenheit (°F)';

  @override
  String get settingsWindSpeedUnit => 'Wind speed';

  @override
  String get settingsUnitKmh => 'Kilometers per hour (km/h)';

  @override
  String get settingsUnitMph => 'Miles per hour (mph)';

  @override
  String get settingsSectionAppearance => 'Appearance';

  @override
  String get settingsThemeTitle => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsSectionLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'System language';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageTurkish => 'Türkçe';

  @override
  String get settingsSectionOutfit => 'Outfit suggestion';

  @override
  String get settingsOutfitHint =>
      'Shifts the suggestion towards warmer or lighter clothes.';

  @override
  String get settingsSectionAbout => 'About';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsSourceCode => 'Source code';

  @override
  String get settingsDataSourceTitle => 'Weather data';

  @override
  String get settingsDataSourceAttribution => 'Weather data by Open-Meteo.com';

  @override
  String get settingsDataSourceLicense =>
      'Open-Meteo data is licensed under CC BY 4.0.';
}
