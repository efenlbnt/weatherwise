# Adım 07 — Dinamik arka planlar ve animasyonlar

**Proje:** WeatherWise · **Bağımlılık:** Adım 06 · **Tahmini süre:** 1–1.5 gün

## Hedef
Portfolyoda göz alıcı kısım: hava durumuna ve gün saatine göre değişen atmosfer.

## Görevler
Gruplar sırayla yürür (A → B → C). Aynı gruptaki görevler paralel ajanlara verilebilir.

### Grup A (paralel çalışabilir)
- [ ] **T1** · `flutter-ui` — Koşul + gündüz/gece'ye göre gradient paletleri; CustomPainter ile yağmur/kar parçacık animasyonu, bulut katmanları (performanslı, `RepaintBoundary`); şehirler arası kaydırmada yumuşak geçiş.
- [ ] **T2** · `flutter-ui` — Koşul ikonları (Lottie veya özel animasyonlu ikonlar).

### Grup B (tek görev)
- [ ] **T3** · `flutter-test` — Golden testler: 4 koşul × gündüz/gece, light/dark.

### Kapanış
- [ ] **T4** · `code-reviewer` — Adımın diff'ini incele; kritik bulgular ilgili ajana düzelttirilir.

## Şefe notlar (adım 05'ten)
- Kıyafet kartındaki emojiler web'de ilk açılışta geç yükleniyor (font çalışma anında iniyor, ~20 sn boş kutu) ve bazıları zayıf eşleşiyor (bere/kazak/dört dış giyim aynı). T2 kapsamında kıyafet parçaları için de uygulamayla paketlenen ikonlar değerlendirilsin.

## Kabul kriterleri
- [ ] Animasyonlar profil modunda 60 fps (DevTools ile kontrol)
- [ ] 'Hareketi azalt' sistem ayarı açıksa animasyonlar kapanıyor
- [ ] Demo GIF `docs/media/`
- [ ] Lint, test ve build yeşil
- [ ] `docs/PROGRESS.md` güncellendi
