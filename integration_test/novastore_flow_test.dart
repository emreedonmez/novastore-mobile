import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:novastore_mobile/main.dart' as app;

Finder byKey(String value) => find.byKey(ValueKey(value));

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Android catalog, stock rules and shared cart flow', (tester) async {
    app.main();
    await tester.pumpAndSettle();
    expect(find.text('NovaStore'), findsOneWidget);
    await tap(tester, byKey('collection'));
    expect(find.text('12 ürün'), findsOneWidget);
    await tester.enterText(byKey('catalog-search'), 'BLUETOOTH KULAKLIK');
    await tester.pumpAndSettle();
    expect(find.text('1 ürün'), findsOneWidget);
    await tap(tester, byKey('product-bluetooth-kulaklik'));
    expect(find.text('Bluetooth Kulaklık'), findsOneWidget);
    await tap(tester, byKey('add-to-cart'));
    expect(find.byTooltip('Sepetim, 1 adet'), findsOneWidget);
    await tap(tester, byKey('open-cart'));
    await tap(tester, byKey('cart-bluetooth-kulaklik-plus'));
    expect(find.text('₺2.499,80'), findsNWidgets(2));
    await tap(tester, byKey('remove-bluetooth-kulaklik'));
    expect(byKey('empty-cart'), findsOneWidget);
    await binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(byKey('detail-name'), findsOneWidget);
    await binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('1 ürün'), findsOneWidget);
    await tester.enterText(byKey('catalog-search'), 'gunes kremi');
    await tester.pumpAndSettle();
    await tap(tester, byKey('product-gunes-kremi'));
    expect(find.text('Tükendi'), findsOneWidget);
    final add = find.descendant(of: byKey('add-to-cart'), matching: find.byType(FilledButton));
    expect(tester.widget<FilledButton>(add).onPressed, isNull);
    expect(find.byTooltip('Sepetim, 0 adet'), findsOneWidget);
  });
}
