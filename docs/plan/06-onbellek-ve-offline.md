# Adım 06 — Önbellek ve offline mod

**Proje:** WeatherWise · **Bağımlılık:** Adım 05 · **Tahmini süre:** 0.5–1 gün

## Hedef
İnternet yokken son veriyi gösteren, hızlı açılan uygulama.

## Görevler
Gruplar sırayla yürür (A → B → C). Aynı gruptaki görevler paralel ajanlara verilebilir.

### Grup A (tek görev)
- [ ] **T1** · `flutter-data` — Hive önbellek: konum başına son `WeatherBundle` + zaman damgası; stale-while-revalidate (önce önbellek, sonra ağ).

### Grup B (paralel çalışabilir)
- [ ] **T2** · `flutter-ui` — 'Son güncelleme: 2 saat önce · çevrimdışı' göstergesi.
- [ ] **T3** · `flutter-test` — Repository testleri: ağ hatasında önbellek, önbellek yokken hata.

### Kapanış
- [ ] **T4** · `code-reviewer` — Adımın diff'ini incele; kritik bulgular ilgili ajana düzelttirilir.

## Kabul kriterleri
- [ ] Uçak modunda açılınca son veri görünüyor
- [ ] Web'de de çalışıyor
- [ ] Lint, test ve build yeşil
- [ ] `docs/PROGRESS.md` güncellendi
