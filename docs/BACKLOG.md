# WeatherWise — Backlog

Kapsam dışı ama ileride yapılabilecek fikirler.

- Ana ekran widget'ı (home_widget)
- Hava durumu uyarıları için bildirim
- Hava kalitesi (Open-Meteo Air Quality API)
- LLM ile serbest metin kıyafet önerisi
- Kutup gecesi/gündüzü: API gün doğumu ve batımını `00:00` döndürüyor; UI'da özel gösterim
- Şehir aramasında istek iptali (`CancelToken`) — sıra dışı yanıtları önlemek için
- Şehir aramasında yalnız yerleşim yerlerini göster (havalimanı, dağ vb. sonuçları `feature_code` ile ele)
- Kaydırarak silmede "Geri al" SnackBar'ı
- Seçili konumu kalıcı sakla (yeniden açılışta hatırla)
- Mevcut konum için ters geocoding (gerçek yer adı) ve zaman aşımında `getLastKnownPosition` yedeği
- iOS `CFBundleLocalizations` (en, tr) ve yerelleştirilmiş konum izin açıklaması
- Saatlik grafikte ekran okuyucu için saat saat değerler (şu an tek özet cümlesi)
- Geniş ekranda iki sütunlu yükleme iskeleti; klavye ok tuşları / ok düğmeleriyle şehir değiştirme
- Geç gelen GPS konumu ekrandaki şehri değiştirmesin (kullanıcı henüz seçim yapmadıysa ilk konuma atlıyor)
- Kıyafet motoru: eşik ile gösterim yuvarlaması tutarlılığı (9,6° "10°" yazılıyor ama soğuk bandında; UV 5,5 "6 / Yüksek" ama `highUv` değil)
- Kıyafet motoru: sıcaklık farkı da günün kalan saatlerinden hesaplansın; rüzgarlı yağmurda şemsiye yerine yalnız yağmurluk
- Hassasiyet kaydedilemezse kullanıcıya bildirim; detay sheet'i açıkken gelen yenilemeyi yansıtma
- Gün sınırını aşmış önbelleği tamamen gizlemek yerine kırpılmış olarak göster (geçmiş saatler/günler atılır, kıyafet kartı gizlenir)
- Silinen şehrin `weather_cache_<id>` kaydını temizle
- `Weather.build` ile `refresh()` yarışı: `build` de `_generation` kontrolü yapsın
- Kıyafet parçaları için paketlenmiş ikonlar (emoji fontu web'de ilk açılışta geç iniyor, bazı emojiler zayıf eşleşiyor)
- Şehirler arası kaydırmada tema da yumuşak geçsin (şu an yeni sayfanın metni kısa süre eski arka planın üstünde)
- Arka plan performansı: profil modunda ölçüm (önce sis/kapalı hava); yağmur/kar painter'larında kare başına `Color` tahsisini kaldır
- Demo GIF (`docs/media/`)
- Ana ekran arka planı: sayfa görünür/odakta değilken yüklenince ilk yeniden çizime kadar gelmiyor — kök nedeni bul (Riverpod aboneliğinin duraklaması olası)
- `outfit_controller.dart`'taki `_chosen` kalıbını ayarlardaki `_loading` kalıbıyla eşitle
- Ayarlar ekranındaki bağlantıları tıklanabilir yap (`url_launcher`)
