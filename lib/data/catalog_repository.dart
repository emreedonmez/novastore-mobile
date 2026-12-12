import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/category.dart';
import '../models/product.dart';

class Catalog {
  Catalog({
    required Iterable<Category> categories,
    required Iterable<Product> products,
  }) : categories = List.unmodifiable(categories),
       products = List.unmodifiable(products),
       byId = Map.unmodifiable({
         for (final product in products) product.id: product,
       });

  final List<Category> categories;
  final List<Product> products;
  final Map<String, Product> byId;
}

class CatalogRepository {
  CatalogRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  static const assetPath = 'assets/data/products.json';

  Future<Catalog> load() async =>
      parse(await _bundle.loadString(assetPath, cache: false));

  static Catalog parse(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, Object?> ||
        decoded['categories'] is! List<Object?> ||
        decoded['products'] is! List<Object?>) {
      throw const FormatException('Katalog yapısı geçersiz.');
    }

    final categories = <String, Category>{};
    for (final entry in decoded['categories']! as List<Object?>) {
      if (entry is! Map<String, Object?>)
        throw const FormatException('Geçersiz kategori kaydı.');
      final category = Category.fromJson(entry);
      if (categories.containsKey(category.id))
        throw const FormatException('Tekrarlanan kategori kimliği.');
      categories[category.id] = category;
    }

    final products = <Product>[];
    final ids = <String>{};
    for (final entry in decoded['products']! as List<Object?>) {
      if (entry is! Map<String, Object?>)
        throw const FormatException('Geçersiz ürün kaydı.');
      final product = Product.fromJson(entry);
      if (!ids.add(product.id))
        throw const FormatException('Tekrarlanan ürün kimliği.');
      if (categories[product.categoryId]?.name != product.categoryName) {
        throw const FormatException('Ürünün kategori referansı geçersiz.');
      }
      products.add(product);
    }
    return Catalog(categories: categories.values, products: products);
  }
}
