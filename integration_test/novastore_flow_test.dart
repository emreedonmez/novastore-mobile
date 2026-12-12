// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:novastore_mobile/main.dart' as app;

Finder byKey(String value) => find.byKey(ValueKey(value));

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const captureScreens = bool.fromEnvironment('CAPTURE_SCREENS');
  Future<void> capture(WidgetTester tester, String name) async {
    if (!captureScreens) return;
    final images = find.byType(Image).evaluate().toList();
    await Future.wait([
      for (final element in images)
        precacheImage((element.widget as Image).image, element),
    ]);
    await tester.pumpAndSettle();
    await binding.takeScreenshot(name);
  }

  testWidgets('Android catalog, stock rules and shared cart flow', (
    tester,
  ) async {
    app.main();
    await tester.pumpAndSettle();
    expect(find.text('NovaStore'), findsOneWidget);
    if (captureScreens) {
      await binding.convertFlutterSurfaceToImage();
      await tester.pumpAndSettle();
    }
    await capture(tester, '01-Home');
    await tap(tester, byKey('collection'));
    expect(find.text('12 ürün'), findsOneWidget);
    await capture(tester, '02-Product-List');
    await tester.enterText(byKey('catalog-search'), 'BLUETOOTH KULAKLIK');
    await tester.pumpAndSettle();
    expect(find.text('1 ürün'), findsOneWidget);
    await tap(tester, byKey('product-bluetooth-kulaklik'));
    expect(find.text('Bluetooth Kulaklık'), findsOneWidget);
    await capture(tester, '03-Product-Detail');
    await tap(tester, byKey('add-to-cart'));
    expect(find.byTooltip('Sepetim, 1 adet'), findsOneWidget);
    await tap(tester, byKey('open-cart'));
    await tap(tester, byKey('cart-bluetooth-kulaklik-plus'));
    expect(find.text('₺2.499,80'), findsNWidgets(2));
    await capture(tester, '04-Shopping-Cart');
    await tap(tester, byKey('remove-bluetooth-kulaklik'));
    expect(byKey('empty-cart'), findsOneWidget);
    await capture(tester, '05-Empty-Cart');
    await binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(byKey('detail-name'), findsOneWidget);
    await binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('1 ürün'), findsOneWidget);
    await capture(tester, 'qa-search-result');
    await tester.enterText(byKey('catalog-search'), 'no-such-product');
    await tester.pumpAndSettle();
    expect(find.text('Sonuç bulunamadı'), findsOneWidget);
    await capture(tester, 'qa-no-results');
    await tester.enterText(byKey('catalog-search'), 'gunes kremi');
    await tester.pumpAndSettle();
    await tap(tester, byKey('product-gunes-kremi'));
    expect(find.text('Tükendi'), findsOneWidget);
    await capture(tester, 'qa-out-of-stock');
    final add = find.descendant(
      of: byKey('add-to-cart'),
      matching: find.byType(FilledButton),
    );
    expect(tester.widget<FilledButton>(add).onPressed, isNull);
    expect(find.byTooltip('Sepetim, 0 adet'), findsOneWidget);
  });
}
