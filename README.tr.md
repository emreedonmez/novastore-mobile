# NovaStore

[English README](README.md)

NovaStore, beş kategoride 12 kurgusal ürün içeren Türkçe bir Flutter mini kataloğu. Paketlenmiş ürünler ve görseller çevrimdışı açılır. Ürün arayabilir, stokları inceleyebilir ve demo sipariş oluşturabilirsin.

| [Ana sayfa](docs/screenshots/01-Home.png) | [Katalog](docs/screenshots/02-Product-List.png) | [Ürün detayı](docs/screenshots/03-Product-Detail.png) |
| --- | --- | --- |
| ![NovaStore ana sayfası](docs/screenshots/01-Home.png) | ![Ürün kataloğu](docs/screenshots/02-Product-List.png) | ![Ürün detayı](docs/screenshots/03-Product-Detail.png) |

[Dolu sepet](docs/screenshots/04-Shopping-Cart.png) · [Boş sepet](docs/screenshots/05-Empty-Cart.png) · [Çekim kaydı](docs/screenshots/index.md)

## Android’de çalıştırma

**Flutter 3.50.3 stable**, **Dart 3.14.3**, Git ve derleme için Android SDK platformu 36 kullan. Uygulama en az Android API 24 ister. Android Studio Device Manager’dan bir sanal cihaz başlat veya USB hata ayıklaması açık bir cihaz bağla. Son komutta Flutter’ın görüntülediği cihaz kimliğini kullan.

```powershell
git clone https://github.com/emreedonmez/novastore-mobile.git
cd novastore-mobile
flutter --version
flutter doctor -v
flutter pub get --enforce-lockfile
flutter devices
flutter run -d <android-device-id>
```

Android uygulama kimliği `com.emreedonmez.novastore`. iOS proje dosyaları depoda bulunur. iOS derleme ve çalıştırma için macOS ve Xcode gerekir.

## Özellikler

- Ana sayfada öne çıkan ürünlere ve kategori kısayollarına ulaş.
- Türkçe harfleri normalize eden ürün aramasını, kategori filtresini ve fiyat sıralamasını kullan.
- Ürün detayında görseli, açıklamayı ve stoku incele. Stok dahilinde adet seçip ürünü ortak sepete ekle.
- Adetleri düzenle, ürünleri kaldır, tutarı kontrol et. Demo sipariş özeti açık onay ister ve ödeme almaz.
- Uygulama uçak modunda çalışır. Uygulama süreci yeniden başlatıldığında sepet sıfırlanır. Adet azaltma birde durur, satırı kaldırmak için kaldırma düğmesi kullanılır.

## Kod ve bağımlılıklar

CatalogRepository, `assets/data/products.json` dosyasını uygulama paketinden okur. Fiyatlar tam sayı kuruş olarak tutulur. Navigator, MaterialPageRoute ile ekran açar ve ürün detayında tipli RouteSettings argümanı okunur. CartController, ChangeNotifier ile tek bir bellek içi sepeti tüm rotalara yansıtır.

Tek doğrudan uygulama bağımlılığı Flutter SDK. Testlerde SDK ile sunulan `flutter_test` ve `integration_test` kullanılır. Uygulama kodu yönergede belirtilen `material.dart`, Flutter servisleri ve standart Dart kütüphanelerini kullanır. Kilit dosyasında SDK’nın geçişli bağımlılıkları da yer alır. [Mimari](docs/architecture.md) · [Görsel kökeni](docs/assets.md) · [Gereksinimler](docs/requirements-traceability.md)

## Doğrulama ve APK

```powershell
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test --coverage
flutter test integration_test -d <android-device-id>
flutter build apk --debug
flutter build apk --release
```

Hata ayıklama APK’sını Android Studio’dan veya `adb install -r path/to/app-debug.apk` komutuyla yükleyebilirsin. Release modundaki demo da Android debug anahtarıyla imzalanır. [Başarılı CI çalışması](https://github.com/emreedonmez/novastore-mobile/actions/runs/48982311715) · [APK çıktısı](https://github.com/emreedonmez/novastore-mobile/actions/runs/48982311715/artifacts/16619873387) · [Ölçülen sonuçlar, APK çıktıları ve doğrulama özetleri](docs/test-report.md)

Katalogda kurgusal fiyatlar ve stoklar bulunur. Hesap, sunucu eşitlemesi, analiz takibi, ödeme ve kargo sistemi bulunmaz. [Form dosyaları](submission/README.md)

## Geliştirici

Emre Dönmez · TNC Group / Software Persona Yazılım / Kariyer Merkezi · 20. Dönem · İki aylık gönüllü staj · 4. proje, Mobil Uygulama Geliştirme / Mini Katalog Uygulaması.
