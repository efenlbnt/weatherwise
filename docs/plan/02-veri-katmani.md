# Adım 02 — Veri katmanı (Open-Meteo)

**Proje:** WeatherWise · **Bağımlılık:** Adım 01 · **Tahmini süre:** 1 gün

## Hedef
Hava durumu ve şehir arama verisini getiren, test edilmiş, tipli veri katmanı.

## Görevler
Gruplar sırayla yürür (A → B → C). Aynı gruptaki görevler paralel ajanlara verilebilir.

### Grup A (tek görev)
- [ ] **T1** · `flutter-data` — Domain modelleri (freezed): `Location`, `CurrentWeather`, `HourlyForecast`, `DailyForecast`, `WeatherCondition` (WMO kodlarından sealed/enum: açık, bulutlu, yağmur, kar, sis, fırtına…), `WeatherBundle`.

### Grup B (paralel çalışabilir)
- [ ] **T2** · `flutter-data` — `WeatherApi` (dio): forecast isteği (current + hourly 48s + daily 7g: sıcaklık, hissedilen, yağış olasılığı, rüzgar, UV, nem, gün doğumu/batımı), geocoding araması. DTO → domain mapper'ları. `WeatherRepository` (Result tipi).
- [ ] **T3** · `flutter-test` — Gerçek API yanıtından alınmış fixture JSON'larla mapper ve repository testleri (mocktail ile dio).

### Kapanış
- [ ] **T4** · `code-reviewer` — Adımın diff'ini incele; kritik bulgular ilgili ajana düzelttirilir.

## Kabul kriterleri
- [ ] Repository testleri ağsız geçiyor
- [ ] Tüm WMO kodları bir koşula eşleniyor (test)
- [ ] Lint, test ve build yeşil
- [ ] `docs/PROGRESS.md` güncellendi
