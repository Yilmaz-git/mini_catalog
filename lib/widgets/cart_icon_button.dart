import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../state/cart.dart';

/// Cart icon in the top right corner with a badge showing the item count.
/// It uses CartScope.of(context), so the badge updates as soon as
/// a product is added to the cart (simple state update).
class CartIconButton extends StatelessWidget {
  const CartIconButton({super.key, this.onPressed});

  /// If not given, the cart page is opened with a named route.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final count = CartScope.of(context).itemCount;

    return IconButton(
      tooltip: 'Cart',
      onPressed:
          onPressed ?? () => Navigator.pushNamed(context, AppRoutes.cart),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.shopping_bag_outlined, size: 26),
      ),
    );
  }
}