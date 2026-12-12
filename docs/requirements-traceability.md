# Gereksinim izlenebilirliği

Kurum yönergesindeki çıktı ve teslim maddeleri kaynak dosyaları ve ilgili doğrulama ile eşleştirilmiştir. Ölçülen sonuçlar için [test raporuna](test-report.md) bakın.

| Zorunlu | Kaynak | Doğrulama |
| --- | --- | --- |
| Çalışan Flutter mini katalog ve düzenli klasör yapısı | [main.dart](../lib/main.dart), [uygulama](../lib/app.dart), [Android](../android), [iOS](../ios) | Flutter analizi, APK derlemesi ve Android entegrasyon akışı |
| Ana sayfa, ürün listesi, ürün detayı | [Ana sayfa](../lib/screens/home_screen.dart), [katalog](../lib/screens/catalog_screen.dart), [detay](../lib/screens/product_detail_screen.dart) | Bileşen testleri, Android akışı, formun ilk üç görseli |
| Navigator gezinmesi ve Route Arguments | [Uygulama ve rotalar](../lib/app.dart) | Rota ayarlarını gözlemleyen bileşen testi ve geri gezinme denetimleri |
| Product modeli, fromJson ve toJson | [Product](../lib/models/product.dart) | JSON gidiş-dönüş ve hatalı kayıt testleri |
| JSON simülasyonu, asset yönetimi, Image.asset | [Katalog](../assets/data/products.json), [depo](../lib/data/catalog_repository.dart), [görsel widget’ı](../lib/widgets/catalog_widgets.dart), [varlık bildirimi](../pubspec.yaml) | 12 ürün, beş kategori, kayıt tutarlılığı ve paketlenmiş görsel kontrolü |
| GridView ile kartlar ve dinamik liste | [GridView.builder](../lib/widgets/catalog_widgets.dart), [ListView.builder](../lib/screens/cart_screen.dart) | Ekran boyutu ve metin ölçeği bileşen testleri |
| Basit arama ve filtreleme | [Katalog sorgusu](../lib/utils/catalog_query.dart), [katalog ekranı](../lib/screens/catalog_screen.dart) | Türkçe harfler, kategori, sıralama, sonuç sayısı ve boş sonuç |
| Sepet ile durum güncellemesi | [CartController](../lib/state/cart_controller.dart), [detay](../lib/screens/product_detail_screen.dart), [sepet](../lib/screens/cart_screen.dart) | Paylaşılan rozet, stok, miktar ve kuruş toplamı testleri |
| SDK ve Material kütüphanesi | [Paket manifesti](../pubspec.yaml), [kilit dosyası](../pubspec.lock) | Manifestte tek doğrudan uygulama bağımlılığı Flutter SDK; testler Flutter SDK’dan |
| Açık depo ve README | [GitHub deposu](https://github.com/emreedonmez/novastore-mobile), [README](../README.md), [Türkçe README](../README.tr.md) | Doğrudan açık depo erişimi, ana dal ve çalıştırma adımları |
| Gerçek uygulama ekran görüntüleri | [Form görselleri](../submission/screenshots), [çekim kaydı](screenshots/index.md) | Android emülatör ekran yakalama ve dosya doğrulaması |

Flutter SDK'nın `material.dart` içe aktarımı 3.50.3'te kullanımdan kaldırma uyarısı verir. Yönerge bu kütüphaneyi istediği için yalnızca ilgili içe aktarma satırlarında uyarı istisnası var. Mevcut API, analyzer ve çalışma zamanı testlerinde kullanılır.

## Portfolyo ekleri

| Ek | Kaynak ve kanıt |
| --- | --- |
| Stok ve kuruş doğrulaması, demo sipariş onayı | [Birim testleri](../test/domain_test.dart), [bileşen testleri](../test/widget_test.dart) |
| Android APK, SHA-256 ve imza | [CI iş akışı](../.github/workflows/flutter.yml), [test raporu](test-report.md) |
| Çevrimdışı Android entegrasyonu | [Android senaryosu](../integration_test/novastore_flow_test.dart), [emülatör komutları](../scripts/test-android.sh) |
| Uyarlanabilir düzen, daha büyük metin ve ek sepet ekranları | [Bileşen testleri](../test/widget_test.dart), [tasarım sistemi](design-system.md) |
