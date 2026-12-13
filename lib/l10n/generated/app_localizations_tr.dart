// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'WeatherWise';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get errorNetwork => 'İnternet bağlantını kontrol edip tekrar dene.';

  @override
  String get errorGeneric => 'Bir şeyler ters gitti. Lütfen tekrar dene.';

  @override
  String get citySearchHint => 'Şehir ara';

  @override
  String get citySearchClear => 'Aramayı temizle';

  @override
  String get citySearchPrompt => 'Bulmak için bir şehir adı yaz';

  @override
  String citySearchNoResults(String query) {
    return '“$query” için şehir bulunamadı';
  }

  @override
  String get citySearchErrorTitle => 'Şehirler aranamadı';

  @override
  String citySearchAdd(String name) {
    return '$name şehrini ekle';
  }

  @override
  String citySearchAlreadySaved(String name) {
    return '$name zaten kayıtlı';
  }

  @override
  String get savedLocationsEmptyTitle => 'Henüz şehir yok';

  @override
  String get savedLocationsEmptyBody =>
      'Bir şehir arayıp ekleyince burada görünür.';

  @override
  String savedLocationsRemove(String name) {
    return '$name şehrini kaldır';
  }

  @override
  String get savedLocationsTitle => 'Şehirler';

  @override
  String get savedLocationsAdd => 'Şehir ekle';

  @override
  String get savedLocationsErrorTitle => 'Şehirlerin yüklenemedi';

  @override
  String get currentLocation => 'Mevcut konum';

  @override
  String get currentLocationLoading => 'Konumun bulunuyor…';

  @override
  String get currentLocationPermissionDenied =>
      'Konum erişimine izin verilmedi';

  @override
  String get currentLocationServiceDisabled => 'Konum servisleri kapalı';

  @override
  String get currentLocationUnavailable => 'Konumun alınamadı';

  @override
  String get citySearchTitle => 'Şehir ekle';

  @override
  String citySearchAdded(String name) {
    return '$name eklendi';
  }

  @override
  String get homeNoLocationTitle => 'Henüz konum yok';

  @override
  String get homeNoLocationBody => 'Hava durumunu görmek için bir şehir ekle.';
}
