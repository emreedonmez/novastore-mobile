// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/product.dart';
import '../state/cart_controller.dart';
import '../theme/nova_theme.dart';
import '../widgets/catalog_widgets.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.cart,
    required this.openCart,
    required this.heroPrefix,
  });

  final Product product;
  final CartController cart;
  final VoidCallback openCart;
  final String heroPrefix;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;

  void _add(int quantity) {
    final added = widget.cart.add(widget.product, quantity);
    if (added) setState(() => _quantity = 1);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added
                ? '$quantity adet sepete eklendi.'
                : 'Stok sınırı nedeniyle ürün eklenemedi.',
          ),
          action: added
              ? SnackBarAction(label: 'Sepete git', onPressed: widget.openCart)
              : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final text = Theme.of(context).textTheme;
    final compact =
        MediaQuery.sizeOf(context).height < 500 ||
        MediaQuery.textScalerOf(context).scale(16) > 23;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ürün detayı'),
        actions: [
          CartBadge(cart: widget.cart, onPressed: widget.openCart),
          const SizedBox(width: 11),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: compact,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660),
            child: ListView(
              key: const ValueKey('detail-scroll'),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: AspectRatio(
                    aspectRatio: MediaQuery.sizeOf(context).height < 660
                        ? 1.55
                        : 1.18,
                    child: ProductImage(
                      product: product,
                      heroPrefix: widget.heroPrefix,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  product.categoryName,
                  style: text.labelLarge?.copyWith(color: muted),
                ),
                const SizedBox(height: 4),
                Semantics(
                  header: true,
                  child: Text(
                    product.name,
                    key: const ValueKey('detail-name'),
                    style: text.displaySmall,
                  ),
                ),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 14,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    PriceText(product.priceKurus, style: text.titleLarge),
                    StockIndicator(product.stock, detailed: true),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  product.description,
                  style: text.bodyMedium?.copyWith(fontSize: 15),
                ),
                if (product.specifications.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  const Divider(),
                  const SizedBox(height: 12),
                  Semantics(
                    header: true,
                    child: Text('Ürün bilgileri', style: text.titleMedium),
                  ),
                  const SizedBox(height: 7),
                  for (final entry in product.specifications.entries)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(child: Text(entry.key)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              entry.value,
                              textAlign: TextAlign.end,
                              style: text.bodyMedium?.copyWith(color: ink),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
                if (compact) ...[const SizedBox(height: 18), _actions()],
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: compact
          ? null
          : Material(
              color: canvas,
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 9, 20, 4),
                  child: Center(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: _actions(),
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _actions() => ListenableBuilder(
    listenable: widget.cart,
    builder: (context, _) {
      final remaining = widget.cart.remainingFor(widget.product);
      if (remaining == 0) {
        return SizedBox(
          width: double.infinity,
          child: PrimaryAction(
            key: const ValueKey('add-to-cart'),
            label: widget.product.stock == 0
                ? 'Stokta yok'
                : 'Sepetteki adet stok sınırında',
            onPressed: null,
            icon: Icons.shopping_bag_outlined,
          ),
        );
      }
      final quantity = _quantity.clamp(1, remaining);
      final selector = QuantitySelector(
        quantity: quantity,
        maximum: remaining,
        onChange: (value) => setState(() => _quantity = value),
        scope: 'detail',
      );
      final action = PrimaryAction(
        key: const ValueKey('add-to-cart'),
        label: 'Sepete ekle',
        onPressed: () => _add(quantity),
        icon: Icons.shopping_bag_outlined,
      );
      return LayoutBuilder(
        builder: (context, constraints) {
          final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
          if (constraints.maxWidth < 293 * scale) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: selector,
                ),
                const SizedBox(height: 9),
                action,
              ],
            );
          }
          return Row(
            children: [
              selector,
              const SizedBox(width: 12),
              Expanded(child: action),
            ],
          );
        },
      );
    },
  );
}
