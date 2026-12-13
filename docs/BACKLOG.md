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
