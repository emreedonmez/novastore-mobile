// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'data/catalog_repository.dart';
import 'models/product.dart';
import 'screens/cart_screen.dart';
import 'screens/catalog_screen.dart';
import 'screens/home_screen.dart';
import 'screens/product_detail_screen.dart';
import 'state/cart_controller.dart';
import 'theme/nova_theme.dart';
import 'widgets/catalog_widgets.dart';

class NovaStoreApp extends StatefulWidget {
  const NovaStoreApp({
    super.key,
    this.repository,
    this.navigatorObservers = const [],
  });

  final CatalogRepository? repository;
  final List<NavigatorObserver> navigatorObservers;

  @override
  State<NovaStoreApp> createState() => _NovaStoreAppState();
}

class _NovaStoreAppState extends State<NovaStoreApp> {
  final _cart = CartController();
  late final CatalogRepository _repository;
  late Future<Catalog> _catalog;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? CatalogRepository();
    _catalog = _repository.load();
  }

  @override
  void dispose() {
    _cart.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'NovaStore',
    debugShowCheckedModeBanner: false,
    theme: novaTheme(),
    navigatorObservers: widget.navigatorObservers,
    home: FutureBuilder<Catalog>(
      future: _catalog,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                semanticsLabel: 'Katalog yükleniyor',
              ),
            ),
          );
        }
        final catalog = snapshot.data;
        if (snapshot.hasError || catalog == null || catalog.products.isEmpty) {
          final failed = snapshot.hasError || catalog == null;
          return Scaffold(
            appBar: AppBar(title: const Brand()),
            body: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  child: EmptyState(
                    icon: failed
                        ? Icons.error_outline
                        : Icons.inventory_2_outlined,
                    title: failed ? 'Katalog yüklenemedi' : 'Katalog boş',
                    message: failed
                        ? 'Yerel katalog dosyası okunamadı.'
                        : 'Katalogda henüz ürün bulunmuyor.',
                    action: PrimaryAction(
                      label: 'Tekrar dene',
                      onPressed: () {
                        final nextCatalog = _repository.load();
                        setState(() {
                          _catalog = nextCatalog;
                        });
                      },
                    ),
                  ),
                ),
              ),
            ),
          );
        }
        return _Store(catalog: catalog, cart: _cart);
      },
    ),
  );
}

class _DetailArgs {
  const _DetailArgs(this.productId, this.heroPrefix);

  final String productId;
  final String heroPrefix;
}

class _Store extends StatefulWidget {
  const _Store({required this.catalog, required this.cart});

  final Catalog catalog;
  final CartController cart;

  @override
  State<_Store> createState() => _StoreState();
}

class _StoreState extends State<_Store> {
  final _activeRoutes = <String>{};

  Future<void> _push(
    String name,
    WidgetBuilder builder, {
    Object? arguments,
  }) async {
    if (!_activeRoutes.add(name)) return;
    final route = MaterialPageRoute<void>(
      settings: RouteSettings(name: name, arguments: arguments),
      builder: builder,
    );
    try {
      await Navigator.of(context).push(route);
      await route.completed;
    } finally {
      _activeRoutes.remove(name);
    }
  }

  void _catalog({String? categoryId, bool search = false}) {
    if (_activeRoutes.contains('/catalog')) {
      Navigator.of(context).popUntil(ModalRoute.withName('/catalog'));
      return;
    }
    _push(
      '/catalog',
      (_) => CatalogScreen(
        catalog: widget.catalog,
        cart: widget.cart,
        initialCategory: categoryId,
        focusSearch: search,
        openCart: _cart,
        openProduct: (product) => _detail(product, 'catalog'),
      ),
    );
  }

  void _cart() {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    _push(
      '/cart',
      (_) => CartScreen(
        cart: widget.cart,
        openCatalog: () {
          if (!_activeRoutes.contains('/catalog'))
            Navigator.of(context).popUntil((route) => route.isFirst);
          _catalog();
        },
      ),
    );
  }

  void _detail(Product product, String heroPrefix) {
    _push('/product', (context) {
      final args = ModalRoute.of(context)?.settings.arguments;
      final found = args is _DetailArgs
          ? widget.catalog.byId[args.productId]
          : null;
      if (found == null || args is! _DetailArgs) {
        return Scaffold(
          appBar: AppBar(title: const Text('Ürün detayı')),
          body: const SafeArea(
            child: EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'Ürün bulunamadı',
              message: 'Kataloğa dönüp bir ürün seç.',
            ),
          ),
        );
      }
      return ProductDetailScreen(
        product: found,
        cart: widget.cart,
        openCart: _cart,
        heroPrefix: args.heroPrefix,
      );
    }, arguments: _DetailArgs(product.id, heroPrefix));
  }

  @override
  Widget build(BuildContext context) => HomeScreen(
    catalog: widget.catalog,
    cart: widget.cart,
    openCatalog: _catalog,
    openProduct: (product) => _detail(product, 'home'),
    openCart: _cart,
  );
}
