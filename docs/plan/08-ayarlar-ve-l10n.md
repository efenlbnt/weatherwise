# Adım 08 — Ayarlar ve yerelleştirme

**Proje:** WeatherWise · **Bağımlılık:** Adım 07 · **Tahmini süre:** 0.5–1 gün

## Hedef
Birimler, dil, tema ve kıyafet tercihleri.

## Görevler
Gruplar sırayla yürür (A → B → C). Aynı gruptaki görevler paralel ajanlara verilebilir.

### Grup A (paralel çalışabilir)
- [ ] **T1** · `flutter-architect` — ARB ile tr/en, cihaz diline göre varsayılan; ayarlar provider'ı (kalıcı).
- [ ] **T2** · `flutter-ui` — Ayarlar ekranı: °C/°F, km/s / mph, tema (sistem/açık/koyu), dil, sıcaklık hassasiyeti; Hakkında (sürüm, GitHub, veri kaynağı: Open-Meteo atfı).

### Grup B (tek görev)
- [ ] **T3** · `flutter-test` — Birim dönüşümü ve ayar kalıcılığı testleri.

### Kapanış
- [ ] **T4** · `code-reviewer` — Adımın diff'ini incele; kritik bulgular ilgili ajana düzelttirilir.

## Kabul kriterleri
- [ ] Tüm metinler çevrilmiş (eksik ARB anahtarı yok)
- [ ] Open-Meteo atfı görünür (lisans gereği)
- [ ] Lint, test ve build yeşil
- [ ] `docs/PROGRESS.md` güncellendi
