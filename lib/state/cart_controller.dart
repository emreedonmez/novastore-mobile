import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

class CartController extends ChangeNotifier {
  final _items = <String, CartItem>{};

  List<CartItem> get items => List.unmodifiable(_items.values);
  int get itemCount =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);
  int get totalKurus =>
      _items.values.fold(0, (sum, item) => sum + item.subtotalKurus);

  int quantityFor(String id) => _items[id]?.quantity ?? 0;

  int remainingFor(Product product) {
    final stock = (_items[product.id]?.product ?? product).stock;
    return stock - quantityFor(product.id);
  }

  bool add(Product product, int quantity) {
    if (quantity < 1 || quantity > remainingFor(product)) return false;
    final current = _items[product.id];
    _items[product.id] = CartItem(
      current?.product ?? product,
      (current?.quantity ?? 0) + quantity,
    );
    notifyListeners();
    return true;
  }

  bool setQuantity(String id, int quantity) {
    final item = _items[id];
    if (item == null ||
        quantity < 1 ||
        quantity > item.product.stock ||
        quantity == item.quantity) {
      return false;
    }
    _items[id] = CartItem(item.product, quantity);
    notifyListeners();
    return true;
  }

  void remove(String id) {
    if (_items.remove(id) != null) notifyListeners();
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }
}
