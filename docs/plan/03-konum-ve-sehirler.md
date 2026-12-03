# Adım 03 — Konum ve şehir yönetimi

**Proje:** WeatherWise · **Bağımlılık:** Adım 02 · **Tahmini süre:** 1 gün

## Hedef
Mevcut konum + aranıp kaydedilen şehirler; aralarında kaydırarak geçiş.

## Görevler
Gruplar sırayla yürür (A → B → C). Aynı gruptaki görevler paralel ajanlara verilebilir.

### Grup A (paralel çalışabilir)
- [ ] **T1** · `flutter-data` — Konum servisi (geolocator): izin akışı, reddedilirse/servis kapalıysa düzgün hata; kayıtlı şehirler deposu (kalıcı, sıralanabilir).
- [ ] **T2** · `flutter-ui` — Şehir arama ekranı (debounce'lu arama, sonuç listesi, ekle), kayıtlı şehirler yönetimi (sürükle-sırala, kaydırarak sil).

### Grup B (paralel çalışabilir)
- [ ] **T3** · `flutter-architect` — Provider'lar: `currentLocationProvider`, `savedLocationsProvider`, `selectedLocationProvider`; router bağlantıları.
- [ ] **T4** · `flutter-test` — Provider testleri: izin reddi, boş liste, ekleme/silme/sıralama.

### Kapanış
- [ ] **T5** · `code-reviewer` — Adımın diff'ini incele; kritik bulgular ilgili ajana düzelttirilir.

## Kabul kriterleri
- [ ] Konum izni reddedilse de uygulama şehir aramayla kullanılabiliyor
- [ ] Web'de tarayıcı konumu çalışıyor
- [ ] Lint, test ve build yeşil
- [ ] `docs/PROGRESS.md` güncellendi

## Kullanıcıdan beklenen
- Android Info/manifest ve iOS Info.plist konum izin açıklamaları — şef ekler, sen gerçek cihazda bir kez denersin
