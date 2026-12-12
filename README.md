# NovaStore

[Read the Turkish version](README.tr.md)

NovaStore is a Turkish-language Flutter mini catalog with 12 fictional products across five categories. The entire catalog and its images are available offline. Search and filter items, check availability, and assemble a demo order.

| [Home](docs/screenshots/01-Home.png) | [Catalog](docs/screenshots/02-Product-List.png) | [Product detail](docs/screenshots/03-Product-Detail.png) |
| --- | --- | --- |
| ![NovaStore home](docs/screenshots/01-Home.png) | ![Product catalog](docs/screenshots/02-Product-List.png) | ![Product detail](docs/screenshots/03-Product-Detail.png) |

[Shopping cart](docs/screenshots/04-Shopping-Cart.png) · [Empty cart](docs/screenshots/05-Empty-Cart.png) · [Screenshot evidence](docs/screenshots/index.md)

## Run on Android

Use **Flutter 3.50.3 stable** with **Dart 3.14.3**, Git, and an Android SDK with platform 36 for builds. The minimum supported Android API is 24. To run locally, start a virtual device from Android Studio Device Manager or connect a device with USB debugging enabled. Use the ID printed by Flutter in the last command.

```powershell
git clone https://github.com/emreedonmez/novastore-mobile.git
cd novastore-mobile
flutter --version
flutter doctor -v
flutter pub get --enforce-lockfile
flutter devices
flutter run -d <android-device-id>
```

The Android application ID is `com.emreedonmez.novastore`. The iOS project is included and needs macOS with Xcode to build and run.

## Features

- Browse featured products and category shortcuts from Home.
- Search product names with Turkish character normalization, filter categories, and sort by price.
- View stock, images and product descriptions on detail pages. Select an available quantity and add the product to the shared cart.
- Edit quantities, remove lines and review totals. The demo order summary explicitly requires confirmation and performs no payment.
- The catalog remains usable in airplane mode. Cart contents reset on process restart. Quantity reduction stops at one and the remove button deletes the line.

## Code and dependencies

`assets/data/products.json` is loaded from the app bundle by CatalogRepository. Product records use integer kuruş and resolve by ID. Navigator pushes named MaterialPageRoute instances and the detail screen reads typed RouteSettings arguments. CartController shares in-memory state with ChangeNotifier across all routes.

The only direct app dependency is Flutter SDK. Tests use SDK-provided `flutter_test` and `integration_test`. App code uses `material.dart` as required by the assignment, Flutter services and Dart standard libraries. The lockfile includes SDK-managed transitive dependencies. [Architecture](docs/architecture.md) · [Asset provenance](docs/assets.md) · [Requirements](docs/requirements-traceability.md)

## Verification and APK

```powershell
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test --coverage
flutter test integration_test -d <android-device-id>
flutter build apk --debug
flutter build apk --release
```

Use Android Studio or `adb install -r path/to/app-debug.apk` to install a debug APK. The release-mode demo also uses the Android debug signing key. [Verified CI run](https://github.com/emreedonmez/novastore-mobile/actions/runs/48982311715) · [APK artifact](https://github.com/emreedonmez/novastore-mobile/actions/runs/48982311715/artifacts/16619873387) · [Measured test results, APK artifacts and checksums](docs/test-report.md)

The app uses fictional prices and stocks, with no accounts, backend synchronization, analytics, payment or shipping. [Submission files](submission/README.md)

## Author

Emre Dönmez · TNC Group / Software Persona Yazılım / Kariyer Merkezi · 20th cohort · Two-month voluntary internship · Project 4 of 4, Mobile Application Development / Mini Catalog Application.
