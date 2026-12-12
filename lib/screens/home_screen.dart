import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../data/catalog_repository.dart';
import '../models/product.dart';
import '../state/cart_controller.dart';
import '../theme/nova_theme.dart';
import '../widgets/catalog_widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.catalog,
    required this.cart,
    required this.openCatalog,
    required this.openProduct,
    required this.openCart,
  });

  final Catalog catalog;
  final CartController cart;
  final void Function({String? categoryId, bool search}) openCatalog;
  final ValueChanged<Product> openProduct;
  final VoidCallback openCart;

  @override
  Widget build(BuildContext context) {
    final featured = catalog.products
        .where((product) => product.featured)
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Brand(),
        actions: [
          CartBadge(cart: cart, onPressed: openCart),
          const SizedBox(width: 11),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: ListView(
              key: const ValueKey('home-scroll'),
              padding: const EdgeInsets.only(top: 10, bottom: 24),
              children: [
                Padding(
                  padding: pagePadding,
                  child: SearchField(onTap: () => openCatalog(search: true)),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: pagePadding,
                  child: _CollectionBanner(onTap: openCatalog),
                ),
                const SizedBox(height: 20),
                const Padding(
                  padding: pagePadding,
                  child: SectionHeading('Kategoriler'),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: pagePadding,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 7,
                    children: [
                      for (final category in catalog.categories)
                        _CategoryShortcut(
                          key: ValueKey('category-${category.id}'),
                          name: category.name,
                          icon: categoryIcon(category.id),
                          onTap: () => openCatalog(categoryId: category.id),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 15),
                Padding(
                  padding: pagePadding,
                  child: SectionHeading(
                    'Öne çıkanlar',
                    action: TextButton(
                      key: const ValueKey('view-all'),
                      onPressed: openCatalog,
                      child: const Text('Tümünü gör'),
                    ),
                  ),
                ),
                Padding(
                  padding: pagePadding,
                  child: ProductGrid(
                    products: featured,
                    heroPrefix: 'home',
                    onProduct: openProduct,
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

class _CollectionBanner extends StatelessWidget {
  const _CollectionBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final largeText = MediaQuery.textScalerOf(context).scale(16) > 20;
      final textWidth = largeText
          ? constraints.maxWidth - 36
          : math.max(155.0, constraints.maxWidth * .55);
      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(
              child: ColoredBox(
                color: const Color(0xFFDCE6CA),
                child: Image.asset(
                  'assets/images/collection.webp',
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: largeText
                        ? [const Color(0xFFF0F3E8), const Color(0xDDE8EFDB)]
                        : [
                            const Color(0xFFE5ECD8),
                            const Color(0xABE5ECD8),
                            const Color(0x00E5ECD8),
                          ],
                    stops: largeText ? null : const [0.0, .43, .68],
                  ),
                ),
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(17, 19, 0, 14),
                child: SizedBox(
                  width: textWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          'Günlük hayatın\nözenli seçkisi',
                          style: Theme.of(context).textTheme.displaySmall
                              ?.copyWith(
                                fontSize: constraints.maxWidth < 300 ? 25 : 29,
                              ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      FilledButton(
                        key: const ValueKey('collection'),
                        onPressed: onTap,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                        ),
                        child: const Text('Keşfet'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _CategoryShortcut extends StatelessWidget {
  const _CategoryShortcut({
    super.key,
    required this.name,
    required this.icon,
    required this.onTap,
  });

  final String name;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.labelMedium
        ?.copyWith(color: ink, fontWeight: FontWeight.w600);
    final width = math.max(
      65.0,
      MediaQuery.textScalerOf(context).scale(12) * 5.35,
    );
    return SizedBox(
      width: width,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 1),
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF1E7),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(icon, size: 23, color: ink),
                ),
                const SizedBox(height: 6),
                Text(name, style: labelStyle, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
