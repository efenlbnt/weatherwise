# WeatherWise — İlerleme

Durumlar: ⏳ Bekliyor · 🚧 Devam ediyor · ✅ Tamamlandı · ⏸️ Ertelendi

| # | Adım | Durum | Tarih | Not |
|---|---|---|---|---|
| 01 | Proje iskeleti ve CI | ✅ Tamamlandı | 2026-12-13 | Web + Android debug derlemesi doğrulandı; iOS derlemesi doğrulanmadı (CocoaPods yok) |
| 02 | Veri katmanı (Open-Meteo) | ✅ Tamamlandı | 2026-12-13 | 97 test, hepsi ağsız; gerçek API ile uçtan uca doğrulandı |
| 03 | Konum ve şehir yönetimi | ✅ Tamamlandı | 2026-12-13 | 190 test. Web'de arama/ekleme elle doğrulandı; izin VERİLMİŞ tarayıcı konumu ve gerçek cihaz denemesi doğrulanmadı |
| 04 | Ana ekran: güncel, saatlik, 7 günlük | ✅ Tamamlandı | 2026-12-13 | 358 test. Web'de telefon + geniş ekran elle doğrulandı; ekran görüntüleri `docs/media/` (adım 07'de yenilenecek). Tablet boyutu yalnız widget testiyle doğrulandı |
| 05 | Kıyafet öneri motoru | ✅ Tamamlandı | 2026-12-13 | 506 test; motor domain'i satır kapsamı %100. Kart + detay sheet'i web'de elle doğrulandı. Web'de emoji fontu ilk açılışta geç yükleniyor (adım 07'de paketlenmiş ikonlarla çözülecek) |
| 06 | Önbellek ve offline mod | ✅ Tamamlandı | 2026-12-13 | 572 test (gerçek önbellekle iki oturumlu offline akış testi dahil). Web'de önbellek (localStorage) elle doğrulandı; gerçek cihazda uçak modu ve tarayıcıda ağ kesintisi elle DENENMEDİ |
| 07 | Dinamik arka planlar ve animasyonlar | ✅ Tamamlandı | 2026-12-13 | 825 test (kontrast testleri + golden'lar). Web release'te açık gece elle doğrulandı; diğer koşullar golden ile. DOĞRULANMADI: profil modunda 60 fps (DevTools), gerçek cihazda durum çubuğu, tarayıcıda prefers-reduced-motion. Demo GIF alınmadı |
| 08 | Ayarlar ve yerelleştirme | ✅ Tamamlandı | 2026-12-13 | 934 test. Web'de ayarlar ekranı elle doğrulandı (°F/mph, Türkçe, kalıcılık, `/settings` derin bağlantı). Arka plan sekmesinde yüklenince zeminin gelmemesi adım 09'da çözüldü |
| 09 | Testler, web demo, APK ve README | 🚧 Devam ediyor | 2026-12-14 | Kod tarafı bitti: 967 test, kapsam %98,8 (CI eşiği %95 + outfit domain %100), deploy/release iş akışları, ikon + splash, final README + CHANGELOG. Canlı demo YAYINDA ve doğrulandı (https://efenlbnt.github.io/weatherwise/ — şehir arama, ekleme, hava durumu, arka plan). BEKLEYEN (kullanıcı): 4 imzalama secret'ı + `v1.0.0` etiketi → APK release (imzalı release henüz DOĞRULANMADI) |

## Alınan kararlar
<!-- Şef: önemli teknik kararları buraya tarihleriyle yaz (ör. "2026-12-01 — Grafik kütüphanesi olarak X seçildi, çünkü ...") -->
- 2026-12-13 — Org kimliği `com.efenlbnt`; Flutter 3.50.1 stable (CI aynı sürüme sabit).
- 2026-12-13 — Riverpod 3 (`flutter_riverpod` 3.5, `riverpod_generator` 4) kullanıldı; CLAUDE.md'deki "Riverpod 2" yerine güncel stable tercih edildi.
- 2026-12-13 — Üretilen `*.g.dart` / `*.freezed.dart` dosyaları commit'lenir; CI `build_runner` sonrası çalışma ağacının temiz olduğunu doğrular.
- 2026-12-13 — Flutter 3.50 şablonuna uyularak Material import'u `package:material_ui/material_ui.dart`; constructor'lar `const new({super.key});` sözdizimiyle (very_good_analysis 11).
- 2026-12-13 — Adımlar kullanıcı onayıyla kesintisiz yürütülür; her adım doğrulanınca commit + `origin/main`'e push.
- 2026-12-13 — Yerel doğrulama hedefleri: web (Chrome) ve Android debug APK. iOS için CocoaPods kurulmalı.
- 2026-12-13 — API saatleri konumun duvar saatidir ve UTC bayraklı `DateTime` olarak tutulur (cihaz saat dilimi/DST kaymasını önlemek için). `toLocal()` çağrılmaz, `DateTime.now()` ile karşılaştırılmaz; "şu an" için `current.time` (+ `fetchedAt`'ten geçen süre) kullanılır. `utc_offset_seconds` şimdilik domain'e taşınmadı.
- 2026-12-13 — Null `precipitation_probability` / `uv_index` (saatlik, günlük) → 0; `current.uvIndex` nullable (kutup gecesinde API null döner). Diğer zorunlu alanlarda null → `ParsingFailure` (sıcaklık/rüzgar sessizce 0 yapılmaz).
- 2026-12-13 — `features/<f>/data/*_providers.dart` bağlama (composition) dosyalarıdır: presentation, repository provider'ına yalnız bu dosya üzerinden ulaşır ve yalnız domain arayüz tipini görür; katman kuralının tek istisnası budur.
- 2026-12-13 — Repository hataları `AppFailure`'a çevrilir ve `dart:developer` `log` ile kaydedilir (sessizce yutulmaz).
- 2026-12-13 — `build_runner` bu sürümde `--delete-conflicting-outputs` bayrağını yok sayıyor (zararsız uyarı).
- 2026-12-13 — l10n altyapısı (ARB tr/en + `flutter gen-l10n`, çıktı `lib/l10n/generated/`, commit'li) adım 08'den adım 03'e çekildi; ekran metinleri baştan ARB'ye yazılıyor. Adım 08'de dil seçimi/ayarlar kalır.
- 2026-12-13 — Mevcut GPS konumu `Location(id: 0, name: '')` (`Location.isCurrent`); Open-Meteo'da ters geocoding olmadığı için adı UI'da `currentLocation` ARB etiketi.
- 2026-12-13 — Kayıtlı şehirler `shared_preferences` (`SharedPreferencesAsync`) ile tek JSON anahtarında. Okuma hatası fırlatılır (boş liste dönüp veriyi ezmemek için), bozuk veri `[]`. `savedLocationsProvider` otomatik retry yapmaz; mutasyonlar kalıcı yazılamazsa `false` döner ve kullanıcıya hata gösterilir.
- 2026-12-13 — View widget'ları saf sunum bileşenidir (veri + callback); provider bağlantısı `*_page.dart` dosyalarında.
- 2026-12-13 — Web'de izin reddi türleri ayırt edilemediği için "ayarları aç" yok; denied/deniedForever tek mesaj + "tekrar dene". Android'de yalnız `ACCESS_COARSE_LOCATION`.
- 2026-12-13 — Adım 04 yeniden gruplandı: sunum widget'ları + `weatherProvider` önce, sayfa bağlantısı + testler sonra (iki UI görevi aynı ARB dosyalarına yazdığı için tek ajana verildi).
- 2026-12-13 — `weatherProvider(location)`: otomatik retry kapalı; başarılı veya başarısız yüklemeden 30 dk sonra kendini yeniler; başarısız yenilemede önceki veri korunur (UI `hasValue`'ya göre dallanır). `refresh()` `AppFailure?` döndürür; yalnız en son isteğin cevabı state'e yazılır.
- 2026-12-13 — Tüm sıcaklık/rüzgar/yüzde/saat metinleri `widgets/weather_formatters.dart`'ta üretilir (adım 08 birim ayarı buraya bağlanacak). Koşul ikonları şimdilik Material ikon (`conditionIcon`), adım 07'de değişecek.
- 2026-12-13 — Saatlik bölümde sıcaklık eğrisi fl_chart `LineChart`; yağış barları sütun hizası için düz widget. İskelet shimmer paketi yerine opaklık nabzı (bağımlılık eklememek için).
- 2026-12-13 — `material_ui` kendi `GlobalMaterialLocalizations.delegates`'ini ister (gen-l10n'in ürettiği liste tr'de hata verir); `app.dart` ve test yardımcıları buna göre. Fare ile sürükleme uygulama genelinde açık; web için tıklanabilir sayfa noktaları ve AppBar'da "Yenile" düğmesi var.
- 2026-12-13 — Ortak boş/hata mesajı widget'ı `lib/core/widgets/message_view.dart` (`MessageView`).
- 2026-12-13 — Kıyafet motoru TDD ile yazıldı: önce API iskeleti + 79 testlik spesifikasyon (kural tablosu test dosyasının başında), sonra tablo tabanlı uygulama (`_Band` enum'u + `_modifiers` listesi + adlandırılmış eşikler). Eşikler: bantlar 0/10/17/24/30 °C; yağış ≥ %50; rüzgar ≥ 30 km/sa; UV ≥ 6; günlük fark ≥ 10°; hassasiyet ±3°.
- 2026-12-13 — Motor girdisi `outfitInputFrom(bundle, sensitivity)`: yağış olasılığı ve UV yalnız BUGÜNÜN KALAN saatlerinden (geçmiş saatler sayılmaz; gece güneş kremi önerilmez); saatlik veri yoksa günlük değerlere düşer.
- 2026-12-13 — Hassasiyet seçimi şimdilik kıyafet detay sheet'inde (ayarlar ekranı adım 08'de de aynı `thermalSensitivityProvider`'ı kullanacak). Türkçe etiketler "Çabuk üşürüm / Normal / Çabuk ısınırım" ("Sıcak severim" ters anlaşılıyordu). Kaydetme hatası yalnız loglanır.
- 2026-12-13 — İstisna: `OutfitCard` bir ConsumerWidget'tır (hassasiyeti provider'dan okur) ve saf sunum bileşeni `WeatherView` içine gömülüdür; bu yüzden widget testleri `ProviderScope` + `sensitivityRepositoryProvider` override'ı ister (`test/helpers/pump_app.dart`).
- 2026-12-13 — Kullanıcı isteğiyle (kullanım limiti) kod/test/doküman yazan ajanlar Sonnet modeliyle çalıştırılıyor; `code-reviewer` ve şef mevcut modelde.
- 2026-12-13 — Önbellek için Hive yerine `shared_preferences` (`SharedPreferencesAsync`): zaten bağımlılık, web'de localStorage, init gerekmez; anahtar `weather_cache_<location.id>`, değer bundle JSON'u (~12 KB). Okuma/yazma hatası fırlatılmaz (tekrar üretilebilir veri).
- 2026-12-13 — Stale-while-revalidate controller'da: ekranda veri yoksa önce önbellek yayılır, sonra ağ. Ağ başarısız + önbellek var → `AsyncError` + önceki değer. "Çevrimdışı" etiketi yalnız `NetworkFailure`'da; diğer hatalarda yalnız "Son güncelleme: …".
- 2026-12-13 — Önbellek kuralları: `fetchedAt` UTC saklanır; konumun gün sınırını aşmış (veya saati geri alınmış) önbellek GÖSTERİLMEZ (eski günün verisi "bugün" diye sunulmasın); mevcut konum önbelleği ~10 km'den (0,1°) uzaksa gösterilmez.
- 2026-12-13 — "Son güncelleme" metni yalnız yeniden çizimde güncellenir (Timer yok).
- 2026-12-13 — Arka plan efektleri ve koşul ikonları CustomPainter (Lottie/asset/yeni paket yok). Tek `AnimationController`, efektler ayrı `RepaintBoundary`, sabit tohumlu parçacıklar (≤110). "Hareketi azalt" → controller hiç çalışmaz.
- 2026-12-13 — Paletler `lib/core/theme/weather_palette.dart`'ta (renk sabitleri yalnız `core/theme`); her palet kendi ön plan parlaklığını taşır, içerik `AppTheme.onWeather(palette)` ile sarılır, kartlar yarı saydam. İstisna: bu dosya `features/weather/domain/weather_condition.dart`'ı import eder (core → feature).
- 2026-12-13 — Kontrast testi her palet için (11 koşul × gündüz/gece × açık/koyu tema) `onSurface`, `onSurfaceVariant`, `primary`, `error` rollerini çıplak zeminde, kart üstünde ve bulut altında ≥ 4.5:1 olarak doğrular.
- 2026-12-13 — Arka plan `PageView`'in arkasında tek katman; seçili konum değişince 600 ms çapraz geçiş, tema anında değişir. Kıyafet detay sheet'i ve SnackBar o şehrin hava temasıyla açılır.
- 2026-12-13 — Golden testler alchemist ile, yalnız platformdan bağımsız CI golden'ları (`test/goldens/goldens/ci/`); macOS'ta üretildi, CI Ubuntu'da doğrular.
- 2026-12-13 — Süreç notu: paralel ajanlar aynı anda `flutter build web` çalıştırınca derleme önbelleği yarım sürümü güncel saydı (arka plan "çizilmiyor" göründü). Ajanlar artık derleme yapmaz; şef `.dart_tool/flutter_build`'i temizleyip tek yerden derler.
- 2026-12-13 — Ayarlar: `AppSettings` (sıcaklık birimi, rüzgar birimi, tema modu, dil kodu) `shared_preferences`'ta tek JSON anahtarında (`app_settings`), alan bazında toleranslı okuma. Setter'lar yükleme bitmesini bekleyip KAYITLI ayarların üstüne uygular (yükleme sırasında seçim diğer ayarları silmesin).
- 2026-12-13 — Birimler: içeride °C ve km/s kalır; dönüşüm yalnız `weather_formatters.dart`'ta, birim `UnitsScope` (InheritedWidget, `MaterialApp.builder`'da) ile iletilir. Sıcaklıkta birim harfi gösterilmez. Kıyafet motoru eşikleri değişmez, yalnız gerekçe metinleri dönüşür.
- 2026-12-13 — Yeni paket eklenmedi: sürüm `lib/core/config/app_info.dart`'ta sabit (`APP_VERSION` dart-define ile ezilebilir; pubspec ile elle eş tutulur), bağlantılar seçilebilir metin. Hassasiyet `thermalSensitivityProvider`'da kaldı (ayarlar ekranı ve kıyafet sheet'i aynı provider).
- 2026-12-13 — Golden testler CI'da hariç (`--exclude-tags golden`): macOS'ta üretilen görüntüler Linux'ta kenar yumuşatma yüzünden %0,01–0,96 farklı çıkıyor; yerelde çalışmaya devam eder.
- 2026-12-14 — Depo public yapıldı (kullanıcı isteği; geçmişte gizli bilgi olmadığı tarandı). Yayın: `deploy-web.yml` (main → Pages, `--base-href /weatherwise/`, önce analyze + test), `release.yml` (`v*` etiketi → imzalı APK → GitHub Release; secret'lar yalnız ihtiyaç duyan adımlarda, `flutter-action` SHA'ya sabit; secret eksikse erken durur). İmzalama ortam değişkenlerinden; yerelde debug anahtarına düşer.
- 2026-12-14 — Kapsam: `tool/coverage.sh <eşik>` (üretilen dosyalar hariç; outfit domain %100 şartı). CI eşiği %95 (ölçülen %98,8).
- 2026-12-14 — İkon ve splash kodla üretilir (`tool/generate_app_icon_test.dart` → `flutter_launcher_icons`, `flutter_native_splash`). Web splash'i `web/index.html`'deki elle eklenmiş `MutationObserver` ile kaldırılır (araç yeniden çalıştırılırsa yeniden eklenmeli).
- 2026-12-14 — Kök neden (arka planın "bazen çizilmemesi"): arka plan sekmesinde/gizli panelde animasyonlar ilerlemez; zemin ilk veriyle 600 ms'lik geçişle geliyordu ve başlangıç karesinde takılıyordu. Düzeltme: ilk gökyüzü geçişsiz çizilir (`_skipFade`), regresyon testi var. Önceki iki teşhis (derleme önbelleği, Riverpod aboneliği) yanlıştı. Ders: önizleme paneli gizliyken alınan ekran görüntüleri animasyonlu durumlar için güvenilmez.
- 2026-12-14 — `selectedBundleProvider` + `_Backdrop`: zemin ve AppBar teması seçili konumun bundle'ını `HomePage`'in koşullu watch'ı yerine türetilmiş provider'dan alır.

## Son oturum
<!-- Şef: her oturum sonunda 2-3 satırlık özet ve sıradaki adımı yaz -->
2026-12-14 — Adım 01–08 tamam; Adım 09'un kod tarafı tamam ve push edildi. Pages açıldı (kullanıcı onayıyla, şef), canlı demo yayında ve tarayıcıda doğrulandı. Kalan: (1) kullanıcı `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` secret'larını ekler → kullanıcı onayıyla `v1.0.0` etiketi atılır ve Release'teki APK doğrulanır; (2) ardından Adım 09 ✅ yapılır.
