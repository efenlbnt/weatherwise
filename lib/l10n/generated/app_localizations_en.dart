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
}
