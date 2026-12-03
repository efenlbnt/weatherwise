# Adım 05 — Kıyafet öneri motoru

**Proje:** WeatherWise · **Bağımlılık:** Adım 04 · **Tahmini süre:** 1 gün

## Hedef
Projenin özgün özelliği: hava koşullarına göre kişiselleştirilebilir kıyafet önerisi.

## Görevler
Gruplar sırayla yürür (A → B → C). Aynı gruptaki görevler paralel ajanlara verilebilir.

### Grup A (tek görev)
- [ ] **T1** · `flutter-test` — TDD: önce test senaryoları — soğuk+rüzgarlı, sıcak+yüksek UV, yağmurlu, kar, gün içinde büyük sıcaklık farkı (katmanlı giyim), 'üşüyen' / 'sıcak seven' kullanıcı tercihi.

### Grup B (tek görev)
- [ ] **T2** · `flutter-data` — Saf Dart kural motoru (`features/outfit/domain/`): girdi (hissedilen sıcaklık, yağış olasılığı, rüzgar, UV, günün min/maks, kullanıcı hassasiyeti) → çıktı (katmanlar: üst/alt/dış giyim/ayakkabı/aksesuar + gerekçe metin anahtarları). Kurallar okunabilir bir tabloda tanımlı.

### Grup C (tek görev)
- [ ] **T3** · `flutter-ui` — Ana ekranda 'Bugün ne giymeli?' kartı (ikonlar/emoji + kısa gerekçe: 'Öğleden sonra %70 yağmur — şemsiye al') ve detay sheet'i; ayarlarda sıcaklık hassasiyeti seçimi.

### Kapanış
- [ ] **T4** · `code-reviewer` — Adımın diff'ini incele; kritik bulgular ilgili ajana düzelttirilir.

## Kabul kriterleri
- [ ] Motor %100 test kapsamı
- [ ] Gerekçeler tr/en çevrilmiş
- [ ] README'de bu özellik ayrı bölüm
- [ ] Lint, test ve build yeşil
- [ ] `docs/PROGRESS.md` güncellendi

## Şefe notlar
- Kuralları önce basit tut; sonra BACKLOG'a 'LLM ile öneri' gibi fikirler eklenebilir.
