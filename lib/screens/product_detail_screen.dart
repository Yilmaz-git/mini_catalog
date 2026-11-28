import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../models/product.dart';
import '../state/cart.dart';
import '../widgets/cart_icon_button.dart';
import '../widgets/product_image.dart';
import '../widgets/spec_chip.dart';
import 'cart_screen.dart';

/// Product detail page.
/// Receives the product to show through Route Arguments:
///   Navigator.pushNamed(context, AppRoutes.productDetail, arguments: product)
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  /// How many times the product was added while this page was open.
  /// Sent back to the previous page with Navigator.pop.
  int _addedCount = 0;

  void _addToCart(Product product) {
    CartScope.read(context).add(product);
    setState(() => _addedCount++); // simple state update

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${product.name} added to cart.'),
          duration: const Duration(seconds: 2),
          action: SnackBarAction(label: 'View cart', onPressed: _openCart),
        ),
      );
  }

  /// Opens the cart with MaterialPageRoute (an alternative to named routes).
  void _openCart() {
    if (!mounted) return; // in case the SnackBar button is tapped after leaving
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const CartScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Route Arguments: read the product that was sent.
    final Object? args = ModalRoute.of(context)?.settings.arguments;
    if (args is! Product) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Product not found.')),
      );
    }
    final product = args;
    final inCart = CartScope.of(context).quantityOf(product);

    return Scaffold(
      appBar: AppBar(
        // The back button returns the added count to the previous page.
        leading:
            BackButton(onPressed: () => Navigator.pop(context, _addedCount)),
        titleSpacing: 0,
        title: const Text('Back'),
        actions: [
          CartIconButton(onPressed: _openCart),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          AspectRatio(
            aspectRatio: 1.15,
            child: Hero(
              tag: 'product-image-${product.id}',
              child: ProductImage(product: product),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  product.tagline,
                  style: const TextStyle(
                    fontStyle: FontStyle.italic,
                    color: AppColors.muted,
                  ),
                ),
                if (product.description.isNotEmpty) ...[
                  const _SectionTitle('Description'),
                  Text(
                    product.description,
                    style: const TextStyle(height: 1.45, fontSize: 14),
                  ),
                ],
                if (product.specs.isNotEmpty) ...[
                  const _SectionTitle('Specifications'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final spec in product.specs) SpecChip(spec: spec),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.formattedPrice,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.price,
                    ),
                  ),
                  Text(
                    inCart == 0 ? 'Not in cart' : 'In cart: $inCart',
                    style: const TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _addToCart(product),
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text('Add to Cart'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
    );
  }
}