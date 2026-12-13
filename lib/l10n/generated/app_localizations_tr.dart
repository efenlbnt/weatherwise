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

  @override
  String get homeLocatingBody => 'İstersen kendin de bir şehir ekleyebilirsin.';

  @override
  String homePageIndicator(int current, int total) {
    return 'Konum $current / $total';
  }

  @override
  String homePageIndicatorShow(String name) {
    return 'Göster: $name';
  }

  @override
  String get homeRefresh => 'Yenile';

  @override
  String get errorServer =>
      'Hava durumu servisi yanıt vermiyor. Lütfen daha sonra tekrar dene.';

  @override
  String get weatherErrorTitle => 'Hava durumu yüklenemedi';

  @override
  String get weatherLoading => 'Hava durumu yükleniyor…';

  @override
  String get weatherToday => 'Bugün';

  @override
  String weatherFeelsLike(String temperature) {
    return 'Hissedilen $temperature';
  }

  @override
  String weatherHighLow(String high, String low) {
    return 'Y: $high  D: $low';
  }

  @override
  String weatherHighLowSemantics(String high, String low) {
    return 'En yüksek $high, en düşük $low';
  }

  @override
  String weatherPrecipitationChance(String percent) {
    return 'Yağış olasılığı $percent';
  }

  @override
  String unitKmh(String value) {
    return '$value km/sa';
  }

  @override
  String unitMph(String value) {
    return '$value mil/sa';
  }

  @override
  String unitMm(String value) {
    return '$value mm';
  }

  @override
  String get valueUnavailable => '–';

  @override
  String get windDirectionN => 'K';

  @override
  String get windDirectionNE => 'KD';

  @override
  String get windDirectionE => 'D';

  @override
  String get windDirectionSE => 'GD';

  @override
  String get windDirectionS => 'G';

  @override
  String get windDirectionSW => 'GB';

  @override
  String get windDirectionW => 'B';

  @override
  String get windDirectionNW => 'KB';

  @override
  String get conditionClear => 'Açık';

  @override
  String get conditionPartlyCloudy => 'Parçalı bulutlu';

  @override
  String get conditionCloudy => 'Bulutlu';

  @override
  String get conditionFog => 'Sisli';

  @override
  String get conditionDrizzle => 'Çiseleme';

  @override
  String get conditionRain => 'Yağmurlu';

  @override
  String get conditionFreezingRain => 'Dondurucu yağmur';

  @override
  String get conditionSnow => 'Karlı';

  @override
  String get conditionShowers => 'Sağanak yağış';

  @override
  String get conditionThunderstorm => 'Gök gürültülü fırtına';

  @override
  String get conditionUnknown => 'Bilinmiyor';

  @override
  String get detailWind => 'Rüzgar';

  @override
  String get detailHumidity => 'Nem';

  @override
  String get detailUv => 'UV indeksi';

  @override
  String get detailSunrise => 'Gün doğumu';

  @override
  String get detailSunset => 'Gün batımı';

  @override
  String get detailPrecipitation => 'Yağış';

  @override
  String get uvLow => 'Düşük';

  @override
  String get uvModerate => 'Orta';

  @override
  String get uvHigh => 'Yüksek';

  @override
  String get uvVeryHigh => 'Çok yüksek';

  @override
  String get uvExtreme => 'Aşırı';

  @override
  String get hourlyForecastTitle => 'Saatlik tahmin';

  @override
  String hourlyForecastSemantics(
    int hours,
    String low,
    String high,
    String precipitation,
  ) {
    return 'Önümüzdeki $hours saat: $low ile $high arası, yağış olasılığı en fazla $precipitation.';
  }

  @override
  String get dailyForecastTitle => 'Günlük tahmin';

  @override
  String get outfitTitle => 'Bugün ne giymeli?';

  @override
  String get outfitShowDetails => 'Ayrıntıları göster';

  @override
  String get outfitCategoryTop => 'Üst';

  @override
  String get outfitCategoryBottom => 'Alt';

  @override
  String get outfitCategoryOuterwear => 'Dış giyim';

  @override
  String get outfitCategoryFootwear => 'Ayakkabı';

  @override
  String get outfitCategoryAccessories => 'Aksesuarlar';

  @override
  String get outfitReasonsTitle => 'Neden?';

  @override
  String get outfitSensitivityTitle => 'Sıcaklık hassasiyetin';

  @override
  String get outfitSensitivityFeelsCold => 'Çabuk üşürüm';

  @override
  String get outfitSensitivityNeutral => 'Normal';

  @override
  String get outfitSensitivityFeelsWarm => 'Çabuk ısınırım';

  @override
  String get outfitItemTShirt => 'Tişört';

  @override
  String get outfitItemLongSleeve => 'Uzun kollu üst';

  @override
  String get outfitItemSweater => 'Kazak';

  @override
  String get outfitItemShorts => 'Şort';

  @override
  String get outfitItemTrousers => 'Pantolon';

  @override
  String get outfitItemThermalTrousers => 'Termal pantolon';

  @override
  String get outfitItemLightJacket => 'İnce ceket';

  @override
  String get outfitItemRaincoat => 'Yağmurluk';

  @override
  String get outfitItemCoat => 'Mont';

  @override
  String get outfitItemWinterCoat => 'Kalın mont';

  @override
  String get outfitItemSandals => 'Sandalet';

  @override
  String get outfitItemSneakers => 'Spor ayakkabı';

  @override
  String get outfitItemBoots => 'Bot';

  @override
  String get outfitItemUmbrella => 'Şemsiye';

  @override
  String get outfitItemSunglasses => 'Güneş gözlüğü';

  @override
  String get outfitItemSunscreen => 'Güneş kremi';

  @override
  String get outfitItemSunHat => 'Şapka';

  @override
  String get outfitItemBeanie => 'Bere';

  @override
  String get outfitItemScarf => 'Atkı';

  @override
  String get outfitItemGloves => 'Eldiven';

  @override
  String outfitReasonSnowAt(String percent, String time) {
    return 'Saat $time civarında $percent kar ihtimali — bot giy';
  }

  @override
  String outfitReasonSnow(String percent) {
    return 'Bugün $percent kar ihtimali — bot giy';
  }

  @override
  String outfitReasonRainAt(String percent, String time) {
    return 'Saat $time civarında $percent yağmur ihtimali — şemsiye al';
  }

  @override
  String outfitReasonRain(String percent) {
    return 'Bugün $percent yağmur ihtimali — şemsiye al';
  }

  @override
  String outfitReasonFreezing(String temperature) {
    return 'Hissedilen $temperature — sıkı giyin';
  }

  @override
  String outfitReasonHot(String temperature) {
    return 'Hissedilen $temperature — olabildiğince ince giyin';
  }

  @override
  String outfitReasonWindy(String speed) {
    return 'Rüzgar $speed — daha serin hissedilir';
  }

  @override
  String outfitReasonHighUv(String index) {
    return 'UV $index — güneş kremi sür';
  }

  @override
  String outfitReasonBigTemperatureSwing(String low, String high) {
    return 'Gün içinde $low – $high — kat kat giyin';
  }

  @override
  String outfitReasonCold(String temperature) {
    return 'Hissedilen $temperature — kalın giyin';
  }

  @override
  String outfitReasonCool(String temperature) {
    return 'Hissedilen $temperature — üstüne ince bir şey al';
  }

  @override
  String outfitReasonMild(String temperature) {
    return 'Hissedilen $temperature — rahat bir hava';
  }

  @override
  String outfitReasonWarm(String temperature) {
    return 'Hissedilen $temperature — ince giyin';
  }

  @override
  String get outfitReasonFeelsColdPreference =>
      'Tercihine göre biraz daha kalın önerdik';

  @override
  String get outfitReasonFeelsWarmPreference =>
      'Tercihine göre biraz daha ince önerdik';

  @override
  String get lastUpdatedJustNow => 'Son güncelleme: az önce';

  @override
  String lastUpdatedMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dakika önce',
      one: '$count dakika önce',
    );
    return 'Son güncelleme: $_temp0';
  }

  @override
  String lastUpdatedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saat önce',
      one: '$count saat önce',
    );
    return 'Son güncelleme: $_temp0';
  }

  @override
  String lastUpdatedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün önce',
      one: '$count gün önce',
    );
    return 'Son güncelleme: $_temp0';
  }

  @override
  String lastUpdatedOffline(String lastUpdated) {
    return '$lastUpdated · çevrimdışı';
  }

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsSectionUnits => 'Birimler';

  @override
  String get settingsTemperatureUnit => 'Sıcaklık';

  @override
  String get settingsUnitCelsius => 'Santigrat (°C)';

  @override
  String get settingsUnitFahrenheit => 'Fahrenheit (°F)';

  @override
  String get settingsWindSpeedUnit => 'Rüzgar hızı';

  @override
  String get settingsUnitKmh => 'Kilometre/saat (km/sa)';

  @override
  String get settingsUnitMph => 'Mil/saat (mil/sa)';

  @override
  String get settingsSectionAppearance => 'Görünüm';

  @override
  String get settingsThemeTitle => 'Tema';

  @override
  String get settingsThemeSystem => 'Sistem';

  @override
  String get settingsThemeLight => 'Açık';

  @override
  String get settingsThemeDark => 'Koyu';

  @override
  String get settingsSectionLanguage => 'Dil';

  @override
  String get settingsLanguageSystem => 'Sistem dili';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageTurkish => 'Türkçe';

  @override
  String get settingsSectionOutfit => 'Kıyafet önerisi';

  @override
  String get settingsOutfitHint =>
      'Öneriyi daha sıcak ya da daha hafif kıyafetlere doğru kaydırır.';

  @override
  String get settingsSectionAbout => 'Hakkında';

  @override
  String settingsVersion(String version) {
    return 'Sürüm $version';
  }

  @override
  String get settingsSourceCode => 'Kaynak kod';

  @override
  String get settingsDataSourceTitle => 'Hava durumu verisi';

  @override
  String get settingsDataSourceAttribution =>
      'Hava durumu verileri Open-Meteo.com tarafından sağlanır';

  @override
  String get settingsDataSourceLicense =>
      'Open-Meteo verileri CC BY 4.0 lisansıyla sunulur.';
}
