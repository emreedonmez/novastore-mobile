import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novastore_mobile/data/catalog_repository.dart';
import 'package:novastore_mobile/models/product.dart';
import 'package:novastore_mobile/state/cart_controller.dart';
import 'package:novastore_mobile/utils/catalog_query.dart';
import 'package:novastore_mobile/utils/currency.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Catalog catalog;
  setUpAll(() async => catalog = await CatalogRepository().load());

  test(
    'bundled JSON has the assigned catalog, prices and image files',
    () async {
      expect(catalog.categories.map((category) => category.name), [
        'Elektronik',
        'Giyim',
        'Kitap',
        'Kozmetik',
        'Ev ve Yaşam',
      ]);
      expect(catalog.products.length, 12);
      expect(
        catalog.byId.values.map(
          (product) => (product.priceKurus, product.stock),
        ),
        [
          (124990, 12),
          (69990, 45),
          (189990, 8),
          (34990, 65),
          (84990, 16),
          (54990, 20),
          (42990, 18),
          (27990, 32),
          (49990, 0),
          (74990, 7),
          (59990, 19),
          (32990, 55),
        ],
      );
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      expect(
        manifest.listAssets(),
        containsAll(catalog.products.map((product) => product.imageAsset)),
      );
    },
  );

  test(
    'product JSON round-trips and stores an immutable specifications map',
    () {
      final original = catalog.products.first.toJson();
      final product = Product.fromJson(original);
      expect(product.toJson(), original);
      expect(
        () => product.specifications['Renk'] = 'Krem',
        throwsUnsupportedError,
      );
      final minimal = {...original}..remove('specifications');
      expect(Product.fromJson(minimal).toJson(), minimal);
    },
  );

  test('rejects missing, incorrect or unsafe product properties', () {
    final original = catalog.products.first.toJson();
    for (final entry in <String, Object?>{
      'id': 'bad/id',
      'categoryId': 'BAD',
      'name': ' ',
      'categoryName': null,
      'priceKurus': 1.5,
      'description': null,
      'stock': -1,
      'imageAsset': 'assets/images/../secret.png',
      'featured': 'true',
      'specifications': ['Renk'],
    }.entries) {
      expect(
        () => Product.fromJson({...original, entry.key: entry.value}),
        throwsFormatException,
        reason: entry.key,
      );
    }
    expect(
      () => Product.fromJson({
        ...original,
        'specifications': {'Renk': 2},
      }),
      throwsFormatException,
    );
    expect(
      () => Product.fromJson({
        ...original,
        'specifications': {' ': 'Krem'},
      }),
      throwsFormatException,
    );
  });

  test('repository rejects malformed input, duplicates and incorrect category references', () {
    final product = catalog.products.first.toJson();
    final category = {'id': 'elektronik', 'name': 'Elektronik'};
    final source = {
      'categories': [category],
      'products': [product],
    };
    for (final invalid in [
      '{',
      '{}',
      jsonEncode({
        ...source,
        'categories': [category, category],
      }),
      jsonEncode({
        ...source,
        'categories': [4],
      }),
      jsonEncode({
        ...source,
        'categories': [
          {'id': 'invalid id', 'name': 'x'},
        ],
      }),
      jsonEncode({
        ...source,
        'products': [4],
      }),
      jsonEncode({
        ...source,
        'products': [product, product],
      }),
      jsonEncode({
        ...source,
        'products': [
          {...product, 'categoryId': 'missing'},
        ],
      }),
      jsonEncode({
        ...source,
        'products': [
          {...product, 'categoryName': 'Giyim'},
        ],
      }),
    ]) {
      expect(
        () => CatalogRepository.parse(invalid),
        throwsFormatException,
        reason: invalid,
      );
    }
    expect(
      CatalogRepository.parse('{"categories":[],"products":[]}').products,
      isEmpty,
    );
  });

  test('search is forgiving of Turkish case, accents and word order', () {
    expect(normalizeSearch('  İIıi ĞÜŞÖÇ  '), 'iiii gusoc');
    expect(
      queryProducts(catalog.products, query: 'tasarimi   ALGORİTMA').single.id,
      'algoritma-tasarimi',
    );
    expect(
      queryProducts(catalog.products, query: 'gunes kremi').single.stock,
      0,
    );
    expect(queryProducts(catalog.products, query: 'bulunmaz'), isEmpty);
    expect(
      queryProducts(
        catalog.products,
        categoryId: 'giyim',
        query: 'tişört',
      ).single.id,
      'basic-tisort',
    );
    expect(
      queryProducts(catalog.products, categoryId: 'kitap', query: 'tişört'),
      isEmpty,
    );
  });

  test('ascending and descending price sorts leave catalog untouched', () {
    final initial = catalog.products.map((p) => p.id).toList();
    final ascending = queryProducts(
      catalog.products,
      order: PriceOrder.ascending,
    );
    final descending = queryProducts(
      catalog.products,
      order: PriceOrder.descending,
    );
    expect(ascending.first.priceKurus, 27990);
    expect(ascending.last.priceKurus, 189990);
    expect(descending.map((p) => p.id), ascending.reversed.map((p) => p.id));
    expect(catalog.products.map((p) => p.id), initial);
  });

  test(
    'TRY formatting uses decimal and grouping separators and exact kuruş',
    () {
      expect(formatTry(0), '₺0,00');
      expect(formatTry(9), '₺0,09');
      expect(formatTry(100000100), '₺1.000.001,00');
      expect(formatTry(124990), '₺1.249,90');
      expect(formatTry(-10100), '−₺101,00');
    },
  );

  group('cart', () {
    late CartController cart;
    late Product headphones;
    setUp(() {
      cart = CartController();
      headphones = catalog.byId['bluetooth-kulaklik']!;
    });
    tearDown(() => cart.dispose());

    test('repeated additions produce one entry and exact totals', () {
      expect(cart.add(headphones, 1), isTrue);
      expect(cart.add(headphones, 2), isTrue);
      expect(cart.add(catalog.byId['basic-tisort']!, 1), isTrue);
      expect(cart.items.length, 2);
      expect(cart.items.first.subtotalKurus, 374970);
      expect(cart.quantityFor(headphones.id), 3);
      expect(cart.itemCount, 4);
      expect(cart.totalKurus, 409960);
    });

    test('cannot add or edit beyond stock and cannot add a sold-out item', () {
      int notifications = 0;
      cart.addListener(() => notifications++);
      expect(cart.add(headphones, 0), isFalse);
      expect(cart.add(headphones, 13), isFalse);
      expect(cart.add(catalog.byId['gunes-kremi']!, 1), isFalse);
      expect(cart.add(headphones, 12), isTrue);
      expect(cart.remainingFor(headphones), 0);
      expect(cart.add(headphones, 1), isFalse);
      expect(cart.setQuantity(headphones.id, 13), isFalse);
      expect(cart.setQuantity(headphones.id, 12), isFalse);
      expect(cart.setQuantity('unknown', 1), isFalse);
      expect(cart.itemCount, 12);
      expect(notifications, 1);
    });

    test(
      'quantity stops at one, removal is explicit and clearing resets totals',
      () {
        cart.add(headphones, 2);
        expect(cart.setQuantity(headphones.id, 1), isTrue);
        expect(cart.setQuantity(headphones.id, 0), isFalse);
        expect(cart.itemCount, 1);
        cart.remove('unknown');
        cart.remove(headphones.id);
        expect(cart.items, isEmpty);
        cart.add(headphones, 1);
        cart.clear();
        cart.clear();
        expect(cart.totalKurus, 0);
        expect(cart.itemCount, 0);
      },
    );
  });
}
