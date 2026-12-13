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
