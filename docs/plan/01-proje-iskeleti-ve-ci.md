# Adım 01 — Proje iskeleti ve CI

**Proje:** WeatherWise · **Bağımlılık:** Yok · **Tahmini süre:** 0.5 gün

## Hedef
Android, iOS ve web'de açılan, mimarisi kurulmuş Flutter iskeleti ve CI.

## Görevler
Gruplar sırayla yürür (A → B → C). Aynı gruptaki görevler paralel ajanlara verilebilir.

### Grup A (tek görev)
- [ ] **T1** · `flutter-architect` — `flutter create --org com.<kullanıcı> --platforms android,ios,web .` (mevcut CLAUDE.md/docs/.claude korunur). Paketler: flutter_riverpod + riverpod_generator, go_router, dio, freezed, json_serializable, build_runner, very_good_analysis. Feature-first klasörler, `ProviderScope`, router.

### Grup B (paralel çalışabilir)
- [ ] **T2** · `flutter-architect` — `.github/workflows/ci.yml`: `flutter analyze`, `flutter test`, kod üretimi kontrolü.
- [ ] **T3** · `flutter-ui` — Material 3 temel tema (light/dark), uygulama kabuğu.

### Grup C (tek görev)
- [ ] **T4** · `docs-writer` — README taslağı, MIT LICENSE.

### Kapanış
- [ ] **T5** · `code-reviewer` — Adımın diff'ini incele; kritik bulgular ilgili ajana düzelttirilir.

## Kabul kriterleri
- [ ] `flutter run -d chrome` ve emülatörde boş uygulama açılıyor
- [ ] `flutter analyze` uyarısız
- [ ] `git init` + ilk commit
- [ ] Lint, test ve build yeşil
- [ ] `docs/PROGRESS.md` güncellendi

## Kullanıcıdan beklenen
- Flutter SDK kurulu olmalı (`flutter doctor` temiz)
