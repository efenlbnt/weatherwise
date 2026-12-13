import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'WeatherWise'**
  String get appTitle;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @citySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search for a city'**
  String get citySearchHint;

  /// No description provided for @citySearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get citySearchClear;

  /// No description provided for @citySearchPrompt.
  ///
  /// In en, this message translates to:
  /// **'Type a city name to find it'**
  String get citySearchPrompt;

  /// No description provided for @citySearchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No cities found for “{query}”'**
  String citySearchNoResults(String query);

  /// No description provided for @citySearchErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t search for cities'**
  String get citySearchErrorTitle;

  /// No description provided for @citySearchAdd.
  ///
  /// In en, this message translates to:
  /// **'Add {name}'**
  String citySearchAdd(String name);

  /// No description provided for @citySearchAlreadySaved.
  ///
  /// In en, this message translates to:
  /// **'{name} is already saved'**
  String citySearchAlreadySaved(String name);

  /// No description provided for @savedLocationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No cities yet'**
  String get savedLocationsEmptyTitle;

  /// No description provided for @savedLocationsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Search for a city and add it to see it here.'**
  String get savedLocationsEmptyBody;

  /// No description provided for @savedLocationsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String savedLocationsRemove(String name);

  /// No description provided for @savedLocationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Cities'**
  String get savedLocationsTitle;

  /// No description provided for @savedLocationsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add city'**
  String get savedLocationsAdd;

  /// No description provided for @savedLocationsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your cities'**
  String get savedLocationsErrorTitle;

  /// No description provided for @currentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get currentLocation;

  /// No description provided for @currentLocationLoading.
  ///
  /// In en, this message translates to:
  /// **'Finding your location…'**
  String get currentLocationLoading;

  /// No description provided for @currentLocationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location access isn\'t allowed'**
  String get currentLocationPermissionDenied;

  /// No description provided for @currentLocationServiceDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location services are turned off'**
  String get currentLocationServiceDisabled;

  /// No description provided for @currentLocationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get your location'**
  String get currentLocationUnavailable;

  /// No description provided for @citySearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a city'**
  String get citySearchTitle;

  /// No description provided for @citySearchAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added'**
  String citySearchAdded(String name);

  /// No description provided for @homeNoLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'No location yet'**
  String get homeNoLocationTitle;

  /// No description provided for @homeNoLocationBody.
  ///
  /// In en, this message translates to:
  /// **'Add a city to see its weather.'**
  String get homeNoLocationBody;

  /// No description provided for @homeLocatingBody.
  ///
  /// In en, this message translates to:
  /// **'You can also add a city yourself.'**
  String get homeLocatingBody;

  /// No description provided for @homePageIndicator.
  ///
  /// In en, this message translates to:
  /// **'Location {current} of {total}'**
  String homePageIndicator(int current, int total);

  /// No description provided for @homePageIndicatorShow.
  ///
  /// In en, this message translates to:
  /// **'Show {name}'**
  String homePageIndicatorShow(String name);

  /// No description provided for @homeRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get homeRefresh;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'The weather service isn\'t responding. Please try again later.'**
  String get errorServer;

  /// No description provided for @weatherErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the weather'**
  String get weatherErrorTitle;

  /// No description provided for @weatherLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading weather…'**
  String get weatherLoading;

  /// No description provided for @weatherToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get weatherToday;

  /// No description provided for @weatherFeelsLike.
  ///
  /// In en, this message translates to:
  /// **'Feels like {temperature}'**
  String weatherFeelsLike(String temperature);

  /// No description provided for @weatherHighLow.
  ///
  /// In en, this message translates to:
  /// **'H: {high}  L: {low}'**
  String weatherHighLow(String high, String low);

  /// No description provided for @weatherHighLowSemantics.
  ///
  /// In en, this message translates to:
  /// **'High {high}, low {low}'**
  String weatherHighLowSemantics(String high, String low);

  /// No description provided for @weatherPrecipitationChance.
  ///
  /// In en, this message translates to:
  /// **'{percent} chance of precipitation'**
  String weatherPrecipitationChance(String percent);

  /// No description provided for @unitKmh.
  ///
  /// In en, this message translates to:
  /// **'{value} km/h'**
  String unitKmh(String value);

  /// No description provided for @unitMph.
  ///
  /// In en, this message translates to:
  /// **'{value} mph'**
  String unitMph(String value);

  /// No description provided for @unitMm.
  ///
  /// In en, this message translates to:
  /// **'{value} mm'**
  String unitMm(String value);

  /// No description provided for @valueUnavailable.
  ///
  /// In en, this message translates to:
  /// **'–'**
  String get valueUnavailable;

  /// No description provided for @windDirectionN.
  ///
  /// In en, this message translates to:
  /// **'N'**
  String get windDirectionN;

  /// No description provided for @windDirectionNE.
  ///
  /// In en, this message translates to:
  /// **'NE'**
  String get windDirectionNE;

  /// No description provided for @windDirectionE.
  ///
  /// In en, this message translates to:
  /// **'E'**
  String get windDirectionE;

  /// No description provided for @windDirectionSE.
  ///
  /// In en, this message translates to:
  /// **'SE'**
  String get windDirectionSE;

  /// No description provided for @windDirectionS.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get windDirectionS;

  /// No description provided for @windDirectionSW.
  ///
  /// In en, this message translates to:
  /// **'SW'**
  String get windDirectionSW;

  /// No description provided for @windDirectionW.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get windDirectionW;

  /// No description provided for @windDirectionNW.
  ///
  /// In en, this message translates to:
  /// **'NW'**
  String get windDirectionNW;

  /// No description provided for @conditionClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get conditionClear;

  /// No description provided for @conditionPartlyCloudy.
  ///
  /// In en, this message translates to:
  /// **'Partly cloudy'**
  String get conditionPartlyCloudy;

  /// No description provided for @conditionCloudy.
  ///
  /// In en, this message translates to:
  /// **'Cloudy'**
  String get conditionCloudy;

  /// No description provided for @conditionFog.
  ///
  /// In en, this message translates to:
  /// **'Fog'**
  String get conditionFog;

  /// No description provided for @conditionDrizzle.
  ///
  /// In en, this message translates to:
  /// **'Drizzle'**
  String get conditionDrizzle;

  /// No description provided for @conditionRain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get conditionRain;

  /// No description provided for @conditionFreezingRain.
  ///
  /// In en, this message translates to:
  /// **'Freezing rain'**
  String get conditionFreezingRain;

  /// No description provided for @conditionSnow.
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get conditionSnow;

  /// No description provided for @conditionShowers.
  ///
  /// In en, this message translates to:
  /// **'Showers'**
  String get conditionShowers;

  /// No description provided for @conditionThunderstorm.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm'**
  String get conditionThunderstorm;

  /// No description provided for @conditionUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get conditionUnknown;

  /// No description provided for @detailWind.
  ///
  /// In en, this message translates to:
  /// **'Wind'**
  String get detailWind;

  /// No description provided for @detailHumidity.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get detailHumidity;

  /// No description provided for @detailUv.
  ///
  /// In en, this message translates to:
  /// **'UV index'**
  String get detailUv;

  /// No description provided for @detailSunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get detailSunrise;

  /// No description provided for @detailSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get detailSunset;

  /// No description provided for @detailPrecipitation.
  ///
  /// In en, this message translates to:
  /// **'Precipitation'**
  String get detailPrecipitation;

  /// No description provided for @uvLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get uvLow;

  /// No description provided for @uvModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get uvModerate;

  /// No description provided for @uvHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get uvHigh;

  /// No description provided for @uvVeryHigh.
  ///
  /// In en, this message translates to:
  /// **'Very high'**
  String get uvVeryHigh;

  /// No description provided for @uvExtreme.
  ///
  /// In en, this message translates to:
  /// **'Extreme'**
  String get uvExtreme;

  /// No description provided for @hourlyForecastTitle.
  ///
  /// In en, this message translates to:
  /// **'Hourly forecast'**
  String get hourlyForecastTitle;

  /// No description provided for @hourlyForecastSemantics.
  ///
  /// In en, this message translates to:
  /// **'Next {hours} hours: between {low} and {high}, up to {precipitation} chance of precipitation.'**
  String hourlyForecastSemantics(
    int hours,
    String low,
    String high,
    String precipitation,
  );

  /// No description provided for @dailyForecastTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily forecast'**
  String get dailyForecastTitle;

  /// No description provided for @outfitTitle.
  ///
  /// In en, this message translates to:
  /// **'What to wear today?'**
  String get outfitTitle;

  /// No description provided for @outfitShowDetails.
  ///
  /// In en, this message translates to:
  /// **'Show details'**
  String get outfitShowDetails;

  /// No description provided for @outfitCategoryTop.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get outfitCategoryTop;

  /// No description provided for @outfitCategoryBottom.
  ///
  /// In en, this message translates to:
  /// **'Bottom'**
  String get outfitCategoryBottom;

  /// No description provided for @outfitCategoryOuterwear.
  ///
  /// In en, this message translates to:
  /// **'Outerwear'**
  String get outfitCategoryOuterwear;

  /// No description provided for @outfitCategoryFootwear.
  ///
  /// In en, this message translates to:
  /// **'Footwear'**
  String get outfitCategoryFootwear;

  /// No description provided for @outfitCategoryAccessories.
  ///
  /// In en, this message translates to:
  /// **'Accessories'**
  String get outfitCategoryAccessories;

  /// No description provided for @outfitReasonsTitle.
  ///
  /// In en, this message translates to:
  /// **'Why?'**
  String get outfitReasonsTitle;

  /// No description provided for @outfitSensitivityTitle.
  ///
  /// In en, this message translates to:
  /// **'How do you feel the temperature?'**
  String get outfitSensitivityTitle;

  /// No description provided for @outfitSensitivityFeelsCold.
  ///
  /// In en, this message translates to:
  /// **'I get cold'**
  String get outfitSensitivityFeelsCold;

  /// No description provided for @outfitSensitivityNeutral.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get outfitSensitivityNeutral;

  /// No description provided for @outfitSensitivityFeelsWarm.
  ///
  /// In en, this message translates to:
  /// **'I run warm'**
  String get outfitSensitivityFeelsWarm;

  /// No description provided for @outfitItemTShirt.
  ///
  /// In en, this message translates to:
  /// **'T-shirt'**
  String get outfitItemTShirt;

  /// No description provided for @outfitItemLongSleeve.
  ///
  /// In en, this message translates to:
  /// **'Long-sleeve top'**
  String get outfitItemLongSleeve;

  /// No description provided for @outfitItemSweater.
  ///
  /// In en, this message translates to:
  /// **'Sweater'**
  String get outfitItemSweater;

  /// No description provided for @outfitItemShorts.
  ///
  /// In en, this message translates to:
  /// **'Shorts'**
  String get outfitItemShorts;

  /// No description provided for @outfitItemTrousers.
  ///
  /// In en, this message translates to:
  /// **'Trousers'**
  String get outfitItemTrousers;

  /// No description provided for @outfitItemThermalTrousers.
  ///
  /// In en, this message translates to:
  /// **'Thermal trousers'**
  String get outfitItemThermalTrousers;

  /// No description provided for @outfitItemLightJacket.
  ///
  /// In en, this message translates to:
  /// **'Light jacket'**
  String get outfitItemLightJacket;

  /// No description provided for @outfitItemRaincoat.
  ///
  /// In en, this message translates to:
  /// **'Raincoat'**
  String get outfitItemRaincoat;

  /// No description provided for @outfitItemCoat.
  ///
  /// In en, this message translates to:
  /// **'Coat'**
  String get outfitItemCoat;

  /// No description provided for @outfitItemWinterCoat.
  ///
  /// In en, this message translates to:
  /// **'Winter coat'**
  String get outfitItemWinterCoat;

  /// No description provided for @outfitItemSandals.
  ///
  /// In en, this message translates to:
  /// **'Sandals'**
  String get outfitItemSandals;

  /// No description provided for @outfitItemSneakers.
  ///
  /// In en, this message translates to:
  /// **'Sneakers'**
  String get outfitItemSneakers;

  /// No description provided for @outfitItemBoots.
  ///
  /// In en, this message translates to:
  /// **'Boots'**
  String get outfitItemBoots;

  /// No description provided for @outfitItemUmbrella.
  ///
  /// In en, this message translates to:
  /// **'Umbrella'**
  String get outfitItemUmbrella;

  /// No description provided for @outfitItemSunglasses.
  ///
  /// In en, this message translates to:
  /// **'Sunglasses'**
  String get outfitItemSunglasses;

  /// No description provided for @outfitItemSunscreen.
  ///
  /// In en, this message translates to:
  /// **'Sunscreen'**
  String get outfitItemSunscreen;

  /// No description provided for @outfitItemSunHat.
  ///
  /// In en, this message translates to:
  /// **'Sun hat'**
  String get outfitItemSunHat;

  /// No description provided for @outfitItemBeanie.
  ///
  /// In en, this message translates to:
  /// **'Beanie'**
  String get outfitItemBeanie;

  /// No description provided for @outfitItemScarf.
  ///
  /// In en, this message translates to:
  /// **'Scarf'**
  String get outfitItemScarf;

  /// No description provided for @outfitItemGloves.
  ///
  /// In en, this message translates to:
  /// **'Gloves'**
  String get outfitItemGloves;

  /// No description provided for @outfitReasonSnowAt.
  ///
  /// In en, this message translates to:
  /// **'{percent} chance of snow around {time} — wear boots'**
  String outfitReasonSnowAt(String percent, String time);

  /// No description provided for @outfitReasonSnow.
  ///
  /// In en, this message translates to:
  /// **'{percent} chance of snow today — wear boots'**
  String outfitReasonSnow(String percent);

  /// No description provided for @outfitReasonRainAt.
  ///
  /// In en, this message translates to:
  /// **'{percent} chance of rain around {time} — take an umbrella'**
  String outfitReasonRainAt(String percent, String time);

  /// No description provided for @outfitReasonRain.
  ///
  /// In en, this message translates to:
  /// **'{percent} chance of rain today — take an umbrella'**
  String outfitReasonRain(String percent);

  /// No description provided for @outfitReasonFreezing.
  ///
  /// In en, this message translates to:
  /// **'Feels like {temperature} — bundle up'**
  String outfitReasonFreezing(String temperature);

  /// No description provided for @outfitReasonHot.
  ///
  /// In en, this message translates to:
  /// **'Feels like {temperature} — dress as lightly as you can'**
  String outfitReasonHot(String temperature);

  /// No description provided for @outfitReasonWindy.
  ///
  /// In en, this message translates to:
  /// **'Wind {speed} — it will feel cooler'**
  String outfitReasonWindy(String speed);

  /// No description provided for @outfitReasonHighUv.
  ///
  /// In en, this message translates to:
  /// **'UV {index} — put on sunscreen'**
  String outfitReasonHighUv(String index);

  /// No description provided for @outfitReasonBigTemperatureSwing.
  ///
  /// In en, this message translates to:
  /// **'{low} to {high} today — dress in layers'**
  String outfitReasonBigTemperatureSwing(String low, String high);

  /// No description provided for @outfitReasonCold.
  ///
  /// In en, this message translates to:
  /// **'Feels like {temperature} — dress warmly'**
  String outfitReasonCold(String temperature);

  /// No description provided for @outfitReasonCool.
  ///
  /// In en, this message translates to:
  /// **'Feels like {temperature} — bring a light layer'**
  String outfitReasonCool(String temperature);

  /// No description provided for @outfitReasonMild.
  ///
  /// In en, this message translates to:
  /// **'Feels like {temperature} — comfortable weather'**
  String outfitReasonMild(String temperature);

  /// No description provided for @outfitReasonWarm.
  ///
  /// In en, this message translates to:
  /// **'Feels like {temperature} — dress lightly'**
  String outfitReasonWarm(String temperature);

  /// No description provided for @outfitReasonFeelsColdPreference.
  ///
  /// In en, this message translates to:
  /// **'A bit warmer than usual, as you prefer'**
  String get outfitReasonFeelsColdPreference;

  /// No description provided for @outfitReasonFeelsWarmPreference.
  ///
  /// In en, this message translates to:
  /// **'A bit lighter than usual, as you prefer'**
  String get outfitReasonFeelsWarmPreference;

  /// No description provided for @lastUpdatedJustNow.
  ///
  /// In en, this message translates to:
  /// **'Last updated: just now'**
  String get lastUpdatedJustNow;

  /// No description provided for @lastUpdatedMinutes.
  ///
  /// In en, this message translates to:
  /// **'Last updated: {count, plural, one{{count} minute ago} other{{count} minutes ago}}'**
  String lastUpdatedMinutes(int count);

  /// No description provided for @lastUpdatedHours.
  ///
  /// In en, this message translates to:
  /// **'Last updated: {count, plural, one{{count} hour ago} other{{count} hours ago}}'**
  String lastUpdatedHours(int count);

  /// No description provided for @lastUpdatedDays.
  ///
  /// In en, this message translates to:
  /// **'Last updated: {count, plural, one{{count} day ago} other{{count} days ago}}'**
  String lastUpdatedDays(int count);

  /// No description provided for @lastUpdatedOffline.
  ///
  /// In en, this message translates to:
  /// **'{lastUpdated} · offline'**
  String lastUpdatedOffline(String lastUpdated);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSectionUnits.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get settingsSectionUnits;

  /// No description provided for @settingsTemperatureUnit.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get settingsTemperatureUnit;

  /// No description provided for @settingsUnitCelsius.
  ///
  /// In en, this message translates to:
  /// **'Celsius (°C)'**
  String get settingsUnitCelsius;

  /// No description provided for @settingsUnitFahrenheit.
  ///
  /// In en, this message translates to:
  /// **'Fahrenheit (°F)'**
  String get settingsUnitFahrenheit;

  /// No description provided for @settingsWindSpeedUnit.
  ///
  /// In en, this message translates to:
  /// **'Wind speed'**
  String get settingsWindSpeedUnit;

  /// No description provided for @settingsUnitKmh.
  ///
  /// In en, this message translates to:
  /// **'Kilometers per hour (km/h)'**
  String get settingsUnitKmh;

  /// No description provided for @settingsUnitMph.
  ///
  /// In en, this message translates to:
  /// **'Miles per hour (mph)'**
  String get settingsUnitMph;

  /// No description provided for @settingsSectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsSectionAppearance;

  /// No description provided for @settingsThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsThemeTitle;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsSectionLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsSectionLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System language'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguageTurkish.
  ///
  /// In en, this message translates to:
  /// **'Türkçe'**
  String get settingsLanguageTurkish;

  /// No description provided for @settingsSectionOutfit.
  ///
  /// In en, this message translates to:
  /// **'Outfit suggestion'**
  String get settingsSectionOutfit;

  /// No description provided for @settingsOutfitHint.
  ///
  /// In en, this message translates to:
  /// **'Shifts the suggestion towards warmer or lighter clothes.'**
  String get settingsOutfitHint;

  /// No description provided for @settingsSectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsSectionAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// No description provided for @settingsSourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get settingsSourceCode;

  /// No description provided for @settingsDataSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Weather data'**
  String get settingsDataSourceTitle;

  /// No description provided for @settingsDataSourceAttribution.
  ///
  /// In en, this message translates to:
  /// **'Weather data by Open-Meteo.com'**
  String get settingsDataSourceAttribution;

  /// No description provided for @settingsDataSourceLicense.
  ///
  /// In en, this message translates to:
  /// **'Open-Meteo data is licensed under CC BY 4.0.'**
  String get settingsDataSourceLicense;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
