# Araştırma

Beş sayfalık kurum yönergesinin 2–5. bölümleri Flutter ve Dart SDK, VS Code, Android Studio/emülatör, çekirdek Material kütüphanesi, yerel JSON, model, dinamik listeler ve rota argümanlarını tarif ediyor. 7. ve 9. bölümler çalışır mini katalog, herkese açık depo, çalıştırma adımları ve gerçek ekran görüntülerini istiyor. Kaynak belge: *Mobil Uygulama Geliştirme; Android _ iOS Proje Yönergesi.pdf*.

## Flutter kaynakları

- Proje yerleşimi ve paket manifesti. [Flutter oluşturma aracı](https://docs.flutter.dev/reference/flutter-cli), [Pubspec ve yerel varlıklar](https://docs.flutter.dev/ui/assets/assets-and-images)
- Material 3, erişilebilirlik ve dokunma hedefleri. [Material 3](https://api.flutter.dev/flutter/material/ThemeData/useMaterial3.html), [Flutter erişilebilirliği](https://docs.flutter.dev/ui/accessibility)
- Navigator, MaterialPageRoute ve RouteSettings. [Navigasyon](https://docs.flutter.dev/ui/navigation), [MaterialPageRoute](https://api.flutter.dev/flutter/material/MaterialPageRoute-class.html), [RouteSettings](https://api.flutter.dev/flutter/widgets/RouteSettings-class.html)
- Ürün ızgarası ve sepet satırları için builder yapıcıları. [GridView](https://api.flutter.dev/flutter/widgets/GridView/GridView.builder.html), [ListView](https://api.flutter.dev/flutter/widgets/ListView/ListView.builder.html)
- Ekrana ait durum ve paylaşılan sepet. [StatefulWidget](https://api.flutter.dev/flutter/widgets/StatefulWidget-class.html), [setState](https://api.flutter.dev/flutter/widgets/State/setState.html), [ChangeNotifier](https://api.flutter.dev/flutter/foundation/ChangeNotifier-class.html)
- Test ve Android işlemleri. [Flutter testleri](https://docs.flutter.dev/testing/overview), [Entegrasyon testi](https://docs.flutter.dev/testing/integration-tests), [Android sanal cihazları](https://developer.android.com/studio/run/managing-avds), [APK derleme](https://docs.flutter.dev/deployment/android)

## Örnek veri uçları

12 Aralık 2026 tarihinde doğrudan HTTP ile kontrol edildi.

| Kaynak | Gözlem |
| --- | --- |
| [WantAPI banner](https://wantapi.com/assets/banner.png) | HTTP 200, ikinci istekte 450.685 bayt PNG alındı. İlk istekte gövde aktarımı zaman aşımına uğradı. |
| [WantAPI ürünleri](https://wantapi.com/products.php) | HTTP 200, 18.897 bayt JSON. Örnek kayıtlar ürün adı, para birimi, görsel ve özellik alanları içeriyor. |
| [Fake Store API](https://fakestoreapi.com/products) | HTTP 200, 10.640 bayt JSON ürün listesi. |
| [DummyJSON](https://dummyjson.com/products) | HTTP 200, ürün dizisini ve sayfalama bilgilerini içeren JSON nesnesi. |

Örnekler veri modelleme ve görsel kullanımını incelemek için kullanıldı. Katalog verileri proje briefinden, ürün fotoğrafları NovaStore için özgün üretimden geliyor. Örnek uçlardaki görsellerin yeniden dağıtım izni doğrulanmadığı için hiçbir kaynak görsel projeye alınmadı.
