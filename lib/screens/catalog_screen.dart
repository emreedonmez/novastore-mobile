// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../data/catalog_repository.dart';
import '../models/product.dart';
import '../state/cart_controller.dart';
import '../theme/nova_theme.dart';
import '../utils/catalog_query.dart';
import '../widgets/catalog_widgets.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({
    super.key,
    required this.catalog,
    required this.cart,
    required this.openCart,
    required this.openProduct,
    this.initialCategory,
    this.focusSearch = false,
  });

  final Catalog catalog;
  final CartController cart;
  final VoidCallback openCart;
  final ValueChanged<Product> openProduct;
  final String? initialCategory;
  final bool focusSearch;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _search = TextEditingController();
  String? _category;
  PriceOrder _order = PriceOrder.catalog;

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _category = null;
    _order = PriceOrder.catalog;
  });

  @override
  Widget build(BuildContext context) {
    final products = queryProducts(
      widget.catalog.products,
      query: _search.text,
      categoryId: _category,
      order: _order,
    );
    final hasFilters =
        _search.text.isNotEmpty ||
        _category != null ||
        _order != PriceOrder.catalog;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog'),
        actions: [
          CartBadge(cart: widget.cart, onPressed: widget.openCart),
          const SizedBox(width: 11),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: ListView(
              key: const ValueKey('catalog-scroll'),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.only(top: 10, bottom: 25),
              children: [
                Padding(
                  padding: pagePadding,
                  child: SearchField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    autofocus: widget.focusSearch,
                  ),
                ),
                const SizedBox(height: 10),
                CategoryFilter(
                  categories: widget.catalog.categories,
                  selected: _category,
                  onSelected: (value) => setState(() => _category = value),
                ),
                Padding(
                  padding: pagePadding,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    runSpacing: 0,
                    spacing: 12,
                    children: [
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          '${products.length} ürün',
                          key: const ValueKey('result-count'),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      PopupMenuButton<PriceOrder>(
                        key: const ValueKey('sort-products'),
                        tooltip: 'Ürünleri sırala',
                        onSelected: (order) => setState(() => _order = order),
                        itemBuilder: (context) => [
                          for (final order in PriceOrder.values)
                            CheckedPopupMenuItem(
                              key: ValueKey('sort-${order.name}'),
                              value: order,
                              checked: order == _order,
                              child: Text(_sortLabel(order)),
                            ),
                        ],
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 13,
                            horizontal: 8,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.swap_vert_rounded,
                                size: 19,
                                color: muted,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                _order == PriceOrder.catalog
                                    ? 'Sırala'
                                    : _sortLabel(_order),
                                style: const TextStyle(
                                  color: ink,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasFilters && products.isNotEmpty)
                  Padding(
                    padding: pagePadding,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton(
                        onPressed: _clear,
                        child: const Text('Filtreleri temizle'),
                      ),
                    ),
                  ),
                if (products.isEmpty)
                  EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'Sonuç bulunamadı',
                    message: 'Başka bir ürün adı dene veya filtreleri temizle.',
                    action: hasFilters
                        ? PrimaryAction(
                            label: 'Filtreleri temizle',
                            onPressed: _clear,
                          )
                        : null,
                  )
                else
                  Padding(
                    padding: pagePadding,
                    child: ProductGrid(
                      products: products,
                      heroPrefix: 'catalog',
                      onProduct: (product) {
                        FocusScope.of(context).unfocus();
                        widget.openProduct(product);
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _sortLabel(PriceOrder order) => switch (order) {
  PriceOrder.catalog => 'Katalog sırası',
  PriceOrder.ascending => 'Artan fiyat',
  PriceOrder.descending => 'Azalan fiyat',
};
