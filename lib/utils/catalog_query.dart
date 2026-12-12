import '../models/product.dart';

enum PriceOrder { catalog, ascending, descending }

String normalizeSearch(String text) => text
    .replaceAll('İ', 'i')
    .toLowerCase()
    .replaceAll('ı', 'i')
    .replaceAll('ş', 's')
    .replaceAll('ğ', 'g')
    .replaceAll('ü', 'u')
    .replaceAll('ö', 'o')
    .replaceAll('ç', 'c')
    .trim();

List<Product> queryProducts(
  List<Product> products, {
  String query = '',
  String? categoryId,
  PriceOrder order = PriceOrder.catalog,
}) {
  final normalized = normalizeSearch(query);
  final terms = normalized.isEmpty
      ? <String>[]
      : normalized.split(RegExp(r'\s+'));
  final result = products.where((product) {
    if (categoryId != null && product.categoryId != categoryId) return false;
    final name = normalizeSearch(product.name);
    return terms.every(name.contains);
  }).toList();

  if (order != PriceOrder.catalog) {
    result.sort((left, right) {
      final byPrice = left.priceKurus.compareTo(right.priceKurus);
      if (byPrice == 0) return left.id.compareTo(right.id);
      return order == PriceOrder.ascending ? byPrice : -byPrice;
    });
  }
  return result;
}
