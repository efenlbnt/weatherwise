# Adım 04 — Ana ekran: güncel, saatlik, 7 günlük

**Proje:** WeatherWise · **Bağımlılık:** Adım 03 · **Tahmini süre:** 1.5 gün

## Hedef
Uygulamanın vitrini: okunaklı ve güzel hava durumu ekranı.

## Görevler
Gruplar sırayla yürür (A → B → C). Aynı gruptaki görevler paralel ajanlara verilebilir.

### Grup A (paralel çalışabilir)
- [ ] **T1** · `flutter-ui` — Ana ekran (`PageView` ile şehirler arası kaydırma): büyük sıcaklık + koşul + hissedilen, min/maks; detay kartları (rüzgar, nem, UV, gün doğumu/batımı); pull-to-refresh; loading iskelet (shimmer), hata + tekrar dene.
- [ ] **T2** · `flutter-ui` — Saatlik tahmin: yatay liste + fl_chart sıcaklık eğrisi ve yağış olasılığı barları. 7 günlük liste: min-maks aralık çubukları (Apple Weather tarzı).

### Grup B (paralel çalışabilir)
- [ ] **T3** · `flutter-architect` — `weatherProvider(location)` (AsyncNotifier, otomatik yenileme 30 dk), responsive düzen (geniş ekranda iki sütun).
- [ ] **T4** · `flutter-test` — Ana ekran widget testleri (loading/error/data) ve fl_chart bileşenine veri dönüşümü testleri.

### Kapanış
- [ ] **T5** · `code-reviewer` — Adımın diff'ini incele; kritik bulgular ilgili ajana düzelttirilir.

## Kabul kriterleri
- [ ] Telefon, tablet ve web geniş ekranda düzgün
- [ ] Ekran görüntüleri `docs/media/`
- [ ] Lint, test ve build yeşil
- [ ] `docs/PROGRESS.md` güncellendi
