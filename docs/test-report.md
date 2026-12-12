# NovaStore doğrulama raporu

## Sürüm ve ortam

- Flutter **3.50.3 stable**, Dart **3.14.3** ve Flutter DevTools **2.61.0**.
- Çalışma alanı Windows 11 Pro (26300), Android Studio AI-261.26222.65.2613.15948027 ve Android Emulator 37.2.12.0. CI, Ubuntu ve Windows üzerinde temiz kaynak çekimiyle çalıştı. Android derlemeleri Ubuntu/Temurin JDK 21 üzerinde alındı.
- Android uygulama kimliği `com.emreedonmez.novastore`. Desteklenen en düşük API 24 ve hedef API 36.
- Kaynak ve çekim temeli `729353cea3ac591bc8f69a63418c89f5d5eef5cc`. [Doğrulama çalışması](https://github.com/emreedonmez/novastore-mobile/actions/runs/48982311715)

## Testler ve kapsam

| Denetim | Sonuç |
| --- | --- |
| Kilit dosyasıyla bağımlılık çözümleme | Ubuntu ve Windows geçti |
| Dart biçim denetimi | 19 dosya, değişiklik gerektirmedi |
| Flutter statik analizi | Ubuntu ve Windows temiz |
| `flutter test --coverage` | Her iki ortamda 10 birim ve 15 bileşen testi geçti |
| Dart satır kapsamı | 821 / 833, **%98,56** |
| Veri, model, sepet ve yardımcı işlevler | 147 / 147, **%100** |

Bileşen testleri 320, 360, 390, 412, 480 ve 600 mantıksal piksel portre genişliğini ve 640 × 320 yatay görünümü denetledi. 320 ve 360 piksel testlerinde ölçek 2×. Katalog kartlarının yüksekliği metin ölçümlerine bağlandı. Büyük yazıda taşan bildirim eylemi kaldırıldı ve yükleme hatasından sonra tekrar deneme durumu düzeltildi.

Ölçülen statik renk çiftleri. Orman yeşili ve krem **14,23:1**, ikincil metin ve krem **5,91:1**, orman yeşili ve botanik vurgu **12,27:1**, düşük stok metni ve beyaz **7,30:1**. Bu denetim dört renk eşleşmesini kapsar. TalkBack ile kapsamlı değerlendirme yapılmadı.

## Android ve görsel denetim

Pixel 7 profilli Android sanal cihaz (Google APIs x86_64, API 35) üzerinde uçak modu etkin ve Wi-Fi kapalıyken bir uçtan uca senaryo geçti. Senaryo ana sayfa, katalog araması, ürün detayı, sepet rozeti, miktar artışı, ₺2.499,80 toplamı, ürün kaldırma, boş sepet, geri gezinme ve stokta olmayan ürün davranışını doğruladı. Release modu demo APK’sı aynı emülatöre kuruldu ve `am start -W` ile açılış sonucu `Status: ok` olarak kaydedildi. Alınan loglarda Flutter taşması veya uygulama çökme kaydı görülmedi. [Android çalışma kayıtları](https://github.com/emreedonmez/novastore-mobile/actions/runs/48982311715/artifacts/16620721805)

Gerçek Android çekimlerinde ana sayfa, tam katalog, ürün detayı, dolu ve boş sepet, arama, boş sonuç ve stoksuz ürün incelendi. İlk katalog çekiminde bazı görseller henüz çözülmediği için boş görünüyordu. Çekim, gerçek `ImageProvider` verilerinin yüklenmesini bekleyecek şekilde güncellendi. Düzeltilen çekimde ilk iki katalog satırının görselleri ve stok metinleri görünür. Son beş PNG, değiştirilmeden iki teslim dizinine kopyalandı. [Çekim dizini](screenshots/index.md) · [Android görüntü çıktıları](https://github.com/emreedonmez/novastore-mobile/actions/runs/48982311715/artifacts/16620577416)

## APK dosyaları

| Dosya | Boyut | SHA-256 |
| --- | ---: | --- |
| `app-debug.apk` | 150.216.193 bayt | `3fec8c8befba6de283286afc7f082422ae7a2177e47576b6459b1d556dc6201e` |
| `app-release.apk` | 49.004.656 bayt | `1a19a1040c6c4994ce6c01aaf6c6078fa844246c75923a077dcf90ea54e0866b` |

Her iki APK’nın imzası `apksigner` ile doğrulandı. İki sertifika da Android Debug kimliği taşıyor. Release modu dosyası eğitim amaçlı demodur. Android türleri `arm64-v8a`, `armeabi-v7a` ve `x86_64`. Bu çalışma alanında APK’lar `build/delivery/` altında bulunur. [APK ZIP, imza kaydı ve doğrulama özetleri](https://github.com/emreedonmez/novastore-mobile/actions/runs/48982311715/artifacts/16619873387)

## Sınırlar

iOS proje dosyaları mevcut. macOS/Xcode ve fiziksel telefon doğrulaması bu çalışmada yapılmadı. Sepet süreç kapanınca sıfırlanır. Ödeme ve sipariş işlemi eğitim simülasyonudur. Kurum formunu geliştirici gönderir. [Teslim kontrol listesi](submission-checklist.md)
