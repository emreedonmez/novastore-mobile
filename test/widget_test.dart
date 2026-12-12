// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novastore_mobile/app.dart';
import 'package:novastore_mobile/data/catalog_repository.dart';

Finder key(String value) => find.byKey(ValueKey(value));

class _Observer extends NavigatorObserver {
  RouteSettings? detail;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route.settings.name == '/product') detail = route.settings;
  }
}

class _RetryRepository extends CatalogRepository {
  _RetryRepository(this.catalog, {this.empty = false});
  final Catalog catalog;
  final bool empty;
  int calls = 0;

  @override
  Future<Catalog> load() async {
    if (calls++ > 0) return catalog;
    if (empty) return Catalog(categories: [], products: []);
    throw const FormatException('test');
  }
}

Future<void> launch(
  WidgetTester tester, {
  NavigatorObserver? observer,
  CatalogRepository? repository,
}) async {
  // Asset loading and image decoding use the real Flutter test bundle.
  await tester.runAsync(() async {
    await tester.pumpWidget(
      NovaStoreApp(
        repository: repository,
        navigatorObservers: [if (observer != null) observer],
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 80));
  });
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'home features real products and opens the matching filtered catalog',
    (tester) async {
      await launch(tester);
      expect(find.text('NovaStore'), findsOneWidget);
      expect(key('product-bluetooth-kulaklik'), findsOneWidget);
      await tap(tester, key('category-giyim'));
      expect(find.text('Katalog'), findsOneWidget);
      expect(find.text('2 ürün'), findsOneWidget);
      expect(key('product-basic-tisort'), findsOneWidget);
      expect(key('product-kablosuz-mouse'), findsNothing);
    },
  );

  testWidgets(
    'home search focuses catalog; Turkish query, no results and reset work',
    (tester) async {
      await launch(tester);
      await tap(tester, key('home-search'));
      final search = tester.widget<TextField>(key('catalog-search'));
      expect(search.autofocus, isTrue);
      await tester.enterText(key('catalog-search'), 'kablosuz MOUSE');
      await tester.pumpAndSettle();
      expect(find.text('1 ürün'), findsOneWidget);
      expect(key('product-kablosuz-mouse'), findsOneWidget);
      await tester.enterText(key('catalog-search'), 'koşu ayakkabısı');
      await tester.pumpAndSettle();
      expect(find.text('Sonuç bulunamadı'), findsOneWidget);
      await tap(tester, find.text('Filtreleri temizle'));
      expect(find.text('12 ürün'), findsOneWidget);
    },
  );

  testWidgets(
    'route settings carry arguments; detail and shared cart state stay synchronized',
    (tester) async {
      final observer = _Observer();
      await launch(tester, observer: observer);
      await tap(tester, key('collection'));
      await tap(tester, key('product-bluetooth-kulaklik'));
      expect(observer.detail?.arguments, isNotNull);
      expect(
        tester.widget<Text>(key('detail-name')).data,
        'Bluetooth Kulaklık',
      );
      await tap(tester, key('detail-plus'));
      await tap(tester, key('add-to-cart'));
      expect(find.byTooltip('Sepetim, 2 adet'), findsOneWidget);
      await tap(tester, key('open-cart'));
      expect(find.text('₺2.499,80'), findsNWidgets(2));
      await tap(tester, key('cart-bluetooth-kulaklik-plus'));
      expect(find.text('₺3.749,70'), findsNWidgets(2));
      await tap(tester, key('remove-bluetooth-kulaklik'));
      expect(key('empty-cart'), findsOneWidget);
      await tap(tester, find.text('Kataloğu keşfet'));
      expect(find.text('Katalog'), findsOneWidget);
      expect(find.byTooltip('Sepetim, 0 adet'), findsOneWidget);
    },
  );

  testWidgets(
    'catalog filter survives system back and zero stock disables adding',
    (tester) async {
      await launch(tester);
      await tap(tester, key('collection'));
      await tester.enterText(key('catalog-search'), 'gunes kremi');
      await tester.pumpAndSettle();
      await tap(tester, key('product-gunes-kremi'));
      expect(find.text('Stokta yok'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.descendant(
                of: key('add-to-cart'),
                matching: find.byType(FilledButton),
              ),
            )
            .onPressed,
        isNull,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(key('catalog-search')).controller?.text,
        'gunes kremi',
      );
      expect(find.text('1 ürün'), findsOneWidget);
    },
  );

  testWidgets('detail and cart both respect the remaining stock limit', (
    tester,
  ) async {
    await launch(tester);
    await tap(tester, key('collection'));
    await tester.enterText(key('catalog-search'), 'masa lambası');
    await tester.pumpAndSettle();
    await tap(tester, key('product-led-masa-lambasi'));
    for (int i = 0; i < 6; i++) {
      await tap(tester, key('detail-plus'));
    }
    expect(tester.widget<IconButton>(key('detail-plus')).onPressed, isNull);
    await tap(tester, key('add-to-cart'));
    expect(find.text('Sepetteki adet stok sınırında'), findsOneWidget);
    await tap(tester, key('open-cart'));
    expect(
      tester.widget<IconButton>(key('cart-led-masa-lambasi-plus')).onPressed,
      isNull,
    );
    await tap(tester, key('cart-led-masa-lambasi-minus'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Sepete ekle'), findsOneWidget);
    expect(tester.widget<IconButton>(key('detail-plus')).onPressed, isNull);
  });

  testWidgets('cart only clears after explicit confirmation', (tester) async {
    await launch(tester);
    await tap(tester, key('product-bluetooth-kulaklik'));
    await tap(tester, key('add-to-cart'));
    await tap(tester, key('open-cart'));
    await tap(tester, find.text('Sepeti boşalt'));
    await tap(tester, find.text('Vazgeç'));
    expect(key('cart-total'), findsOneWidget);
    await tap(tester, find.text('Demo siparişi incele'));
    expect(find.text('Demo sipariş özeti'), findsOneWidget);
    await tap(tester, find.text('Demo siparişi onayla'));
    expect(key('empty-cart'), findsOneWidget);
  });

  testWidgets('loading errors and empty data are recoverable', (tester) async {
    final catalog = await tester.runAsync(() => CatalogRepository().load());
    for (final empty in [false, true]) {
      await tester.pumpWidget(const SizedBox.shrink());
      await launch(
        tester,
        repository: _RetryRepository(catalog!, empty: empty),
      );
      expect(
        find.text(empty ? 'Katalog boş' : 'Katalog yüklenemedi'),
        findsOneWidget,
      );
      await tap(tester, find.text('Tekrar dene'));
      expect(find.text('NovaStore'), findsOneWidget);
    }
  });

  testWidgets('catalog sort can switch direction and clear', (tester) async {
    await launch(tester);
    await tap(tester, key('collection'));
    await tap(tester, key('sort-products'));
    await tap(tester, key('sort-ascending'));
    expect(
      tester.getTopLeft(key('product-yuz-temizleme-jeli')).dy,
      lessThan(tester.getTopLeft(key('product-mekanik-klavye')).dy),
    );
    await tap(tester, key('sort-products'));
    await tap(tester, key('sort-descending'));
    expect(
      tester.getTopLeft(key('product-mekanik-klavye')).dy,
      lessThan(tester.getTopLeft(key('product-yuz-temizleme-jeli')).dy),
    );
  });

  for (final size in [
    const Size(320, 640),
    const Size(360, 780),
    const Size(390, 830),
    const Size(412, 850),
    const Size(480, 850),
    const Size(600, 900),
    const Size(640, 320),
  ]) {
    testWidgets('screens fit at ${size.width} × ${size.height}', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      tester.platformDispatcher.textScaleFactorTestValue = size.width <= 360
          ? 2.0
          : 1.0;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await launch(tester);
      expect(tester.takeException(), isNull);
      await tap(tester, key('collection'));
      expect(tester.takeException(), isNull);
      await tap(tester, key('product-bluetooth-kulaklik'));
      expect(tester.takeException(), isNull);
      final addButton = key('add-to-cart');
      if (addButton.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          addButton,
          260,
          scrollable: find.descendant(
            of: key('detail-scroll'),
            matching: find.byType(Scrollable),
          ),
        );
      }
      await tap(tester, addButton);
      await tap(tester, key('open-cart'));
      expect(key('cart-list'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
