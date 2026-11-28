import 'package:flutter/material.dart';

import 'app/routes.dart';
import 'app/theme.dart';
import 'data/product_repository.dart';
import 'screens/cart_screen.dart';
import 'screens/home_screen.dart';
import 'screens/product_detail_screen.dart';
import 'state/cart.dart';

void main() {
  runApp(const MiniCatalogApp());
}

/// Root widget of the app.
/// It is a StatefulWidget so the cart (CartModel) is created once
/// and disposed when the app closes.
class MiniCatalogApp extends StatefulWidget {
  const MiniCatalogApp({super.key, this.repository});

  /// Can be passed from outside to provide fake data in tests.
  final ProductRepository? repository;

  @override
  State<MiniCatalogApp> createState() => _MiniCatalogAppState();
}

class _MiniCatalogAppState extends State<MiniCatalogApp> {
  final CartModel _cart = CartModel();
  late final ProductRepository _repository =
      widget.repository ?? ProductRepository();

  @override
  void dispose() {
    _cart.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // CartScope sits ABOVE MaterialApp, so every page sees the same cart.
    return CartScope(
      cart: _cart,
      child: MaterialApp(
        title: 'Mini Catalog',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: AppRoutes.home,
        // Named routes
        routes: <String, WidgetBuilder>{
          AppRoutes.home: (_) => HomeScreen(repository: _repository),
          AppRoutes.productDetail: (_) => const ProductDetailScreen(),
          AppRoutes.cart: (_) => const CartScreen(),
        },
      ),
    );
  }
}