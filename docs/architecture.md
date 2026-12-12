# Architecture

`main.dart` starts `NovaStoreApp`. Its FutureBuilder loads one bundled JSON asset using CatalogRepository and shows loading, recoverable error, or empty catalog states. The repository rejects invalid fields, duplicate identifiers and mismatched category references. Product, Category and CartItem are immutable. The catalog exposes an immutable product list, category list and product lookup map.

Home opens the catalog with an initial category or opens its search field directly. Both grids call Navigator.push with MaterialPageRoute. The detail route reads typed arguments from ModalRoute.settings, resolves a stable product ID against the catalog and handles invalid arguments. The cart returns to the existing catalog route when present. A route guard prevents repeat taps from pushing duplicate destinations. Product images use Hero when system animations are enabled.

A single CartController owns quantities across routes. A map keyed by product ID prevents duplicate lines. Decreasing stops at one. Removal and cart clearing are explicit. Cart badges and controls listen to the same ChangeNotifier. Total and line subtotals use integer kuruş. Cart contents reset when the application process restarts.

Product images and catalog data are bundled. The app uses no API, analytics or runtime external assets. Checkout shows a demo summary, clears only after confirmation and accepts no payment.
