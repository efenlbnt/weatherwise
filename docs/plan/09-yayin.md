# Adım 09 — Testler, web demo, APK ve README

**Proje:** WeatherWise · **Bağımlılık:** Adım 08 · **Tahmini süre:** 1 gün

## Hedef
İşverenin tek tıkla deneyebileceği canlı web demo + APK + güçlü README.

## Görevler
Gruplar sırayla yürür (A → B → C). Aynı gruptaki görevler paralel ajanlara verilebilir.

### Grup A (paralel çalışabilir)
- [ ] **T1** · `flutter-test` — Kapsam raporu, eksik testler; CI'da kapsam eşiği.
- [ ] **T2** · `flutter-architect` — GitHub Actions: `main`'e push'ta `flutter build web --base-href /weatherwise/` → GitHub Pages; tag'de imzalı APK → GitHub Release. Uygulama ikonu ve splash (flutter_launcher_icons, flutter_native_splash).

### Grup B (tek görev)
- [ ] **T3** · `docs-writer` — Final README: **canlı demo linki** en üstte, GIF, ekran görüntüleri (telefon + web), kıyafet motoru açıklaması, mimari diyagram. CHANGELOG `v1.0.0`.

### Kapanış
- [ ] **T4** · `code-reviewer` — Adımın diff'ini incele; kritik bulgular ilgili ajana düzelttirilir.

## Kabul kriterleri
- [ ] GitHub Pages'te canlı demo çalışıyor
- [ ] Release'te APK var
- [ ] CI yeşil
- [ ] Lint, test ve build yeşil
- [ ] `docs/PROGRESS.md` güncellendi

## Kullanıcıdan beklenen
- Repo ayarlarında GitHub Pages'i 'GitHub Actions' kaynağıyla etkinleştirmen gerekir
- APK imzalama anahtarını GitHub Secrets'a sen eklersin
