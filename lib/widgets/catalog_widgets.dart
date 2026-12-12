import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/product.dart';
import '../state/cart_controller.dart';
import '../theme/nova_theme.dart';
import '../utils/currency.dart';

const pagePadding = EdgeInsets.symmetric(horizontal: 20);

IconData categoryIcon(String id) => switch (id) {
  'elektronik' => Icons.headphones_outlined,
  'giyim' => Icons.checkroom_outlined,
  'kitap' => Icons.menu_book_outlined,
  'kozmetik' => Icons.spa_outlined,
  'ev-yasam' => Icons.chair_outlined,
  _ => Icons.grid_view_rounded,
};

class CartBadge extends StatelessWidget {
  const CartBadge({super.key, required this.cart, required this.onPressed});

  final CartController cart;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: cart,
    builder: (context, _) {
      final count = cart.itemCount;
      return IconButton(
        key: const ValueKey('open-cart'),
        tooltip: 'Sepetim, $count adet',
        onPressed: onPressed,
        icon: Badge.count(
          backgroundColor: leaf,
          textColor: ink,
          count: count,
          isLabelVisible: count > 0,
          child: const Icon(Icons.shopping_bag_outlined),
        ),
      );
    },
  );
}

class Brand extends StatelessWidget {
  const Brand({super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      DecoratedBox(
        decoration: BoxDecoration(
          color: ink,
          borderRadius: BorderRadius.circular(9),
        ),
        child: const SizedBox.square(
          dimension: 32,
          child: CustomPaint(painter: _NovaMark()),
        ),
      ),
      const SizedBox(width: 10),
      Flexible(
        child: Text(
          'NovaStore',
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontSize: 24, letterSpacing: -.9),
        ),
      ),
    ],
  );
}

class _NovaMark extends CustomPainter {
  const _NovaMark();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    const inset = 7.0;
    final mark = Path()
      ..moveTo(center.dx, inset)
      ..quadraticBezierTo(
        center.dx + 2,
        center.dy - 2,
        size.width - inset,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx + 2,
        center.dy + 2,
        center.dx,
        size.height - inset,
      )
      ..quadraticBezierTo(center.dx - 2, center.dy + 2, inset, center.dy)
      ..quadraticBezierTo(center.dx - 2, center.dy - 2, center.dx, inset)
      ..close();
    canvas.drawPath(mark, Paint()..color = leaf);
  }

  @override
  bool shouldRepaint(covariant _NovaMark oldDelegate) => false;
}

class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.product, this.heroPrefix});

  final Product product;
  final String? heroPrefix;

  @override
  Widget build(BuildContext context) {
    final image = ColoredBox(
      color: const Color(0xFFE8ECDF),
      child: Image.asset(
        product.imageAsset,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => const Center(
          child: Icon(Icons.image_not_supported_outlined, color: muted),
        ),
      ),
    );
    final prefix = heroPrefix;
    return prefix == null || MediaQuery.disableAnimationsOf(context)
        ? image
        : Hero(tag: '$prefix/${product.id}', child: image);
  }
}

class PriceText extends StatelessWidget {
  const PriceText(this.kurus, {super.key, this.style});

  final int kurus;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text(
    formatTry(kurus),
    style: style ?? Theme.of(context).textTheme.titleMedium,
  );
}

class StockIndicator extends StatelessWidget {
  const StockIndicator(this.stock, {super.key, this.detailed = false});

  final int stock;
  final bool detailed;

  static String labelFor(int stock, {bool detailed = false}) {
    if (stock == 0) return 'Tükendi';
    if (detailed) return 'Stokta $stock adet';
    return stock <= 8 ? 'Son $stock adet' : 'Stokta';
  }

  @override
  Widget build(BuildContext context) {
    final color = stock == 0 || stock <= 8 ? clay : muted;
    final icon = stock == 0
        ? Icons.remove_circle_outline
        : (stock <= 8 ? Icons.timelapse_rounded : Icons.check_circle_outline);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 14),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            labelFor(stock, detailed: detailed),
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.heroPrefix,
    required this.onTap,
  });

  final Product product;
  final String heroPrefix;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    elevation: 0,
    color: Colors.white,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(17),
      side: const BorderSide(color: line),
    ),
    child: InkWell(
      key: ValueKey('product-${product.id}'),
      onTap: onTap,
      child: LayoutBuilder(
        builder: (context, constraints) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1.2,
              child: ProductImage(product: product, heroPrefix: heroPrefix),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(11, 8, 9, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.categoryName,
                    style: Theme.of(context).textTheme.labelMedium
                        ?.copyWith(color: muted),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    product.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  PriceText(product.priceKurus),
                  const SizedBox(height: 5),
                  StockIndicator(product.stock),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class ProductGrid extends StatelessWidget {
  const ProductGrid({
    super.key,
    required this.products,
    required this.heroPrefix,
    required this.onProduct,
  });

  final List<Product> products;
  final String heroPrefix;
  final ValueChanged<Product> onProduct;

  double _detailsHeight(BuildContext context, double width) {
    final text = Theme.of(context).textTheme;
    final defaults = DefaultTextStyle.of(context).style;
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );

    double measure(String value, TextStyle? style, double available) {
      painter.text = TextSpan(text: value, style: defaults.merge(style));
      painter.layout(maxWidth: available);
      return painter.height;
    }

    final available = width - 20;
    var maximum = 0.0;
    for (final product in products) {
      final stock = measure(
        StockIndicator.labelFor(product.stock),
        text.labelMedium,
        available - 18,
      );
      final height =
          measure(product.categoryName, text.labelMedium, available) +
          measure(product.name, text.titleMedium, available) +
          measure(formatTry(product.priceKurus), text.titleMedium, available) +
          math.max(14.0, stock);
      maximum = math.max(maximum, height);
    }
    painter.dispose();
    // 34 px of padding and gaps, with room for text metric rounding.
    return maximum.ceilToDouble() + 38;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final scaler = MediaQuery.textScalerOf(context);
      final scale = scaler.scale(16) / 16;
      final minWidth = math.max(132.0, 130 * scale);
      final columns = math.max(
        1,
        math.min(5, ((width + 12) / (minWidth + 12)).floor()),
      );
      final cardWidth = (width - (columns - 1) * 12) / columns;
      return GridView.builder(
        key: ValueKey('grid-$heroPrefix'),
        shrinkWrap: true,
        primary: false,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          mainAxisExtent: cardWidth / 1.2 + _detailsHeight(context, cardWidth),
        ),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return ProductCard(
            product: product,
            heroPrefix: heroPrefix,
            onTap: () => onProduct(product),
          );
        },
      );
    },
  );
}

class CategoryFilter extends StatelessWidget {
  const CategoryFilter({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  final List<Category> categories;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: pagePadding,
    child: Row(
      spacing: 8,
      children: [
        _chip(null, 'Tümü'),
        for (final category in categories) _chip(category.id, category.name),
      ],
    ),
  );

  Widget _chip(String? id, String label) => ChoiceChip(
    key: ValueKey('filter-${id ?? 'all'}'),
    label: Text(label),
    selected: selected == id,
    showCheckmark: false,
    selectedColor: leaf,
    onSelected: (_) => onSelected(id),
  );
}

class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    this.controller,
    this.onChanged,
    this.onTap,
    this.autofocus = false,
  });

  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    if (onTap != null) {
      return OutlinedButton.icon(
        key: const ValueKey('home-search'),
        onPressed: onTap,
        icon: const Icon(Icons.search_rounded, size: 22),
        label: const Text('Ürün ara'),
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: muted,
          alignment: AlignmentDirectional.centerStart,
          minimumSize: const Size.fromHeight(52),
          padding: const EdgeInsets.symmetric(horizontal: 15),
          side: const BorderSide(color: line),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    }
    return TextField(
      key: const ValueKey('catalog-search'),
      controller: controller,
      onChanged: onChanged,
      autofocus: autofocus,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Ürün ara',
        labelText: 'Ürün ara',
        floatingLabelBehavior: FloatingLabelBehavior.never,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: controller?.text.isNotEmpty == true
            ? IconButton(
                tooltip: 'Aramayı sil',
                onPressed: () {
                  controller?.clear();
                  onChanged?.call('');
                },
                icon: const Icon(Icons.close),
              )
            : null,
      ),
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {super.key, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    runSpacing: 4,
    spacing: 12,
    children: [
      Semantics(
        header: true,
        child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
      ),
      if (action case final widget?) widget,
    ],
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 36, 28, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                color: leaf,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 37, color: ink),
            ),
            const SizedBox(height: 23),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: 9),
            Text(message, textAlign: TextAlign.center),
            if (action case final widget?) ...[
              const SizedBox(height: 25),
              widget,
            ],
          ],
        ),
      ),
    ),
  );
}

class QuantitySelector extends StatelessWidget {
  const QuantitySelector({
    super.key,
    required this.quantity,
    required this.maximum,
    required this.onChange,
    required this.scope,
  });

  final int quantity;
  final int maximum;
  final ValueChanged<int> onChange;
  final String scope;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          key: ValueKey('$scope-minus'),
          tooltip: 'Adedi azalt',
          onPressed: quantity > 1 ? () => onChange(quantity - 1) : null,
          icon: const Icon(Icons.remove_rounded, size: 19),
        ),
        Semantics(
          label: 'Adet',
          child: Text(
            '$quantity',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          key: ValueKey('$scope-plus'),
          tooltip: 'Adedi artır',
          onPressed: quantity < maximum ? () => onChange(quantity + 1) : null,
          icon: const Icon(Icons.add_rounded, size: 19),
        ),
      ],
    ),
  );
}

class PrimaryAction extends StatelessWidget {
  const PrimaryAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => icon == null
      ? FilledButton(
          onPressed: onPressed,
          child: Text(label, textAlign: TextAlign.center),
        )
      : FilledButton.icon(
          onPressed: onPressed,
          icon: Icon(icon),
          label: Text(label, textAlign: TextAlign.center),
        );
}
