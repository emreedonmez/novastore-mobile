// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import '../state/cart_controller.dart';
import '../theme/nova_theme.dart';
import '../utils/currency.dart';
import '../widgets/catalog_widgets.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.cart, required this.openCatalog});

  final CartController cart;
  final VoidCallback openCatalog;

  Future<void> _clear(BuildContext context) async {
    final confirmed = await _confirm(
      context,
      title: 'Sepet boşaltılsın mı?',
      message: 'Sepetteki tüm ürünler kaldırılacak.',
      action: 'Sepeti boşalt',
    );
    if (confirmed && context.mounted) cart.clear();
  }

  Future<void> _checkout(BuildContext context) async {
    final confirmed = await _confirm(
      context,
      title: 'Demo sipariş özeti',
      message:
          '${cart.itemCount} adet · ${formatTry(cart.totalKurus)}\nBu bir simülasyondur. Ödeme alınmaz.',
      action: 'Demo siparişi onayla',
    );
    if (!confirmed || !context.mounted) return;
    cart.clear();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Demo sipariş tamamlandı.')));
  }

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String action,
  }) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Vazgeç'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(action),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: cart,
    builder: (context, _) {
      final items = cart.items;
      final text = Theme.of(context).textTheme;
      final tall =
          MediaQuery.sizeOf(context).height >= 500 &&
          MediaQuery.textScalerOf(context).scale(16) <= 23;
      return Scaffold(
        appBar: AppBar(title: const Text('Sepetim')),
        body: SafeArea(
          top: false,
          bottom: !tall || items.isEmpty,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 660),
              child: items.isEmpty
                  ? SingleChildScrollView(
                      child: EmptyState(
                        key: const ValueKey('empty-cart'),
                        icon: Icons.shopping_bag_outlined,
                        title: 'Sepetin boş',
                        message: 'Beğendiğin ürünleri katalogdan sepete ekleyebilirsin.',
                        action: PrimaryAction(
                          label: 'Kataloğu keşfet',
                          onPressed: openCatalog,
                        ),
                      ),
                    )
                  : ListView.builder(
                      key: const ValueKey('cart-list'),
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                      itemCount: items.length + (tall ? 1 : 2),
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                '${cart.itemCount} adet',
                                style: text.titleMedium,
                              ),
                              TextButton(
                                onPressed: () => _clear(context),
                                child: const Text('Sepeti boşalt'),
                              ),
                            ],
                          );
                        }
                        if (index > items.length) return _summary(context);
                        return _CartLine(item: items[index - 1], cart: cart);
                      },
                    ),
            ),
          ),
        ),
        bottomNavigationBar: items.isNotEmpty && tall
            ? Material(
                color: Colors.white,
                child: SafeArea(
                  top: false,
                  child: Center(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 660),
                      child: _summary(context),
                    ),
                  ),
                ),
              )
            : null,
      );
    },
  );

  Widget _summary(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: line)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 14,
            runSpacing: 5,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Toplam', style: text.titleMedium),
              PriceText(
                cart.totalKurus,
                key: const ValueKey('cart-total'),
                style: text.titleLarge,
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text('Demo sipariş · Ödeme alınmaz'),
          const SizedBox(height: 12),
          PrimaryAction(
            label: 'Demo siparişi incele',
            onPressed: () => _checkout(context),
            icon: Icons.receipt_long_outlined,
          ),
        ],
      ),
    );
  }
}

class _CartLine extends StatelessWidget {
  const _CartLine({required this.item, required this.cart});

  final CartItem item;
  final CartController cart;

  @override
  Widget build(BuildContext context) {
    final product = item.product;
    final text = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: const BorderSide(color: line),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 9, 11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: SizedBox.square(
                dimension: 61,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: ProductImage(product: product),
                ),
              ),
              title: Text(product.name, style: text.titleMedium),
              subtitle: Text('${formatTry(product.priceKurus)} / adet'),
              trailing: IconButton(
                key: ValueKey('remove-${product.id}'),
                onPressed: () => cart.remove(product.id),
                tooltip: '${product.name} ürününü kaldır',
                icon: const Icon(Icons.close_rounded),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 7,
              children: [
                QuantitySelector(
                  quantity: item.quantity,
                  maximum: product.stock,
                  onChange: (quantity) =>
                      cart.setQuantity(product.id, quantity),
                  scope: 'cart-${product.id}',
                ),
                Semantics(
                  label: 'Ara toplam',
                  child: PriceText(item.subtotalKurus),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
